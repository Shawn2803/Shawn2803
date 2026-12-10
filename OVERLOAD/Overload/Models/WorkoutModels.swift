import Foundation
import SwiftData
import OverloadKit

/// Sesión de entrenamiento. Mientras `endedAt` es `nil` la sesión está en curso.
@Model
final class WorkoutSession {
    var id: UUID = UUID()
    var name: String = ""
    var startedAt: Date = Date()
    var endedAt: Date?
    var isPartial: Bool = false
    var notes: String = ""
    /// Fatiga percibida de 1 (fresco) a 5 (agotado).
    var fatigue: Int?
    var routineDayID: UUID?
    var programID: UUID?
    /// UUID del HKWorkout guardado, para no duplicar entrenamientos en Apple Salud.
    var healthKitUUID: String?
    var isDemo: Bool = false
    @Relationship(deleteRule: .cascade, inverse: \WorkoutExercise.session)
    var exercises: [WorkoutExercise] = []

    init(name: String, startedAt: Date = Date()) {
        self.id = UUID()
        self.name = name
        self.startedAt = startedAt
    }

    var isActive: Bool { endedAt == nil }

    var duration: TimeInterval {
        (endedAt ?? Date()).timeIntervalSince(startedAt)
    }

    var sortedExercises: [WorkoutExercise] {
        exercises.sorted { $0.order < $1.order }
    }

    var completedSetCount: Int {
        exercises.reduce(0) { total, exercise in
            total + exercise.sets.filter { $0.isCompleted }.count
        }
    }

    var totalSetCount: Int {
        exercises.reduce(0) { $0 + $1.sets.count }
    }

    /// Representación independiente de la persistencia para los motores de análisis.
    var record: SessionRecord {
        SessionRecord(
            id: id,
            name: name,
            date: startedAt,
            durationSeconds: duration,
            exercises: sortedExercises.map { $0.record },
            isPartial: isPartial
        )
    }
}

@Model
final class WorkoutExercise {
    var id: UUID = UUID()
    var exerciseID: String = ""
    var order: Int = 0
    var notes: String = ""
    var painReported: Bool = false
    var poorTechnique: Bool = false
    var restSeconds: Int = 120
    var repMin: Int = 8
    var repMax: Int = 12
    var targetRIR: Double = 2
    var supersetGroup: Int?
    var session: WorkoutSession?
    @Relationship(deleteRule: .cascade, inverse: \WorkoutSet.exercise)
    var sets: [WorkoutSet] = []

    init(exerciseID: String, order: Int) {
        self.id = UUID()
        self.exerciseID = exerciseID
        self.order = order
    }

    var sortedSets: [WorkoutSet] {
        sets.sorted { $0.order < $1.order }
    }

    var definition: ExerciseDefinition? {
        ExerciseLibrary.shared.exercise(id: exerciseID)
    }

    var displayName: String {
        definition?.name.localized ?? exerciseID
    }

    var record: ExerciseSessionRecord {
        ExerciseSessionRecord(
            exerciseID: exerciseID,
            date: session?.startedAt ?? Date(),
            sets: sortedSets.map { $0.record },
            fatigue: session?.fatigue,
            painReported: painReported,
            poorTechnique: poorTechnique
        )
    }
}

@Model
final class WorkoutSet {
    var id: UUID = UUID()
    var order: Int = 0
    var typeRaw: String = SetType.working.rawValue
    /// Peso en kilogramos tal y como lo anota el usuario (por mancuerna, lastre, etc.).
    var weight: Double = 0
    var reps: Int = 0
    var rir: Double?
    var rpe: Double?
    var isCompleted: Bool = false
    var completedAt: Date?
    /// Duración de la serie en segundos (opcional).
    var durationSeconds: Double?
    /// Tempo de ejecución opcional, p. ej. "3-1-1-0".
    var tempo: String = ""
    var note: String = ""
    var exercise: WorkoutExercise?

    init(order: Int, type: SetType = .working, weight: Double = 0, reps: Int = 0) {
        self.id = UUID()
        self.order = order
        self.typeRaw = type.rawValue
        self.weight = weight
        self.reps = reps
    }

    var type: SetType {
        get { SetType(rawValue: typeRaw) ?? .working }
        set { typeRaw = newValue.rawValue }
    }

    var record: SetRecord {
        SetRecord(weight: weight, reps: reps, rir: rir, rpe: rpe, type: type, isCompleted: isCompleted)
    }
}

/// Récord personal detectado y guardado al finalizar una sesión.
@Model
final class PersonalRecordEntry {
    var id: UUID = UUID()
    var kindRaw: String = PersonalRecordKind.maxWeight.rawValue
    var exerciseID: String?
    var value: Double = 0
    var previousValue: Double?
    var weight: Double?
    var reps: Int?
    var date: Date = Date()
    var sessionID: UUID?

    init(record: PersonalRecord, sessionID: UUID?) {
        self.id = record.id
        self.kindRaw = record.kind.rawValue
        self.exerciseID = record.exerciseID
        self.value = record.value
        self.previousValue = record.previousValue
        self.weight = record.weight
        self.reps = record.reps
        self.date = record.date
        self.sessionID = sessionID
    }

    var kind: PersonalRecordKind {
        PersonalRecordKind(rawValue: kindRaw) ?? .maxWeight
    }

    var exerciseName: String? {
        guard let exerciseID else { return nil }
        return ExerciseLibrary.shared.exercise(id: exerciseID)?.name.localized ?? exerciseID
    }

    var record: PersonalRecord {
        PersonalRecord(id: id, kind: kind, exerciseID: exerciseID, value: value, previousValue: previousValue,
                       weight: weight, reps: reps, date: date)
    }
}
