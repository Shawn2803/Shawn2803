import Foundation
import SwiftData
import OverloadKit

/// Punto único para resolver ejercicios: catálogo integrado + ejercicios personalizados.
final class ExerciseLibrary {
    static let shared = ExerciseLibrary()

    private var custom: [String: ExerciseDefinition] = [:]

    private init() {}

    func exercise(id: String) -> ExerciseDefinition? {
        ExerciseCatalog.exercise(id: id) ?? custom[id]
    }

    var all: [ExerciseDefinition] {
        let customList = custom.values.sorted { $0.name.es < $1.name.es }
        return customList + ExerciseCatalog.all
    }

    /// Vuelve a cargar los ejercicios personalizados desde la base de datos.
    func reload(from context: ModelContext) {
        let descriptor = FetchDescriptor<CustomExercise>()
        let items = (try? context.fetch(descriptor)) ?? []
        var map: [String: ExerciseDefinition] = [:]
        for item in items {
            map[item.exerciseID] = item.definition
        }
        custom = map
    }

    func search(_ query: String) -> [ExerciseDefinition] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return all }
        let options: String.CompareOptions = [.caseInsensitive, .diacriticInsensitive]
        return all.filter { exercise in
            exercise.name.es.range(of: trimmed, options: options) != nil ||
            exercise.name.en.range(of: trimmed, options: options) != nil
        }
    }

    /// Resolver para los motores de OverloadKit.
    static func resolve(_ id: String) -> ExerciseDefinition? {
        shared.exercise(id: id)
    }
}
