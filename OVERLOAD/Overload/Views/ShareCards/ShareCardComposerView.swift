import SwiftUI
import SwiftData
import PhotosUI
import UIKit
import UniformTypeIdentifiers
import OverloadKit

/// Archivo PNG listo para la hoja de compartir.
struct ShareCardFile: Identifiable {
    let url: URL
    var id: String { url.absoluteString }
}

/// Documento PNG para "Guardar en Archivos" (no requiere permiso de la fototeca).
struct ShareCardPNGDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.png] }

    var data: Data

    init(data: Data) {
        self.data = data
    }

    init(configuration: ReadConfiguration) throws {
        self.data = configuration.file.regularFileContents ?? Data()
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }
}

/// Hoja de compartir del sistema.
struct ShareCardActivityView: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

/// Editor de la tarjeta: vista previa en vivo, formato, plantilla, fondo, color y datos visibles.
@MainActor
struct ShareCardComposerView: View {
    let content: ShareCardContent

    @Environment(\.dismiss) private var dismiss
    @Environment(AppSettings.self) private var settings

    @State private var style: ShareCardStyle = ShareCardStyle()
    @State private var format: ShareCardFormat = .story
    @State private var accentTheme: AccentTheme = .volt
    @State private var photoItem: PhotosPickerItem?
    @State private var sharedFile: ShareCardFile?
    @State private var exportDocument: ShareCardPNGDocument?
    @State private var isExporting: Bool = false
    @State private var renderFailed: Bool = false
    @State private var didSetup: Bool = false

    init(content: ShareCardContent) {
        self.content = content
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: OL.Space.l) {
                    ShareCardPreviewPane(content: content, style: style, format: format)
                    pickers
                    ShareCardBackgroundPicker(style: $style, photoItem: $photoItem)
                    ShareCardAccentPicker(selection: $accentTheme)
                    ShareCardToggleList(style: $style, content: content)
                    actions
                }
                .padding(OL.Space.l)
            }
            .olScreenBackground()
            .navigationTitle("Compartir")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cerrar") { dismiss() }
                }
            }
        }
        .onAppear(perform: setup)
        .onChange(of: accentTheme) { _, newValue in
            style.accent = newValue.color
        }
        .onChange(of: photoItem) { _, newValue in
            loadPhoto(newValue)
        }
        .sheet(item: $sharedFile) { file in
            ShareCardActivityView(items: [file.url])
                .presentationDetents([.medium, .large])
        }
        .fileExporter(isPresented: $isExporting, document: exportDocument, contentType: .png,
                      defaultFilename: "overload-card") { _ in
            exportDocument = nil
        }
        .alert("No se pudo generar la imagen", isPresented: $renderFailed) {
            Button("Aceptar", role: .cancel) {}
        }
    }

    private var pickers: some View {
        OLCard {
            VStack(alignment: .leading, spacing: OL.Space.m) {
                OLLabel(String(localized: "Formato"))
                Picker("Formato", selection: $format) {
                    ForEach(ShareCardFormat.allCases) { item in
                        Text(item.name).tag(item)
                    }
                }
                .pickerStyle(.segmented)
                OLLabel(String(localized: "Plantilla"))
                Picker("Plantilla", selection: $style.template) {
                    ForEach(ShareCardTemplate.allCases) { item in
                        Text(verbatim: item.name).tag(item)
                    }
                }
                .pickerStyle(.segmented)
            }
        }
    }

    private var actions: some View {
        VStack(spacing: OL.Space.m) {
            PrimaryButton(title: String(localized: "Compartir"), systemImage: "square.and.arrow.up", action: share)
            SecondaryButton(title: String(localized: "Guardar PNG"), systemImage: "arrow.down.to.line", action: savePNG)
            Text("Se exporta un PNG de \(pixelText) px. Para Instagram Stories, elige Instagram en la hoja de compartir; el fondo transparente permite superponer la tarjeta sobre tu foto o vídeo.")
                .font(.olCaption)
                .foregroundStyle(OL.Palette.textTertiary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var pixelText: String {
        let size: CGSize = format.pixelSize
        return "\(Int(size.width)) × \(Int(size.height))"
    }

    // MARK: Acciones

    private func setup() {
        guard !didSetup else { return }
        didSetup = true
        accentTheme = settings.accent
        style.accent = settings.accent.color
        if case .consistency = content {
            style.template = .grid
        }
    }

    private func share() {
        guard let url = ShareCardRenderer.temporaryFile(content: content, style: style, format: format) else {
            renderFailed = true
            return
        }
        Haptics.tap()
        sharedFile = ShareCardFile(url: url)
    }

    private func savePNG() {
        guard let data = ShareCardRenderer.png(content: content, style: style, format: format) else {
            renderFailed = true
            return
        }
        Haptics.tap()
        exportDocument = ShareCardPNGDocument(data: data)
        isExporting = true
    }

    private func loadPhoto(_ item: PhotosPickerItem?) {
        guard let item else { return }
        Task {
            let data: Data? = try? await item.loadTransferable(type: Data.self)
            guard let data, let image = UIImage(data: data) else { return }
            style.background = .photo(ShareCardImageTools.downscaled(image, maxSide: 1920))
        }
    }
}

enum ShareCardImageTools {
    /// Reduce fotos muy grandes y normaliza la orientación para no disparar el uso de memoria al renderizar.
    static func downscaled(_ image: UIImage, maxSide: CGFloat) -> UIImage {
        let largest: CGFloat = max(image.size.width, image.size.height)
        guard largest > 0 else { return image }
        let ratio: CGFloat = min(1, maxSide / largest)
        let target = CGSize(width: image.size.width * ratio, height: image.size.height * ratio)
        let rendererFormat = UIGraphicsImageRendererFormat()
        rendererFormat.scale = 1
        let renderer = UIGraphicsImageRenderer(size: target, format: rendererFormat)
        return renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: target))
        }
    }
}

/// Vista previa en vivo, reducida para caber en la hoja.
struct ShareCardPreviewPane: View {
    let content: ShareCardContent
    let style: ShareCardStyle
    let format: ShareCardFormat

    var body: some View {
        let size: CGSize = format.designSize
        let factor: CGFloat = format == .story ? 0.5 : 0.72
        VStack(spacing: OL.Space.s) {
            ShareCardView(content: content, style: style, format: format)
                .scaleEffect(factor)
                .frame(width: size.width * factor, height: size.height * factor)
                .background(OL.Palette.surfaceRaised)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .strokeBorder(OL.Palette.stroke, lineWidth: 1)
                )
            if style.background.isTransparent {
                Text("Fondo transparente: el gris solo aparece en esta vista previa.")
                    .font(.olCaption)
                    .foregroundStyle(OL.Palette.textTertiary)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
        .animation(.easeInOut(duration: 0.2), value: format)
    }
}

/// Fondo: oscuro, transparente o una foto propia.
struct ShareCardBackgroundPicker: View {
    @Binding var style: ShareCardStyle
    @Binding var photoItem: PhotosPickerItem?

    @Environment(\.accent) private var accent

    var body: some View {
        OLCard {
            VStack(alignment: .leading, spacing: OL.Space.m) {
                OLLabel(String(localized: "Fondo"))
                HStack(spacing: OL.Space.s) {
                    Button {
                        Haptics.tap()
                        style.background = .solidDark
                    } label: {
                        Chip(text: String(localized: "Oscuro"), isSelected: style.background.isSolid)
                    }
                    Button {
                        Haptics.tap()
                        style.background = .transparent
                    } label: {
                        Chip(text: String(localized: "Transparente"), isSelected: style.background.isTransparent)
                    }
                    PhotosPicker(selection: $photoItem, matching: .images) {
                        Chip(text: String(localized: "Foto"), isSelected: style.background.isPhoto)
                    }
                    Spacer(minLength: 0)
                }
                .buttonStyle(PressScaleStyle())
                Text("La foto solo se usa para componer esta tarjeta; no se guarda en la app.")
                    .font(.olCaption)
                    .foregroundStyle(OL.Palette.textTertiary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

/// Color de acento de la tarjeta.
struct ShareCardAccentPicker: View {
    @Binding var selection: AccentTheme

    var body: some View {
        OLCard {
            VStack(alignment: .leading, spacing: OL.Space.m) {
                OLLabel(String(localized: "Color"))
                HStack(spacing: OL.Space.m) {
                    ForEach(AccentTheme.allCases) { theme in
                        swatch(theme)
                    }
                    Spacer(minLength: 0)
                }
            }
        }
    }

    private func swatch(_ theme: AccentTheme) -> some View {
        let isSelected: Bool = theme == selection
        return Button {
            Haptics.tap()
            selection = theme
        } label: {
            Circle()
                .fill(theme.color)
                .frame(width: 30, height: 30)
                .padding(4)
                .overlay(
                    Circle().strokeBorder(isSelected ? OL.Palette.textPrimary : Color.clear, lineWidth: 2)
                )
        }
        .buttonStyle(PressScaleStyle())
        .accessibilityLabel(Text(verbatim: theme.name))
    }
}

/// Datos visibles en la tarjeta, según el tipo de contenido.
struct ShareCardToggleList: View {
    @Binding var style: ShareCardStyle
    let content: ShareCardContent

    var body: some View {
        OLCard {
            VStack(alignment: .leading, spacing: OL.Space.s) {
                OLLabel(String(localized: "Mostrar"))
                contentToggles
                Toggle("Fecha", isOn: $style.showDate)
                Toggle("Logotipo OVERLOAD", isOn: $style.showLogo)
            }
            .font(.olBody)
            .foregroundStyle(OL.Palette.textPrimary)
        }
    }

    @ViewBuilder
    private var contentToggles: some View {
        switch content {
        case .workout:
            Toggle("Duración", isOn: $style.showDuration)
            Toggle("Volumen", isOn: $style.showVolume)
            Toggle("Series efectivas", isOn: $style.showSets)
            Toggle("Récords personales", isOn: $style.showRecords)
            Toggle("Mapa muscular", isOn: $style.showMuscleMap)
        case .record:
            Toggle("Mejora respecto al récord anterior", isOn: $style.showRecords)
        case .consistency:
            Toggle("Entrenamientos completados", isOn: $style.showSets)
        }
    }
}
