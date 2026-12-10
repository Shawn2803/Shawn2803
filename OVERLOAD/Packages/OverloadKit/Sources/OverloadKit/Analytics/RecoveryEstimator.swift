import Foundation

/// Estimación heurística de recuperación muscular a partir de los registros.
/// NO es una medición fisiológica: solo combina series recientes y tiempo transcurrido.
public enum RecoveryEstimator {
    /// Series ponderadas que se consideran un estímulo "completo" para un músculo en una sesión.
    public static let referenceSets = 8.0
    /// Ventana de sesiones que se tienen en cuenta.
    public static let lookbackHours = 120.0

    /// Devuelve la recuperación estimada (0 = recién entrenado, 1 = recuperado) de cada músculo.
    public static func recovery(
        sessions: [SessionRecord],
        now: Date,
        resolve: (String) -> ExerciseDefinition?
    ) -> [MuscleGroup: Double] {
        var residual: [MuscleGroup: Double] = [:]
        for session in sessions {
            let end = session.date.addingTimeInterval(session.durationSeconds)
            let elapsedHours = now.timeIntervalSince(end) / 3600
            guard elapsedHours >= 0, elapsedHours <= lookbackHours else { continue }
            let counts = VolumeCalculator.muscleSets(in: [session], resolve: resolve)
            for (muscle, count) in counts {
                let stimulus = min(1.5, max(0.25, count.weighted / referenceSets))
                let recoveryHours = muscle.baseRecoveryHours * stimulus
                let remaining = max(0, 1 - elapsedHours / recoveryHours)
                let fatigue = min(1, stimulus) * remaining
                residual[muscle, default: 0] += fatigue
            }
        }
        var result: [MuscleGroup: Double] = [:]
        for muscle in MuscleGroup.allCases {
            result[muscle] = 1 - min(1, residual[muscle] ?? 0)
        }
        return result
    }

    /// Media de recuperación de un conjunto de músculos (para "listo para entrenar").
    public static func readiness(for muscles: [MuscleGroup], recovery: [MuscleGroup: Double]) -> Double {
        guard !muscles.isEmpty else { return 1 }
        let total = muscles.reduce(0.0) { $0 + (recovery[$1] ?? 1) }
        return total / Double(muscles.count)
    }
}
