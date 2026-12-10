import SwiftUI
import SwiftData
import PhotosUI
import UIKit
import OverloadKit

/// Formulario para crear un ejercicio personalizado.
struct ExerciseCustomEditorView: View {
    let onSaved: (ExerciseDefinition) -> Void

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accent) private var accent

    @State private var name = ""
    @State private var primary: MuscleGroup = .chest
    @State private var secondary: Set<MuscleGroup> = []
    @State private var equipment: Equipment = .dumbbell
    @State private var pattern: MovementPattern = .horizontalPush
    @State private var isCompound = false
    @State private var notes = ""
    @State private var photoItem: PhotosPickerItem?
    @State private var photoData: Data?

    init(onSaved: @escaping (ExerciseDefinition) -> Void) {
        self.onSaved = onSaved
    }

    var body: some View {
        NavigationStack {
            Form {
                nameSection
                classificationSection
                secondarySection
                photoSection
                notesSection
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("Nuevo ejercicio")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancelar") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Guardar", action: save)
                        .font(.system(size: 16, weight: .semibold))
                        .disabled(trimmedName.isEmpty)
                }
            }
            .onChange(of: photoItem) { _, newValue in
                loadPhoto(newValue)
            }
        }
    }

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    // MARK: Secciones

    private var nameSection: some View {
        Section {
            TextField("Nombre del ejercicio", text: $name)
                .font(.olBodyStrong)
        }
    }

    private var classificationSection: some View {
        Section {
            Picker("Músculo principal", selection: $primary) {
                ForEach(MuscleGroup.allCases) { muscle in
                    Text(muscle.name.localized).tag(muscle)
                }
            }
            Picker("Equipamiento", selection: $equipment) {
                ForEach(Equipment.allCases) { item in
                    Text(item.name.localized).tag(item)
                }
            }
            Picker("Patrón de movimiento", selection: $pattern) {
                ForEach(MovementPattern.allCases) { item in
                    Text(item.name.localized).tag(item)
                }
            }
            Toggle("Ejercicio compuesto", isOn: $isCompound)
        } header: {
            Text("Clasificación")
        } footer: {
            Text("Compuesto: mueve varias articulaciones a la vez. El equipamiento define cómo se calcula el volumen.")
        }
    }

    private var secondarySection: some View {
        Section {
            ForEach(MuscleGroup.allCases) { muscle in
                if muscle != primary {
                    secondaryRow(muscle)
                }
            }
        } header: {
            Text("Músculos secundarios")
        }
    }

    private func secondaryRow(_ muscle: MuscleGroup) -> some View {
        let isOn: Bool = secondary.contains(muscle)
        return Button {
            toggleSecondary(muscle)
        } label: {
            HStack {
                Text(muscle.name.localized)
                    .foregroundStyle(OL.Palette.textPrimary)
                Spacer()
                if isOn {
                    Image(systemName: "checkmark")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(accent)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var photoSection: some View {
        Section {
            photoPreview
            PhotosPicker(selection: $photoItem, matching: .images) {
                Label(photoTitle, systemImage: "photo")
            }
            if photoData != nil {
                Button(role: .destructive, action: removePhoto) {
                    Label("Quitar foto", systemImage: "trash")
                }
            }
        } header: {
            Text("Foto (opcional)")
        } footer: {
            Text("La foto se guarda solo en este dispositivo.")
        }
    }

    private var photoTitle: String {
        if photoData == nil {
            return String(localized: "Elegir foto")
        }
        return String(localized: "Cambiar foto")
    }

    @ViewBuilder
    private var photoPreview: some View {
        if let photoData, let image = UIImage(data: photoData) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity)
                .frame(height: 180)
                .clipShape(RoundedRectangle(cornerRadius: OL.Radius.tile, style: .continuous))
        }
    }

    private var notesSection: some View {
        Section {
            TextField("Técnica, ajustes de la máquina, agarre…", text: $notes, axis: .vertical)
                .lineLimit(2...6)
        } header: {
            Text("Notas")
        }
    }

    // MARK: Acciones

    private func toggleSecondary(_ muscle: MuscleGroup) {
        if secondary.contains(muscle) {
            secondary.remove(muscle)
        } else {
            secondary.insert(muscle)
        }
        Haptics.tap()
    }

    private func loadPhoto(_ item: PhotosPickerItem?) {
        guard let item else { return }
        Task { @MainActor in
            let data: Data? = try? await item.loadTransferable(type: Data.self)
            if let data {
                photoData = data
            }
        }
    }

    private func removePhoto() {
        photoItem = nil
        photoData = nil
    }

    /// `PhotoStore` guarda JPEG: se convierte la imagen elegida (HEIC, PNG…) antes de guardarla.
    private func jpegPhotoData() -> Data? {
        guard let photoData, let image = UIImage(data: photoData) else { return nil }
        return image.jpegData(compressionQuality: 0.85)
    }

    private func save() {
        let finalName: String = trimmedName
        guard !finalName.isEmpty else { return }
        let secondaryList: [MuscleGroup] = MuscleGroup.allCases.filter { secondary.contains($0) && $0 != primary }
        let exercise = CustomExercise(
            name: finalName, primary: primary, secondary: secondaryList, equipment: equipment,
            pattern: pattern, isCompound: isCompound,
            notes: notes.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        if let jpeg = jpegPhotoData(), let filename = try? PhotoStore.shared.save(jpeg) {
            exercise.mediaFilename = filename
        }
        context.insert(exercise)
        try? context.save()
        ExerciseLibrary.shared.reload(from: context)
        Haptics.success()
        onSaved(exercise.definition)
        dismiss()
    }
}
