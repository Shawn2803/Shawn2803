import Foundation

/// Un ejercicio de la biblioteca (integrado o personalizado).
public struct ExerciseDefinition: Identifiable, Hashable, Codable, Sendable {
    public let id: String
    public let name: L10n
    public let primary: MuscleGroup
    public let secondary: [MuscleGroup]
    public let equipment: Equipment
    public let pattern: MovementPattern
    public let difficulty: Difficulty
    public let isCompound: Bool
    public let loadKind: LoadKind
    /// Descripción breve del ejercicio.
    public let summary: L10n
    /// Pasos de técnica de ejecución.
    public let technique: [L10n]
    /// Errores comunes.
    public let mistakes: [L10n]
    /// Identificadores de ejercicios alternativos.
    public let alternatives: [String]
    public let isCustom: Bool

    public init(
        id: String,
        name: L10n,
        primary: MuscleGroup,
        secondary: [MuscleGroup] = [],
        equipment: Equipment,
        pattern: MovementPattern,
        difficulty: Difficulty = .intermediate,
        isCompound: Bool,
        loadKind: LoadKind? = nil,
        summary: L10n = L10n("", ""),
        technique: [L10n] = [],
        mistakes: [L10n] = [],
        alternatives: [String] = [],
        isCustom: Bool = false
    ) {
        self.id = id
        self.name = name
        self.primary = primary
        self.secondary = secondary
        self.equipment = equipment
        self.pattern = pattern
        self.difficulty = difficulty
        self.isCompound = isCompound
        self.loadKind = loadKind ?? ExerciseDefinition.defaultLoadKind(for: equipment)
        self.summary = summary
        self.technique = technique
        self.mistakes = mistakes
        self.alternatives = alternatives
        self.isCustom = isCustom
    }

    public static func defaultLoadKind(for equipment: Equipment) -> LoadKind {
        switch equipment {
        case .barbell, .smith: return .totalLoad
        case .dumbbell, .kettlebell: return .perHandPair
        case .cable, .machine, .band: return .machineStack
        case .bodyweight: return .bodyweight
        }
    }

    /// Fracción aproximada del peso corporal que se desplaza en ejercicios de peso corporal.
    /// Valor orientativo para estimar el volumen externo.
    public var bodyweightFraction: Double {
        guard loadKind == .bodyweight else { return 0 }
        switch pattern {
        case .verticalPull, .verticalPush: return 0.95   // dominadas, fondos
        case .horizontalPush: return 0.65                // flexiones
        case .horizontalPull: return 0.6                 // remo invertido
        case .squat, .lunge, .hinge: return 0.75
        case .core: return 0.4
        default: return 0.5
        }
    }
}
