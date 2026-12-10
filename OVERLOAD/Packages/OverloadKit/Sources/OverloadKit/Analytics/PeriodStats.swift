import Foundation

/// Resumen de un periodo (semana, mes, año).
public struct PeriodSummary: Hashable, Sendable {
    public var workouts: Int
    public var volume: Double
    public var durationSeconds: Double
    public var effectiveSets: Int
    public var totalReps: Int

    public init(workouts: Int = 0, volume: Double = 0, durationSeconds: Double = 0, effectiveSets: Int = 0, totalReps: Int = 0) {
        self.workouts = workouts
        self.volume = volume
        self.durationSeconds = durationSeconds
        self.effectiveSets = effectiveSets
        self.totalReps = totalReps
    }

    public var averageDuration: Double {
        workouts > 0 ? durationSeconds / Double(workouts) : 0
    }
}

public enum PeriodStats {
    public static func summary(
        of sessions: [SessionRecord],
        in interval: DateInterval,
        bodyweight: Double?,
        resolve: (String) -> ExerciseDefinition?
    ) -> PeriodSummary {
        var summary = PeriodSummary()
        for session in sessions where session.date >= interval.start && session.date < interval.end {
            summary.workouts += 1
            summary.volume += VolumeCalculator.volume(of: session, bodyweight: bodyweight, resolve: resolve)
            summary.durationSeconds += session.durationSeconds
            summary.effectiveSets += VolumeCalculator.effectiveSets(in: session)
            summary.totalReps += VolumeCalculator.totalReps(in: session)
        }
        return summary
    }

    /// Variación relativa (0.1 = +10 %). `nil` si no hay valor previo con el que comparar.
    public static func change(current: Double, previous: Double) -> Double? {
        guard previous > 0 else { return nil }
        return (current - previous) / previous
    }

    public static func weekInterval(containing date: Date, calendar: Calendar) -> DateInterval {
        calendar.dateInterval(of: .weekOfYear, for: date) ?? DateInterval(start: date, duration: 7 * 86400)
    }

    public static func previousWeekInterval(before date: Date, calendar: Calendar) -> DateInterval {
        let current = weekInterval(containing: date, calendar: calendar)
        let start = calendar.date(byAdding: .day, value: -7, to: current.start) ?? current.start.addingTimeInterval(-7 * 86400)
        return DateInterval(start: start, end: current.start)
    }

    /// RIR medio de las series de trabajo con RIR/RPE anotado.
    public static func averageRIR(of sessions: [SessionRecord]) -> Double? {
        let values = sessions.flatMap { $0.exercises }.flatMap { $0.workSets }.compactMap { $0.effectiveRIR }
        guard !values.isEmpty else { return nil }
        return values.reduce(0, +) / Double(values.count)
    }

    /// Intensidad media relativa: peso de cada serie respecto al 1RM estimado de su propia sesión (0–1).
    public static func averageRelativeIntensity(of records: [ExerciseSessionRecord]) -> Double? {
        var values: [Double] = []
        for record in records {
            let best = OneRepMax.best(in: record)
            guard best > 0 else { continue }
            for set in record.workSets where set.weight > 0 {
                values.append(min(1, set.weight / best))
            }
        }
        guard !values.isEmpty else { return nil }
        return values.reduce(0, +) / Double(values.count)
    }
}
