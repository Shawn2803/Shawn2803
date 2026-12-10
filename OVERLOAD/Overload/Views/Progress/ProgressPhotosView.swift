import SwiftUI
import SwiftData
import PhotosUI
import UIKit
import OverloadKit

/// Imagen pendiente de confirmar (pose, fecha) antes de guardarse.
struct ProgressPendingPhoto: Identifiable {
    let id: UUID = UUID()
    let image: UIImage
}

/// Fotos de un mismo día.
struct ProgressPhotoDayGroup: Identifiable {
    let id: Date
    let photos: [ProgressPhoto]
}

enum ProgressPhotoImage {
    /// JPEG reducido a un lado máximo razonable para no ocupar espacio de más.
    static func jpegData(from image: UIImage, maxDimension: CGFloat = 2000) -> Data? {
        let size: CGSize = image.size
        let longest: CGFloat = max(size.width, size.height)
        guard longest > maxDimension, longest > 0 else {
            return image.jpegData(compressionQuality: 0.85)
        }
        let resized: UIImage = scaled(image, maxDimension: maxDimension)
        return resized.jpegData(compressionQuality: 0.85)
    }

    static func scaled(_ image: UIImage, maxDimension: CGFloat) -> UIImage {
        let size: CGSize = image.size
        let longest: CGFloat = max(size.width, size.height)
        guard longest > maxDimension, longest > 0 else { return image }
        let ratio: CGFloat = maxDimension / longest
        let target = CGSize(width: size.width * ratio, height: size.height * ratio)
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        let renderer = UIGraphicsImageRenderer(size: target, format: format)
        return renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: target))
        }
    }

    static func load(named name: String, maxDimension: CGFloat?) -> UIImage? {
        guard let full = PhotoStore.shared.image(named: name) else { return nil }
        guard let maxDimension else { return full }
        return scaled(full, maxDimension: maxDimension)
    }
}

/// Imagen almacenada, cargada fuera del hilo principal.
struct ProgressStoredImage: View {
    let filename: String
    /// Lado máximo en píxeles; `nil` = tamaño completo.
    let maxDimension: CGFloat?
    let contentMode: ContentMode

    @State private var image: UIImage?
    @State private var didLoad: Bool = false

    init(filename: String, maxDimension: CGFloat?, contentMode: ContentMode) {
        self.filename = filename
        self.maxDimension = maxDimension
        self.contentMode = contentMode
    }

    var body: some View {
        ZStack {
            OL.Palette.surfaceRaised
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: contentMode)
            } else if didLoad {
                Image(systemName: "photo")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(OL.Palette.textTertiary)
            }
        }
        .task(id: filename) {
            let name: String = filename
            let limit: CGFloat? = maxDimension
            let loaded: UIImage? = await Task.detached(priority: .userInitiated) { () -> UIImage? in
                ProgressPhotoImage.load(named: name, maxDimension: limit)
            }.value
            image = loaded
            didLoad = true
        }
    }
}

/// Fotos de progreso: línea temporal por pose, alta y comparación.
struct ProgressPhotosView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.accent) private var accent
    @Query(sort: \ProgressPhoto.date, order: .reverse) private var photos: [ProgressPhoto]

    @State private var poseIndex: Int = 0
    @State private var pickerItem: PhotosPickerItem?
    @State private var pending: ProgressPendingPhoto?
    @State private var showCamera: Bool = false
    @State private var cameraImage: UIImage?
    @State private var viewing: ProgressPhotoRef?
    @State private var loadError: String?

    var body: some View {
        ScrollView {
            VStack(spacing: OL.Space.l) {
                ProgressChipRow(titles: PhotoPose.allCases.map { $0.name.localized }, selection: $poseIndex)
                addCard
                compareLink
                timeline
                privacyNote
            }
            .padding(OL.Space.l)
        }
        .olScreenBackground()
        .navigationTitle("Fotos de progreso")
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: pickerItem) { _, newItem in
            loadPicked(newItem)
        }
        .fullScreenCover(isPresented: $showCamera, onDismiss: cameraDismissed) {
            ProgressCameraPicker(
                onImage: { (image: UIImage) in cameraImage = image },
                onFinish: { showCamera = false }
            )
            .ignoresSafeArea()
        }
        .sheet(item: $pending) { (item: ProgressPendingPhoto) in
            ProgressPhotoConfirmView(image: item.image, initialPose: pose)
        }
        .sheet(item: $viewing) { (photo: ProgressPhotoRef) in
            ProgressPhotoDetailView(photo: photo)
        }
    }

    private var pose: PhotoPose {
        let all: [PhotoPose] = PhotoPose.allCases
        let safeIndex: Int = min(max(0, poseIndex), all.count - 1)
        return all[safeIndex]
    }

    private var posePhotos: [ProgressPhoto] {
        let current: PhotoPose = pose
        return photos.filter { $0.pose == current }
    }

    private var addCard: some View {
        OLCard {
            VStack(alignment: .leading, spacing: OL.Space.m) {
                PhotosPicker(selection: $pickerItem, matching: .images) {
                    ProgressPhotoActionLabel(title: String(localized: "Elegir de la fototeca"), systemImage: "photo.on.rectangle")
                }
                if UIImagePickerController.isSourceTypeAvailable(.camera) {
                    Button {
                        showCamera = true
                    } label: {
                        ProgressPhotoActionLabel(title: String(localized: "Hacer una foto"), systemImage: "camera")
                    }
                    .buttonStyle(PressScaleStyle())
                }
                if let loadError {
                    Text(loadError)
                        .font(.olCaption)
                        .foregroundStyle(OL.Palette.negative)
                }
                ProgressFootnote(text: String(localized: "Consejo: repite siempre la misma posición, distancia, luz y hora del día. Al confirmar la foto verás unas guías para alinear el cuerpo."))
            }
        }
    }

    @ViewBuilder
    private var compareLink: some View {
        let candidates: [ProgressPhoto] = posePhotos
        if candidates.count >= 2 {
            NavigationLink {
                ProgressPhotoCompareView(pose: pose)
            } label: {
                OLCard(padding: OL.Space.m) {
                    ProgressLinkRow(systemImage: "rectangle.split.2x1", title: String(localized: "Comparar fotos"),
                                    subtitle: String(localized: "Lado a lado o superpuestas, misma pose"))
                }
            }
            .buttonStyle(PressScaleStyle())
        }
    }

    @ViewBuilder
    private var timeline: some View {
        let groups: [ProgressPhotoDayGroup] = dayGroups
        if groups.isEmpty {
            OLCard {
                EmptyStateView(
                    systemImage: "camera",
                    title: String(localized: "Sin fotos en esta pose"),
                    message: String(localized: "Añade tu primera foto para empezar tu línea temporal.")
                )
            }
        } else {
            ForEach(groups) { (group: ProgressPhotoDayGroup) in
                ProgressPhotoDaySection(group: group) { (photo: ProgressPhoto) in
                    viewing = ProgressPhotoRef(photo: photo)
                }
            }
        }
    }

    private var privacyNote: some View {
        HStack(alignment: .top, spacing: OL.Space.s) {
            Image(systemName: "lock.fill")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(OL.Palette.textTertiary)
            ProgressFootnote(text: String(localized: "Tus fotos se guardan cifradas en el almacenamiento privado de la app, no se copian a tu fototeca y nunca se comparten automáticamente."))
        }
    }

    private var dayGroups: [ProgressPhotoDayGroup] {
        let calendar: Calendar = .current
        var order: [Date] = []
        var buckets: [Date: [ProgressPhoto]] = [:]
        for photo in posePhotos {
            let day: Date = calendar.startOfDay(for: photo.date)
            if buckets[day] == nil { order.append(day) }
            buckets[day, default: []].append(photo)
        }
        return order.map { (day: Date) -> ProgressPhotoDayGroup in
            ProgressPhotoDayGroup(id: day, photos: buckets[day] ?? [])
        }
    }

    private func cameraDismissed() {
        guard let image = cameraImage else { return }
        cameraImage = nil
        pending = ProgressPendingPhoto(image: image)
    }

    private func loadPicked(_ item: PhotosPickerItem?) {
        guard let item else { return }
        loadError = nil
        Task { @MainActor in
            let data: Data? = try? await item.loadTransferable(type: Data.self)
            pickerItem = nil
            if let data, let image = UIImage(data: data) {
                pending = ProgressPendingPhoto(image: image)
            } else {
                loadError = String(localized: "No se pudo cargar la imagen seleccionada.")
            }
        }
    }
}

struct ProgressPhotoActionLabel: View {
    let title: String
    let systemImage: String

    var body: some View {
        HStack(spacing: OL.Space.s) {
            Image(systemName: systemImage)
                .font(.system(size: 14, weight: .semibold))
            Text(title)
                .font(.system(size: 15, weight: .semibold))
        }
        .foregroundStyle(OL.Palette.textPrimary)
        .frame(maxWidth: .infinity)
        .frame(height: 48)
        .background(OL.Palette.surfaceRaised, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

struct ProgressPhotoDaySection: View {
    let group: ProgressPhotoDayGroup
    let onOpen: (ProgressPhoto) -> Void

    @Environment(AppSettings.self) private var settings

    private let columns: [GridItem] = [
        GridItem(.flexible(), spacing: OL.Space.s),
        GridItem(.flexible(), spacing: OL.Space.s),
        GridItem(.flexible(), spacing: OL.Space.s)
    ]

    var body: some View {
        OLCard {
            VStack(alignment: .leading, spacing: OL.Space.m) {
                HStack(alignment: .firstTextBaseline) {
                    Text(group.id.formatted(date: .long, time: .omitted))
                        .font(.olBodyStrong)
                        .foregroundStyle(OL.Palette.textPrimary)
                    Spacer(minLength: OL.Space.s)
                    Text(weightText)
                        .font(.olCaption.monospacedDigit())
                        .foregroundStyle(OL.Palette.textSecondary)
                }
                LazyVGrid(columns: columns, spacing: OL.Space.s) {
                    ForEach(group.photos) { (photo: ProgressPhoto) in
                        thumbnail(photo)
                    }
                }
            }
        }
    }

    private var weightText: String {
        let weights: [Double] = group.photos.compactMap { $0.weight }
        guard let weight = weights.first else { return "" }
        return settings.weightText(weight)
    }

    private func thumbnail(_ photo: ProgressPhoto) -> some View {
        Button {
            onOpen(photo)
        } label: {
            Color.clear
                .aspectRatio(0.75, contentMode: .fit)
                .overlay(ProgressStoredImage(filename: photo.filename, maxDimension: 480, contentMode: .fill))
                .clipShape(RoundedRectangle(cornerRadius: OL.Radius.chip, style: .continuous))
        }
        .buttonStyle(PressScaleStyle())
    }
}

// MARK: - Cámara

/// Cámara del sistema. Solo se presenta si el dispositivo tiene cámara.
struct ProgressCameraPicker: UIViewControllerRepresentable {
    let onImage: (UIImage) -> Void
    let onFinish: () -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(onImage: onImage, onFinish: onFinish)
    }

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let onImage: (UIImage) -> Void
        let onFinish: () -> Void

        init(onImage: @escaping (UIImage) -> Void, onFinish: @escaping () -> Void) {
            self.onImage = onImage
            self.onFinish = onFinish
        }

        func imagePickerController(_ picker: UIImagePickerController,
                                   didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let image = info[.originalImage] as? UIImage {
                onImage(image)
            }
            onFinish()
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            onFinish()
        }
    }
}

// MARK: - Confirmación con guías

/// Guías de alineación: eje central, línea de hombros, cadera y rodillas.
struct ProgressPoseGuide: View {
    var body: some View {
        GeometryReader { (proxy: GeometryProxy) in
            let width: CGFloat = proxy.size.width
            let height: CGFloat = proxy.size.height
            Path { (path: inout Path) in
                path.move(to: CGPoint(x: width / 2, y: 0))
                path.addLine(to: CGPoint(x: width / 2, y: height))
                for fraction in [0.22, 0.52, 0.76] {
                    let y: CGFloat = height * CGFloat(fraction)
                    path.move(to: CGPoint(x: 0, y: y))
                    path.addLine(to: CGPoint(x: width, y: y))
                }
            }
            .stroke(Color.white.opacity(0.7), style: StrokeStyle(lineWidth: 1, dash: [6, 5]))
            Ellipse()
                .stroke(Color.white.opacity(0.7), style: StrokeStyle(lineWidth: 1, dash: [6, 5]))
                .frame(width: width * 0.2, height: height * 0.14)
                .position(x: width / 2, y: height * 0.11)
        }
        .allowsHitTesting(false)
    }
}

struct ProgressPhotoConfirmView: View {
    let image: UIImage
    let initialPose: PhotoPose

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(AppSettings.self) private var settings

    @State private var poseIndex: Int = 0
    @State private var date: Date = Date()
    @State private var showGuide: Bool = true
    @State private var bodyweight: Double?
    @State private var errorMessage: String?
    @State private var didConfigure: Bool = false

    init(image: UIImage, initialPose: PhotoPose) {
        self.image = image
        self.initialPose = initialPose
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: OL.Space.l) {
                    preview
                    optionsCard
                    PrimaryButton(title: String(localized: "Guardar foto"), systemImage: "checkmark") {
                        save()
                    }
                }
                .padding(OL.Space.l)
            }
            .olScreenBackground()
            .navigationTitle("Nueva foto")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
            }
            .onAppear(perform: configure)
        }
    }

    private var preview: some View {
        Image(uiImage: image)
            .resizable()
            .aspectRatio(contentMode: .fit)
            .overlay {
                if showGuide {
                    ProgressPoseGuide()
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: OL.Radius.card, style: .continuous))
            .frame(maxHeight: 420)
    }

    private var optionsCard: some View {
        OLCard {
            VStack(alignment: .leading, spacing: OL.Space.m) {
                Toggle("Mostrar guías de alineación", isOn: $showGuide)
                    .font(.olBody)
                ProgressFootnote(text: String(localized: "Si la cabeza queda en el óvalo y los hombros y la cadera sobre las líneas, tus fotos serán comparables. Repite la misma posición, distancia y luz."))
                OLLabel(String(localized: "Pose"))
                ProgressChipRow(titles: PhotoPose.allCases.map { $0.name.localized }, selection: $poseIndex)
                DatePicker("Fecha", selection: $date, in: ...Date(), displayedComponents: [.date])
                    .font(.olBody)
                ProgressFootnote(text: weightNote)
                if let errorMessage {
                    Text(errorMessage)
                        .font(.olCaption)
                        .foregroundStyle(OL.Palette.negative)
                }
            }
        }
    }

    private var weightNote: String {
        if let bodyweight {
            let text: String = settings.weightText(bodyweight)
            return String(localized: "Se asociará tu último peso registrado: \(text).")
        }
        return String(localized: "No hay peso registrado; la foto se guardará sin peso asociado.")
    }

    private func configure() {
        guard !didConfigure else { return }
        didConfigure = true
        poseIndex = PhotoPose.allCases.firstIndex(of: initialPose) ?? 0
        bodyweight = WorkoutRepository(context: context).latestBodyweight()
    }

    private func save() {
        let all: [PhotoPose] = PhotoPose.allCases
        let pose: PhotoPose = all[min(max(0, poseIndex), all.count - 1)]
        guard let data = ProgressPhotoImage.jpegData(from: image) else {
            errorMessage = String(localized: "No se pudo procesar la imagen.")
            return
        }
        do {
            let filename: String = try PhotoStore.shared.save(data)
            let photo = ProgressPhoto(date: date, pose: pose, filename: filename, weight: bodyweight)
            context.insert(photo)
            try? context.save()
            Haptics.success()
            dismiss()
        } catch {
            errorMessage = String(localized: "No se pudo guardar la foto en el dispositivo.")
        }
    }
}

// MARK: - Detalle

/// Datos de una foto copiados por valor (la vista sigue siendo válida aunque la foto se elimine).
struct ProgressPhotoRef: Identifiable {
    let id: UUID
    let filename: String
    let date: Date
    let weight: Double?
    let poseName: String

    init(photo: ProgressPhoto) {
        self.id = photo.id
        self.filename = photo.filename
        self.date = photo.date
        self.weight = photo.weight
        self.poseName = photo.pose.name.localized
    }
}

struct ProgressPhotoDetailView: View {
    let photo: ProgressPhotoRef

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(AppSettings.self) private var settings
    @State private var showDeleteConfirm: Bool = false

    init(photo: ProgressPhotoRef) {
        self.photo = photo
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: OL.Space.l) {
                    ProgressStoredImage(filename: photo.filename, maxDimension: nil, contentMode: .fit)
                        .frame(minHeight: 320)
                        .clipShape(RoundedRectangle(cornerRadius: OL.Radius.card, style: .continuous))
                    infoCard
                    SecondaryButton(title: String(localized: "Eliminar foto"), systemImage: "trash") {
                        showDeleteConfirm = true
                    }
                }
                .padding(OL.Space.l)
            }
            .olScreenBackground()
            .navigationTitle(photo.poseName)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Cerrar") { dismiss() }
                }
            }
            .confirmationDialog("¿Eliminar esta foto?", isPresented: $showDeleteConfirm, titleVisibility: .visible) {
                Button("Eliminar", role: .destructive) { deletePhoto() }
                Button("Cancelar", role: .cancel) {}
            } message: {
                Text("Se borrará del dispositivo de forma permanente.")
            }
        }
    }

    private var infoCard: some View {
        OLCard {
            HStack(alignment: .top, spacing: OL.Space.m) {
                StatTile(title: String(localized: "Fecha"), value: ProgressFormat.day(photo.date),
                         unit: nil, change: nil, compact: true)
                StatTile(title: String(localized: "Peso"), value: weightText, unit: nil, change: nil, compact: true)
            }
        }
    }

    private var weightText: String {
        guard let weight = photo.weight else { return "—" }
        return settings.weightText(weight)
    }

    private func deletePhoto() {
        let descriptor = FetchDescriptor<ProgressPhoto>()
        let all: [ProgressPhoto] = (try? context.fetch(descriptor)) ?? []
        for item in all where item.id == photo.id {
            context.delete(item)
        }
        try? context.save()
        PhotoStore.shared.delete(named: photo.filename)
        dismiss()
    }
}
