import Foundation

/// Mensajes intercambiados entre el iPhone y el Apple Watch mediante WatchConnectivity.
public struct WatchWorkoutState: Codable, Hashable, Sendable {
    public struct ExerciseItem: Codable, Hashable, Sendable, Identifiable {
        public var id: UUID
        public var name: String
        public var sets: [SetItem]

        public init(id: UUID, name: String, sets: [SetItem]) {
            self.id = id
            self.name = name
            self.sets = sets
        }
    }

    public struct SetItem: Codable, Hashable, Sendable, Identifiable {
        public var id: UUID
        public var weightKg: Double
        public var reps: Int
        public var isCompleted: Bool
        public var previous: String?

        public init(id: UUID, weightKg: Double, reps: Int, isCompleted: Bool, previous: String? = nil) {
            self.id = id
            self.weightKg = weightKg
            self.reps = reps
            self.isCompleted = isCompleted
            self.previous = previous
        }
    }

    public var isActive: Bool
    public var workoutName: String
    public var startedAt: Date?
    public var exercises: [ExerciseItem]
    public var restEndsAt: Date?
    public var unit: WeightUnit

    public init(
        isActive: Bool,
        workoutName: String = "",
        startedAt: Date? = nil,
        exercises: [ExerciseItem] = [],
        restEndsAt: Date? = nil,
        unit: WeightUnit = .kg
    ) {
        self.isActive = isActive
        self.workoutName = workoutName
        self.startedAt = startedAt
        self.exercises = exercises
        self.restEndsAt = restEndsAt
        self.unit = unit
    }

    public static let idle = WatchWorkoutState(isActive: false)
}

public enum WatchCommand: Codable, Hashable, Sendable {
    case requestState
    case completeSet(setID: UUID, weightKg: Double, reps: Int)
    case skipRest
    case finishWorkout
}

public enum WatchCodec {
    public static let stateKey = "state"
    public static let commandKey = "command"

    public static func encode<T: Encodable>(_ value: T, key: String) -> [String: Any] {
        guard let data = try? JSONEncoder().encode(value) else { return [:] }
        return [key: data]
    }

    public static func decode<T: Decodable>(_ type: T.Type, from message: [String: Any], key: String) -> T? {
        guard let data = message[key] as? Data else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }
}
