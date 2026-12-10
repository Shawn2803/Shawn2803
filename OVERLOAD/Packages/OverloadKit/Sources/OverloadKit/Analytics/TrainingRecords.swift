import Foundation

/// Serie registrada, independiente de la capa de persistencia.
/// El peso siempre se almacena en kilogramos tal y como lo anotó el usuario
/// (por mancuerna en ejercicios con mancuernas, lastre en peso corporal).
public struct SetRecord: Hashable, Codable, Sendable {
    public var weight: Double
    public var reps: Int
    public var rir: Double?
    public var rpe: Double?
    public var type: SetType
    public var isCompleted: Bool

    public init(
        weight: Double,
        reps: Int,
        rir: Double? = nil,
        rpe: Double? = nil,
        type: SetType = .working,
        isCompleted: Bool = true
    ) {
        self.weight = weight
        self.reps = reps
        self.rir = rir
        self.rpe = rpe
        self.type = type
        self.isCompleted = isCompleted
    }

    /// RIR anotado o, si solo hay RPE, su equivalente (RIR ≈ 10 − RPE).
    public var effectiveRIR: Double? {
        if let rir { return rir }
        if let rpe { return max(0, 10 - rpe) }
        return nil
    }

    /// Serie completada que no es de aproximación ni de calentamiento.
    public var isWorkSet: Bool {
        isCompleted && !type.isPreparatory && reps > 0
    }
}

/// Un ejercicio dentro de una sesión.
public struct ExerciseSessionRecord: Hashable, Codable, Sendable {
    public var exerciseID: String
    public var date: Date
    public var sets: [SetRecord]
    /// Fatiga percibida de la sesión, de 1 (fresco) a 5 (agotado).
    public var fatigue: Int?
    public var painReported: Bool
    public var poorTechnique: Bool

    public init(
        exerciseID: String,
        date: Date,
        sets: [SetRecord],
        fatigue: Int? = nil,
        painReported: Bool = false,
        poorTechnique: Bool = false
    ) {
        self.exerciseID = exerciseID
        self.date = date
        self.sets = sets
        self.fatigue = fatigue
        self.painReported = painReported
        self.poorTechnique = poorTechnique
    }

    public var workSets: [SetRecord] { sets.filter { $0.isWorkSet } }
}

/// Una sesión de entrenamiento completa.
public struct SessionRecord: Identifiable, Hashable, Codable, Sendable {
    public var id: UUID
    public var name: String
    public var date: Date
    public var durationSeconds: Double
    public var exercises: [ExerciseSessionRecord]
    public var isPartial: Bool

    public init(
        id: UUID = UUID(),
        name: String,
        date: Date,
        durationSeconds: Double,
        exercises: [ExerciseSessionRecord],
        isPartial: Bool = false
    ) {
        self.id = id
        self.name = name
        self.date = date
        self.durationSeconds = durationSeconds
        self.exercises = exercises
        self.isPartial = isPartial
    }
}
