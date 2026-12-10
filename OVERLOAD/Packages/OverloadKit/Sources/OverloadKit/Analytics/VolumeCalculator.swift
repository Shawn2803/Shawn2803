import Foundation

/// Recuento de series por músculo, separando trabajo directo e indirecto.
public struct MuscleSetCount: Hashable, Sendable {
    public var direct: Int
    public var indirect: Int

    public init(direct: Int = 0, indirect: Int = 0) {
        self.direct = direct
        self.indirect = indirect
    }

    /// Series ponderadas: cada serie indirecta cuenta la mitad para no sobreestimar el volumen.
    public var weighted: Double { Double(direct) + Double(indirect) * VolumeCalculator.indirectSetWeight }
}

public enum VolumeCalculator {
    /// Peso relativo de una serie indirecta (músculo secundario) frente a una directa.
    public static let indirectSetWeight = 0.5
    /// Una serie con más RIR que este valor se considera demasiado alejada del fallo para contar como efectiva.
    public static let maxRIRForEffectiveSet = 4.0
    /// Peso corporal de referencia cuando el usuario aún no ha registrado el suyo.
    public static let fallbackBodyweight = 75.0

    /// Carga externa movida en cada repetición, según el tipo de ejercicio.
    public static func loadPerRep(weight: Double, exercise: ExerciseDefinition, bodyweight: Double?) -> Double {
        switch exercise.loadKind {
        case .totalLoad, .singleImplement, .machineStack:
            return max(0, weight)
        case .perHandPair:
            return max(0, weight) * 2
        case .bodyweight:
            let bw = bodyweight ?? fallbackBodyweight
            return max(0, bw * exercise.bodyweightFraction + weight)
        }
    }

    /// Volumen externo de una serie (kg). Las series de calentamiento y aproximación no suman.
    public static func volume(of set: SetRecord, exercise: ExerciseDefinition, bodyweight: Double?) -> Double {
        guard set.isWorkSet else { return 0 }
        return loadPerRep(weight: set.weight, exercise: exercise, bodyweight: bodyweight) * Double(set.reps)
    }

    public static func volume(of record: ExerciseSessionRecord, exercise: ExerciseDefinition, bodyweight: Double?) -> Double {
        record.sets.reduce(0) { $0 + volume(of: $1, exercise: exercise, bodyweight: bodyweight) }
    }

    /// Volumen total de la sesión. Los ejercicios desconocidos se tratan como carga total.
    public static func volume(
        of session: SessionRecord,
        bodyweight: Double?,
        resolve: (String) -> ExerciseDefinition?
    ) -> Double {
        session.exercises.reduce(0) { total, record in
            if let exercise = resolve(record.exerciseID) {
                return total + volume(of: record, exercise: exercise, bodyweight: bodyweight)
            }
            let raw = record.workSets.reduce(0.0) { $0 + $1.weight * Double($1.reps) }
            return total + raw
        }
    }

    /// Una serie efectiva es una serie de trabajo completada y suficientemente cercana al fallo.
    /// Si no se anotó RIR ni RPE se asume que fue efectiva.
    public static func isEffective(_ set: SetRecord) -> Bool {
        guard set.isWorkSet else { return false }
        if let rir = set.effectiveRIR { return rir <= maxRIRForEffectiveSet }
        return true
    }

    public static func effectiveSets(in record: ExerciseSessionRecord) -> Int {
        record.sets.filter { isEffective($0) }.count
    }

    public static func effectiveSets(in session: SessionRecord) -> Int {
        session.exercises.reduce(0) { $0 + effectiveSets(in: $1) }
    }

    public static func totalReps(in session: SessionRecord) -> Int {
        session.exercises.reduce(0) { total, record in
            total + record.workSets.reduce(0) { $0 + $1.reps }
        }
    }

    /// Series efectivas por grupo muscular, diferenciando directas (músculo principal) e indirectas (secundarios).
    public static func muscleSets(
        in sessions: [SessionRecord],
        resolve: (String) -> ExerciseDefinition?
    ) -> [MuscleGroup: MuscleSetCount] {
        var result: [MuscleGroup: MuscleSetCount] = [:]
        for session in sessions {
            for record in session.exercises {
                guard let exercise = resolve(record.exerciseID) else { continue }
                let count = effectiveSets(in: record)
                guard count > 0 else { continue }
                result[exercise.primary, default: MuscleSetCount()].direct += count
                for muscle in exercise.secondary where muscle != exercise.primary {
                    result[muscle, default: MuscleSetCount()].indirect += count
                }
            }
        }
        return result
    }

    /// Volumen externo (kg) atribuido al músculo principal de cada ejercicio.
    /// No debe usarse para comparar estímulos entre ejercicios biomecánicamente distintos.
    public static func muscleVolume(
        in sessions: [SessionRecord],
        bodyweight: Double?,
        resolve: (String) -> ExerciseDefinition?
    ) -> [MuscleGroup: Double] {
        var result: [MuscleGroup: Double] = [:]
        for session in sessions {
            for record in session.exercises {
                guard let exercise = resolve(record.exerciseID) else { continue }
                result[exercise.primary, default: 0] += volume(of: record, exercise: exercise, bodyweight: bodyweight)
            }
        }
        return result
    }
}
