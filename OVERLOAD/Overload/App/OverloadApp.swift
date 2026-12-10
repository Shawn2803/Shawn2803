import SwiftUI
import SwiftData
import OverloadKit

@main
struct OverloadApp: App {
    private let container: ModelContainer
    @State private var settings = AppSettings.shared
    @State private var workout = WorkoutManager()

    init() {
        do {
            container = try OverloadSchema.makeContainer()
        } catch {
            fatalError("No se pudo abrir la base de datos: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(settings)
                .environment(workout)
                .environment(\.accent, settings.accent.adaptiveColor)
                .tint(settings.accent.adaptiveColor)
                .preferredColorScheme(settings.appearance.colorScheme)
                .modelContainer(container)
        }
    }
}
