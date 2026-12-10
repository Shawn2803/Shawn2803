import Foundation

/// Texto bilingüe (español como idioma principal, inglés secundario).
public struct L10n: Hashable, Codable, Sendable {
    public let es: String
    public let en: String

    public init(_ es: String, _ en: String) {
        self.es = es
        self.en = en
    }

    /// Devuelve el texto según el idioma preferido del sistema.
    public var localized: String {
        let code = Locale.preferredLanguages.first ?? "es"
        return code.hasPrefix("en") ? en : es
    }

    public func text(for languageCode: String) -> String {
        languageCode.hasPrefix("en") ? en : es
    }
}

// MARK: - Músculos

public enum MuscleGroup: String, CaseIterable, Codable, Sendable, Identifiable {
    case chest, lats, traps
    case frontDelts, sideDelts, rearDelts
    case biceps, triceps, forearms
    case abs, lowerBack
    case quads, hamstrings, glutes, adductors, calves

    public var id: String { rawValue }

    public var name: L10n {
        switch self {
        case .chest: return L10n("Pectorales", "Chest")
        case .lats: return L10n("Dorsales", "Lats")
        case .traps: return L10n("Trapecios", "Traps")
        case .frontDelts: return L10n("Deltoides anterior", "Front delts")
        case .sideDelts: return L10n("Deltoides lateral", "Side delts")
        case .rearDelts: return L10n("Deltoides posterior", "Rear delts")
        case .biceps: return L10n("Bíceps", "Biceps")
        case .triceps: return L10n("Tríceps", "Triceps")
        case .forearms: return L10n("Antebrazos", "Forearms")
        case .abs: return L10n("Abdominales", "Abs")
        case .lowerBack: return L10n("Lumbares", "Lower back")
        case .quads: return L10n("Cuádriceps", "Quads")
        case .hamstrings: return L10n("Isquiotibiales", "Hamstrings")
        case .glutes: return L10n("Glúteos", "Glutes")
        case .adductors: return L10n("Aductores", "Adductors")
        case .calves: return L10n("Gemelos", "Calves")
        }
    }

    /// Horas de referencia para una recuperación completa tras un estímulo moderado.
    /// Es un valor heurístico usado solo para la *estimación* de recuperación.
    public var baseRecoveryHours: Double {
        switch self {
        case .quads, .hamstrings, .glutes, .lowerBack: return 72
        case .chest, .lats, .traps, .adductors: return 60
        case .frontDelts, .sideDelts, .rearDelts, .biceps, .triceps: return 48
        case .forearms, .abs, .calves: return 36
        }
    }

    public enum Region: String, CaseIterable, Codable, Sendable {
        case push, pull, legs, core
    }

    public var region: Region {
        switch self {
        case .chest, .frontDelts, .sideDelts, .triceps: return .push
        case .lats, .traps, .rearDelts, .biceps, .forearms: return .pull
        case .quads, .hamstrings, .glutes, .adductors, .calves: return .legs
        case .abs, .lowerBack: return .core
        }
    }
}

// MARK: - Equipamiento y clasificación

public enum Equipment: String, CaseIterable, Codable, Sendable, Identifiable {
    case barbell, dumbbell, cable, machine, smith, bodyweight, band, kettlebell

    public var id: String { rawValue }

    public var name: L10n {
        switch self {
        case .barbell: return L10n("Barra olímpica", "Barbell")
        case .dumbbell: return L10n("Mancuernas", "Dumbbells")
        case .cable: return L10n("Poleas", "Cables")
        case .machine: return L10n("Máquina", "Machine")
        case .smith: return L10n("Smith", "Smith machine")
        case .bodyweight: return L10n("Peso corporal", "Bodyweight")
        case .band: return L10n("Bandas elásticas", "Bands")
        case .kettlebell: return L10n("Kettlebell", "Kettlebell")
        }
    }
}

public enum MovementPattern: String, CaseIterable, Codable, Sendable, Identifiable {
    case horizontalPush, verticalPush, horizontalPull, verticalPull
    case squat, hinge, lunge
    case elbowFlexion, elbowExtension
    case shoulderRaise, hipAbduction, hipAdduction
    case kneeFlexion, kneeExtension
    case calfRaise, core, carry

    public var id: String { rawValue }

    public var name: L10n {
        switch self {
        case .horizontalPush: return L10n("Empuje horizontal", "Horizontal push")
        case .verticalPush: return L10n("Empuje vertical", "Vertical push")
        case .horizontalPull: return L10n("Tracción horizontal", "Horizontal pull")
        case .verticalPull: return L10n("Tracción vertical", "Vertical pull")
        case .squat: return L10n("Sentadilla", "Squat")
        case .hinge: return L10n("Bisagra de cadera", "Hip hinge")
        case .lunge: return L10n("Zancada", "Lunge")
        case .elbowFlexion: return L10n("Flexión de codo", "Elbow flexion")
        case .elbowExtension: return L10n("Extensión de codo", "Elbow extension")
        case .shoulderRaise: return L10n("Elevación de hombro", "Shoulder raise")
        case .hipAbduction: return L10n("Abducción de cadera", "Hip abduction")
        case .hipAdduction: return L10n("Aducción de cadera", "Hip adduction")
        case .kneeFlexion: return L10n("Flexión de rodilla", "Knee flexion")
        case .kneeExtension: return L10n("Extensión de rodilla", "Knee extension")
        case .calfRaise: return L10n("Elevación de talones", "Calf raise")
        case .core: return L10n("Core", "Core")
        case .carry: return L10n("Transporte", "Carry")
        }
    }
}

public enum Difficulty: String, CaseIterable, Codable, Sendable, Identifiable {
    case beginner, intermediate, advanced

    public var id: String { rawValue }

    public var name: L10n {
        switch self {
        case .beginner: return L10n("Principiante", "Beginner")
        case .intermediate: return L10n("Intermedio", "Intermediate")
        case .advanced: return L10n("Avanzado", "Advanced")
        }
    }
}

/// Cómo se interpreta el peso anotado para calcular el volumen externo.
public enum LoadKind: String, CaseIterable, Codable, Sendable {
    /// El peso anotado es la carga total (barra + discos, Smith).
    case totalLoad
    /// El peso anotado es por mancuerna/kettlebell y se usan dos (×2).
    case perHandPair
    /// Una sola mancuerna/kettlebell o trabajo unilateral: el peso anotado es la carga.
    case singleImplement
    /// Peso corporal más lastre opcional. El volumen usa una fracción del peso corporal.
    case bodyweight
    /// Carga de máquina o polea: no es comparable con peso libre.
    case machineStack
}

// MARK: - Series

public enum SetType: String, CaseIterable, Codable, Sendable, Identifiable {
    case approach, warmup, working, dropSet, restPause, superset, toFailure, backOff, topSet

    public var id: String { rawValue }

    public var name: L10n {
        switch self {
        case .approach: return L10n("Aproximación", "Approach")
        case .warmup: return L10n("Calentamiento", "Warm-up")
        case .working: return L10n("Efectiva", "Working")
        case .dropSet: return L10n("Drop set", "Drop set")
        case .restPause: return L10n("Rest-pause", "Rest-pause")
        case .superset: return L10n("Superserie", "Superset")
        case .toFailure: return L10n("Al fallo", "To failure")
        case .backOff: return L10n("Back-off", "Back-off")
        case .topSet: return L10n("Top set", "Top set")
        }
    }

    /// Abreviatura de una o dos letras para la tabla de series.
    public var badge: String {
        switch self {
        case .approach: return "A"
        case .warmup: return "C"
        case .working: return ""
        case .dropSet: return "D"
        case .restPause: return "RP"
        case .superset: return "SS"
        case .toFailure: return "F"
        case .backOff: return "B"
        case .topSet: return "T"
        }
    }

    /// Las series de aproximación y calentamiento nunca cuentan como trabajo efectivo.
    public var isPreparatory: Bool {
        self == .approach || self == .warmup
    }
}

// MARK: - Unidades

public enum WeightUnit: String, CaseIterable, Codable, Sendable, Identifiable {
    case kg, lb

    public var id: String { rawValue }
    public var symbol: String { rawValue }

    public static let poundsPerKilogram = 2.20462262185

    /// Convierte un valor almacenado en kilogramos a esta unidad.
    public func fromKilograms(_ kg: Double) -> Double {
        self == .kg ? kg : kg * Self.poundsPerKilogram
    }

    /// Convierte un valor expresado en esta unidad a kilogramos.
    public func toKilograms(_ value: Double) -> Double {
        self == .kg ? value : value / Self.poundsPerKilogram
    }

    /// Incrementos habituales de carga disponibles en esta unidad.
    public var commonIncrements: [Double] {
        self == .kg ? [1, 2, 2.5, 5] : [2.5, 5, 10]
    }
}

public enum TrainingGoal: String, CaseIterable, Codable, Sendable, Identifiable {
    case cut, maintain, bulk

    public var id: String { rawValue }

    public var name: L10n {
        switch self {
        case .cut: return L10n("Definición", "Cut")
        case .maintain: return L10n("Mantenimiento", "Maintenance")
        case .bulk: return L10n("Ganancia muscular", "Muscle gain")
        }
    }
}
