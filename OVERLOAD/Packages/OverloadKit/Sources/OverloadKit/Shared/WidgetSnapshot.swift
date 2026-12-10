import Foundation

/// Resumen que la app escribe en el App Group para que los widgets lo lean sin abrir la base de datos.
public struct WidgetSnapshot: Codable, Hashable, Sendable {
    public struct RecordItem: Codable, Hashable, Sendable {
        public var exerciseName: String
        public var detail: String
        public var date: Date

        public init(exerciseName: String, detail: String, date: Date) {
            self.exerciseName = exerciseName
            self.detail = detail
            self.date = date
        }
    }

    public struct ChallengeItem: Codable, Hashable, Sendable {
        public var title: String
        public var progress: Double
        public var caption: String

        public init(title: String, progress: Double, caption: String) {
            self.title = title
            self.progress = progress
            self.caption = caption
        }
    }

    public var updatedAt: Date
    public var todayWorkoutName: String?
    public var todayMuscles: [String]
    public var todayIsRest: Bool
    public var todayCompleted: Bool
    public var nextWorkoutName: String?
    public var nextWorkoutDate: Date?
    public var weekWorkouts: Int
    public var weekTarget: Int
    public var weekVolumeKg: Double
    public var streak: Int
    public var recentRecords: [RecordItem]
    /// Estados de los últimos días (cronológico) como `DayStatus.rawValue`.
    public var gridStatuses: [String]
    public var bodyweightKg: Double?
    public var bodyweightDeltaKg: Double?
    public var challenge: ChallengeItem?
    public var unit: WeightUnit
    /// Color de acento en hexadecimal RRGGBB.
    public var accentHex: String

    public init(
        updatedAt: Date = Date(),
        todayWorkoutName: String? = nil,
        todayMuscles: [String] = [],
        todayIsRest: Bool = false,
        todayCompleted: Bool = false,
        nextWorkoutName: String? = nil,
        nextWorkoutDate: Date? = nil,
        weekWorkouts: Int = 0,
        weekTarget: Int = 0,
        weekVolumeKg: Double = 0,
        streak: Int = 0,
        recentRecords: [RecordItem] = [],
        gridStatuses: [String] = [],
        bodyweightKg: Double? = nil,
        bodyweightDeltaKg: Double? = nil,
        challenge: ChallengeItem? = nil,
        unit: WeightUnit = .kg,
        accentHex: String = "C6FF3D"
    ) {
        self.updatedAt = updatedAt
        self.todayWorkoutName = todayWorkoutName
        self.todayMuscles = todayMuscles
        self.todayIsRest = todayIsRest
        self.todayCompleted = todayCompleted
        self.nextWorkoutName = nextWorkoutName
        self.nextWorkoutDate = nextWorkoutDate
        self.weekWorkouts = weekWorkouts
        self.weekTarget = weekTarget
        self.weekVolumeKg = weekVolumeKg
        self.streak = streak
        self.recentRecords = recentRecords
        self.gridStatuses = gridStatuses
        self.bodyweightKg = bodyweightKg
        self.bodyweightDeltaKg = bodyweightDeltaKg
        self.challenge = challenge
        self.unit = unit
        self.accentHex = accentHex
    }

    /// Datos de ejemplo para la galería de widgets y las vistas previas.
    public static var placeholder: WidgetSnapshot {
        let statuses: [String] = (0..<84).map { index in
            switch index % 7 {
            case 6: return DayStatus.rest.rawValue
            case 3: return index % 3 == 0 ? DayStatus.missed.rawValue : DayStatus.completed.rawValue
            default: return DayStatus.completed.rawValue
            }
        }
        return WidgetSnapshot(
            todayWorkoutName: "Push",
            todayMuscles: ["Pectorales", "Hombros", "Tríceps"],
            nextWorkoutName: "Piernas",
            nextWorkoutDate: Date().addingTimeInterval(86400),
            weekWorkouts: 3,
            weekTarget: 6,
            weekVolumeKg: 24850,
            streak: 12,
            recentRecords: [RecordItem(exerciseName: "Press banca", detail: "100 kg × 8", date: Date())],
            gridStatuses: statuses,
            bodyweightKg: 78.4,
            bodyweightDeltaKg: 0.6,
            challenge: ChallengeItem(title: "60 días de constancia", progress: 0.4, caption: "24/60")
        )
    }
}

public enum SharedStore {
    public static let appGroupID = "group.app.overload.shared"
    public static let snapshotKey = "widget.snapshot.v1"

    public static var defaults: UserDefaults {
        UserDefaults(suiteName: appGroupID) ?? .standard
    }

    public static func save(_ snapshot: WidgetSnapshot, to defaults: UserDefaults = SharedStore.defaults) {
        guard let data = try? JSONEncoder().encode(snapshot) else { return }
        defaults.set(data, forKey: snapshotKey)
    }

    public static func load(from defaults: UserDefaults = SharedStore.defaults) -> WidgetSnapshot? {
        guard let data = defaults.data(forKey: snapshotKey) else { return nil }
        return try? JSONDecoder().decode(WidgetSnapshot.self, from: data)
    }
}
