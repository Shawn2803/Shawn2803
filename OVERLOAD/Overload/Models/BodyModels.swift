import Foundation
import SwiftData
import OverloadKit

/// Medición corporal (báscula, InBody, cinta métrica). Privada: nunca se comparte automáticamente.
@Model
final class BodyMeasurement {
    var id: UUID = UUID()
    var date: Date = Date()
    /// Kilogramos.
    var weight: Double?
    /// Porcentaje (0–100).
    var bodyFat: Double?
    /// Masa muscular en kilogramos.
    var muscleMass: Double?
    /// Perímetros en centímetros.
    var arm: Double?
    var chest: Double?
    var waist: Double?
    var leg: Double?
    var shoulders: Double?
    /// "manual", "inbody", "scale", "health".
    var source: String = "manual"
    var notes: String = ""

    init(date: Date = Date()) {
        self.id = UUID()
        self.date = date
    }
}

enum PhotoPose: String, CaseIterable, Identifiable {
    case front, side, back

    var id: String { rawValue }

    var name: L10n {
        switch self {
        case .front: return L10n("Frontal", "Front")
        case .side: return L10n("Lateral", "Side")
        case .back: return L10n("Posterior", "Back")
        }
    }
}

/// Fotografía de progreso. El archivo vive en el contenedor privado de la app con protección de datos.
@Model
final class ProgressPhoto {
    var id: UUID = UUID()
    var date: Date = Date()
    var poseRaw: String = PhotoPose.front.rawValue
    var filename: String = ""
    var weight: Double?

    init(date: Date, pose: PhotoPose, filename: String, weight: Double?) {
        self.id = UUID()
        self.date = date
        self.poseRaw = pose.rawValue
        self.filename = filename
        self.weight = weight
    }

    var pose: PhotoPose { PhotoPose(rawValue: poseRaw) ?? .front }
}

enum ChallengeKind: String, CaseIterable, Identifiable {
    /// Días de constancia sin entrenamientos omitidos.
    case consistencyDays
    /// Número de entrenamientos completados.
    case workoutCount
    /// Semanas de un bloque (p. ej. 12 semanas de hipertrofia).
    case programWeeks
    /// Mejorar el 1RM estimado de un ejercicio hasta un objetivo (kg).
    case exerciseStrength
    /// Volumen total acumulado (kg).
    case totalVolume

    var id: String { rawValue }

    var name: L10n {
        switch self {
        case .consistencyDays: return L10n("Días de constancia", "Consistency days")
        case .workoutCount: return L10n("Entrenamientos", "Workouts")
        case .programWeeks: return L10n("Semanas de programa", "Program weeks")
        case .exerciseStrength: return L10n("Fuerza en un ejercicio", "Exercise strength")
        case .totalVolume: return L10n("Volumen acumulado", "Total volume")
        }
    }
}

@Model
final class Challenge {
    var id: UUID = UUID()
    var title: String = ""
    var kindRaw: String = ChallengeKind.consistencyDays.rawValue
    var target: Double = 60
    var exerciseID: String?
    var startDate: Date = Date()
    var endDate: Date?
    var completedAt: Date?

    init(title: String, kind: ChallengeKind, target: Double, exerciseID: String? = nil, startDate: Date = Date(), endDate: Date? = nil) {
        self.id = UUID()
        self.title = title
        self.kindRaw = kind.rawValue
        self.target = target
        self.exerciseID = exerciseID
        self.startDate = startDate
        self.endDate = endDate
    }

    var kind: ChallengeKind { ChallengeKind(rawValue: kindRaw) ?? .consistencyDays }
}

/// Publicación del feed. En esta versión el feed es local al dispositivo (ver docs/BACKEND.md).
@Model
final class SocialPost {
    var id: UUID = UUID()
    var date: Date = Date()
    var authorName: String = ""
    /// "workout", "record", "routine", "progress".
    var kindRaw: String = "workout"
    var title: String = ""
    var body: String = ""
    var sessionID: UUID?
    var durationSeconds: Double = 0
    var exerciseCount: Int = 0
    var effectiveSets: Int = 0
    var volumeKg: Double = 0
    var recordCount: Int = 0
    var reactions: Int = 0
    var didReact: Bool = false
    var comments: [String] = []
    var isMine: Bool = true

    init(authorName: String, kind: String, title: String, body: String = "") {
        self.id = UUID()
        self.date = Date()
        self.authorName = authorName
        self.kindRaw = kind
        self.title = title
        self.body = body
    }
}

enum OverloadSchema {
    static let models: [any PersistentModel.Type] = [
        Program.self, RoutineDay.self, RoutineExercise.self,
        WorkoutSession.self, WorkoutExercise.self, WorkoutSet.self,
        PersonalRecordEntry.self, CustomExercise.self, ExerciseSettings.self,
        BodyMeasurement.self, ProgressPhoto.self, Challenge.self, SocialPost.self
    ]

    static func makeContainer(inMemory: Bool = false) throws -> ModelContainer {
        let schema = Schema(models)
        if !inMemory {
            // En el primer arranque la carpeta aún no existe; crearla evita el reintento de Core Data.
            let support = URL.applicationSupportDirectory
            try? FileManager.default.createDirectory(at: support, withIntermediateDirectories: true)
        }
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: inMemory)
        return try ModelContainer(for: schema, configurations: [configuration])
    }
}
