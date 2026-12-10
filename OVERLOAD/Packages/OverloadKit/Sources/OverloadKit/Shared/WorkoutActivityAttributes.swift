#if os(iOS)
import ActivityKit
import Foundation

/// Atributos de la Live Activity (Dynamic Island y pantalla de bloqueo), compartidos por la app y la extensión.
public struct WorkoutActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable, Sendable {
        public var exerciseName: String
        public var setIndex: Int
        public var setCount: Int
        /// Fin del descanso en curso; `nil` si no hay descanso activo.
        public var restEndsAt: Date?
        public var restTotalSeconds: Double
        public var completedSets: Int

        public init(
            exerciseName: String,
            setIndex: Int,
            setCount: Int,
            restEndsAt: Date? = nil,
            restTotalSeconds: Double = 0,
            completedSets: Int = 0
        ) {
            self.exerciseName = exerciseName
            self.setIndex = setIndex
            self.setCount = setCount
            self.restEndsAt = restEndsAt
            self.restTotalSeconds = restTotalSeconds
            self.completedSets = completedSets
        }
    }

    public var workoutName: String
    public var startedAt: Date
    public var accentHex: String

    public init(workoutName: String, startedAt: Date, accentHex: String) {
        self.workoutName = workoutName
        self.startedAt = startedAt
        self.accentHex = accentHex
    }
}
#endif
