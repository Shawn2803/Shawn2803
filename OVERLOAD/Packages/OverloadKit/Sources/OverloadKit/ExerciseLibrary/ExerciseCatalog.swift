import Foundation

/// Catálogo integrado de ejercicios.
///
/// Los ejercicios se definen por zona corporal en los archivos `Catalog+*.swift`
/// para mantener los literales de array pequeños y rápidos de compilar.
public enum ExerciseCatalog {
    /// Todos los ejercicios integrados.
    public static let all: [ExerciseDefinition] = chest + back + shoulders + arms + legs + core

    /// Índice por identificador.
    public static let byID: [String: ExerciseDefinition] = Dictionary(
        uniqueKeysWithValues: all.map { ($0.id, $0) }
    )

    public static func exercise(id: String) -> ExerciseDefinition? {
        byID[id]
    }

    /// Ejercicios cuyo músculo principal es `muscle`.
    public static func exercises(for muscle: MuscleGroup) -> [ExerciseDefinition] {
        all.filter { $0.primary == muscle }
    }

    /// Búsqueda por nombre (español e inglés), sin distinguir mayúsculas ni acentos.
    /// Una consulta vacía devuelve todo el catálogo.
    public static func search(_ query: String) -> [ExerciseDefinition] {
        let needle = normalized(query)
        guard !needle.isEmpty else { return all }
        return all.filter { exercise in
            normalized(exercise.name.es).contains(needle) || normalized(exercise.name.en).contains(needle)
        }
    }

    private static func normalized(_ text: String) -> String {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: nil)
    }
}
