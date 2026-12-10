import SwiftUI
import SwiftData
import OverloadKit

/// Datos: demostración, exportación y borrado total.
@MainActor
struct ProfileDataSection: View {
    let onDataChanged: () -> Void

    @Environment(\.modelContext) private var context
    @Environment(AppSettings.self) private var settings
    @Environment(WorkoutManager.self) private var workout

    @State private var hasDemoData: Bool = false
    @State private var exportURL: URL?
    @State private var exportCount: Int = 0
    @State private var exportFailed: Bool = false
    @State private var showDeleteDialog: Bool = false
    @State private var showDeleteFinalAlert: Bool = false

    var body: some View {
        ProfileSection(title: String(localized: "Datos")) {
            demoBlock
            ProfileDivider()
            exportBlock
            ProfileDivider()
            deleteBlock
        }
        .onAppear(perform: refreshFlags)
        .confirmationDialog("¿Borrar todos los datos?", isPresented: $showDeleteDialog, titleVisibility: .visible) {
            Button("Borrar todo", role: .destructive) { showDeleteFinalAlert = true }
            Button("Cancelar", role: .cancel) {}
        } message: {
            Text("Se eliminarán rutinas, entrenamientos, récords, mediciones, fotos, desafíos y publicaciones de este dispositivo.")
        }
        .alert("Esta acción no se puede deshacer", isPresented: $showDeleteFinalAlert) {
            Button("Borrar definitivamente", role: .destructive, action: deleteEverything)
            Button("Cancelar", role: .cancel) {}
        } message: {
            Text("No hay copia en ningún servidor. Si quieres conservar tus entrenamientos, expórtalos antes.")
        }
    }

    // MARK: Demostración

    @ViewBuilder
    private var demoBlock: some View {
        if hasDemoData {
            SecondaryButton(title: String(localized: "Eliminar datos de demostración"), systemImage: "trash", action: removeDemo)
            ProfileNote(text: String(localized: "Hay datos de demostración cargados. No son tuyos: elimínalos cuando empieces a registrar de verdad."))
        } else {
            SecondaryButton(title: String(localized: "Cargar datos de demostración"), systemImage: "sparkles", action: loadDemo)
            ProfileNote(text: String(localized: "Genera unas diez semanas de entrenamientos de ejemplo, marcados como demostración, para explorar la app."))
        }
    }

    // MARK: Exportación

    @ViewBuilder
    private var exportBlock: some View {
        SecondaryButton(title: String(localized: "Exportar entrenamientos (JSON)"), systemImage: "doc.badge.arrow.up", action: prepareExport)
        if let exportURL {
            ShareLink(item: exportURL) {
                Label("Compartir archivo (\(exportCount) entrenamientos)", systemImage: "square.and.arrow.up")
                    .font(.olBodyStrong)
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
            }
        }
        if exportFailed {
            ProfileNote(text: String(localized: "No se pudo crear el archivo de exportación."))
        }
    }

    // MARK: Borrado

    @ViewBuilder
    private var deleteBlock: some View {
        Button(role: .destructive) {
            showDeleteDialog = true
        } label: {
            Label("Borrar todos los datos", systemImage: "exclamationmark.triangle.fill")
                .font(.olBodyStrong)
                .foregroundStyle(OL.Palette.negative)
                .frame(maxWidth: .infinity)
                .frame(height: 44)
        }
        .buttonStyle(PressScaleStyle())
    }

    // MARK: Acciones

    private func refreshFlags() {
        let repository = WorkoutRepository(context: context)
        hasDemoData = repository.allSessions().contains { $0.isDemo }
    }

    private func loadDemo() {
        DemoDataSeeder.seed(context: context)
        Haptics.success()
        refreshFlags()
        onDataChanged()
    }

    private func removeDemo() {
        DemoDataSeeder.removeDemoData(context: context)
        Haptics.warning()
        refreshFlags()
        onDataChanged()
    }

    private func prepareExport() {
        let records: [SessionRecord] = WorkoutRepository(context: context).records()
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        let url: URL = FileManager.default.temporaryDirectory.appendingPathComponent("overload-entrenamientos.json")
        do {
            let data: Data = try encoder.encode(records)
            try data.write(to: url, options: .atomic)
            exportCount = records.count
            exportURL = url
            exportFailed = false
            Haptics.tap()
        } catch {
            exportURL = nil
            exportFailed = true
        }
    }

    private func deleteEverything() {
        if workout.isActive {
            workout.discard()
        }
        ProfileDataWiper.wipe(context: context)
        settings.trackingStart = nil
        exportURL = nil
        Haptics.warning()
        refreshFlags()
        onDataChanged()
    }
}

/// Borrado completo de la base de datos local.
@MainActor
enum ProfileDataWiper {
    static func wipe(context: ModelContext) {
        let photos: [ProgressPhoto] = (try? context.fetch(FetchDescriptor<ProgressPhoto>())) ?? []
        for photo in photos where !photo.filename.isEmpty {
            PhotoStore.shared.delete(named: photo.filename)
        }
        let customs: [CustomExercise] = (try? context.fetch(FetchDescriptor<CustomExercise>())) ?? []
        for custom in customs {
            if let filename = custom.mediaFilename, !filename.isEmpty {
                PhotoStore.shared.delete(named: filename)
            }
        }
        deleteAll(WorkoutSession.self, context: context)
        deleteAll(Program.self, context: context)
        deleteAll(PersonalRecordEntry.self, context: context)
        deleteAll(ExerciseSettings.self, context: context)
        deleteAll(BodyMeasurement.self, context: context)
        deleteAll(ProgressPhoto.self, context: context)
        deleteAll(Challenge.self, context: context)
        deleteAll(SocialPost.self, context: context)
        deleteAll(CustomExercise.self, context: context)
        try? context.save()
        DemoDataSeeder.clearMarkers()
        ExerciseLibrary.shared.reload(from: context)
        ServiceHub.shared.refreshWidgets(context: context)
    }

    private static func deleteAll<T: PersistentModel>(_ type: T.Type, context: ModelContext) {
        let items: [T] = (try? context.fetch(FetchDescriptor<T>())) ?? []
        for item in items {
            context.delete(item)
        }
    }
}
