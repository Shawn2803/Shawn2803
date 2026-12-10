import Foundation

/// Estimaciones de una repetición máxima. Son valores *estimados*, no mediciones.
public enum OneRepMax {
    public enum Formula: String, CaseIterable, Codable, Sendable {
        case epley, brzycki
    }

    /// Por encima de estas repeticiones las fórmulas pierden fiabilidad.
    public static let maxReliableReps = 12

    /// Epley: 1RM = peso × (1 + reps / 30). Con 1 repetición devuelve el propio peso.
    public static func epley(weight: Double, reps: Int) -> Double {
        guard weight > 0, reps > 0 else { return 0 }
        if reps == 1 { return weight }
        return weight * (1 + Double(reps) / 30)
    }

    /// Brzycki: 1RM = peso × 36 / (37 − reps). No definida a partir de 37 repeticiones.
    public static func brzycki(weight: Double, reps: Int) -> Double {
        guard weight > 0, reps > 0, reps < 37 else { return 0 }
        if reps == 1 { return weight }
        return weight * 36 / (37 - Double(reps))
    }

    public static func estimate(weight: Double, reps: Int, formula: Formula) -> Double {
        switch formula {
        case .epley: return epley(weight: weight, reps: reps)
        case .brzycki: return brzycki(weight: weight, reps: reps)
        }
    }

    /// Media de Epley y Brzycki.
    public static func average(weight: Double, reps: Int) -> Double {
        let e = epley(weight: weight, reps: reps)
        let b = brzycki(weight: weight, reps: reps)
        if b == 0 { return e }
        return (e + b) / 2
    }

    public static func isReliable(reps: Int) -> Bool {
        reps >= 1 && reps <= maxReliableReps
    }

    /// Mejor 1RM estimado (Epley) entre las series de trabajo fiables de un registro.
    public static func best(in record: ExerciseSessionRecord) -> Double {
        record.workSets
            .filter { isReliable(reps: $0.reps) && $0.weight > 0 }
            .map { epley(weight: $0.weight, reps: $0.reps) }
            .max() ?? 0
    }
}
