import Foundation
import SwiftData
import OverloadKit

/// Fotografía del estado de entrenamiento del usuario, calculada a partir de la base de datos.
/// La usan el dashboard, la pestaña de progreso, los widgets y las tarjetas para compartir.
struct TrainingSnapshot {
    var now: Date
    var calendar: Calendar
    /// Sesiones finalizadas, de la más reciente a la más antigua.
    var sessions: [SessionRecord]
    var bodyweight: Double?
    var program: Program?
    var thisWeek: PeriodSummary
    var lastWeek: PeriodSummary
    var streak: Int
    /// Recuperación estimada (0–1) por músculo. Es una estimación, no una medición.
    var recovery: [MuscleGroup: Double]
    /// Series efectivas de los últimos 7 días por músculo.
    var weekMuscleSets: [MuscleGroup: MuscleSetCount]
    var todayDay: RoutineDay?
    var todayCompleted: Bool
    var nextDay: RoutineDay?
    var nextDate: Date?
    var recentRecords: [PersonalRecordEntry]
    var totalWorkouts: Int
    var trackingStart: Date?

    /// Hoy es descanso programado (hay programa activo y hoy no toca entrenar).
    var todayIsRest: Bool {
        program != nil && todayDay == nil
    }

    var weeklyTarget: Int {
        program?.days.count ?? 0
    }

    var completedDays: Set<Date> {
        ConsistencyCalendar.days(from: sessions.filter { !$0.isPartial }.map { $0.date }, calendar: calendar)
    }

    var partialDays: Set<Date> {
        ConsistencyCalendar.days(from: sessions.filter { $0.isPartial }.map { $0.date }, calendar: calendar)
    }

    /// Cuadrícula de constancia de los últimos `days` días.
    func grid(days: Int) -> [CalendarDay] {
        ConsistencyCalendar.grid(
            days: days, completed: completedDays, partial: partialDays,
            trainingWeekdays: program?.trainingWeekdays, trackingStart: trackingStart,
            today: now, calendar: calendar
        )
    }

    func sessions(in interval: DateInterval) -> [SessionRecord] {
        sessions.filter { $0.date >= interval.start && $0.date < interval.end }
    }

    func sessions(lastDays days: Int) -> [SessionRecord] {
        let cutoff = now.addingTimeInterval(-Double(days) * 86400)
        return sessions.filter { $0.date >= cutoff }
    }

    func summary(lastDays days: Int) -> PeriodSummary {
        let interval = DateInterval(start: now.addingTimeInterval(-Double(days) * 86400), end: now.addingTimeInterval(1))
        return PeriodStats.summary(of: sessions, in: interval, bodyweight: bodyweight, resolve: ExerciseLibrary.resolve)
    }

    func volume(of session: SessionRecord) -> Double {
        VolumeCalculator.volume(of: session, bodyweight: bodyweight, resolve: ExerciseLibrary.resolve)
    }

    /// Historial de un ejercicio, del más reciente al más antiguo.
    func history(for exerciseID: String) -> [ExerciseSessionRecord] {
        sessions.flatMap { $0.exercises }.filter { $0.exerciseID == exerciseID && !$0.workSets.isEmpty }
    }

    /// Ejercicios con historial, ordenados por número de sesiones.
    var trainedExerciseIDs: [String] {
        var counts: [String: Int] = [:]
        for session in sessions {
            for exercise in session.exercises where !exercise.workSets.isEmpty {
                counts[exercise.exerciseID, default: 0] += 1
            }
        }
        return counts.sorted { lhs, rhs in
            if lhs.value != rhs.value { return lhs.value > rhs.value }
            return lhs.key < rhs.key
        }.map { $0.key }
    }
}

struct ChallengeProgress {
    var current: Double
    var target: Double
    var caption: String

    var fraction: Double {
        target > 0 ? min(1, max(0, current / target)) : 0
    }

    var isComplete: Bool { current >= target && target > 0 }
}

enum StatsService {
    static func snapshot(context: ModelContext, now: Date = Date(), calendar: Calendar = .current) -> TrainingSnapshot {
        let repository = WorkoutRepository(context: context)
        let sessions = repository.records()
        let bodyweight = repository.latestBodyweight()
        let program = repository.activeProgram()
        let trackingStart = AppSettings.shared.trackingStart ?? sessions.last?.date

        let thisWeekInterval = PeriodStats.weekInterval(containing: now, calendar: calendar)
        let lastWeekInterval = PeriodStats.previousWeekInterval(before: now, calendar: calendar)
        let thisWeek = PeriodStats.summary(of: sessions, in: thisWeekInterval, bodyweight: bodyweight, resolve: ExerciseLibrary.resolve)
        let lastWeek = PeriodStats.summary(of: sessions, in: lastWeekInterval, bodyweight: bodyweight, resolve: ExerciseLibrary.resolve)

        let completed = ConsistencyCalendar.days(from: sessions.filter { !$0.isPartial }.map { $0.date }, calendar: calendar)
        let partial = ConsistencyCalendar.days(from: sessions.filter { $0.isPartial }.map { $0.date }, calendar: calendar)
        let streak = ConsistencyCalendar.currentStreak(
            completed: completed, partial: partial, trainingWeekdays: program?.trainingWeekdays,
            trackingStart: trackingStart, today: now, calendar: calendar
        )

        let recovery = RecoveryEstimator.recovery(sessions: sessions, now: now, resolve: ExerciseLibrary.resolve)
        let weekCutoff = now.addingTimeInterval(-7 * 86400)
        let weekSets = VolumeCalculator.muscleSets(in: sessions.filter { $0.date >= weekCutoff }, resolve: ExerciseLibrary.resolve)

        let todayStart = calendar.startOfDay(for: now)
        let weekday = calendar.component(.weekday, from: now)
        let todayDay = program?.day(forWeekday: weekday)
        let todayCompleted = completed.contains(todayStart) || partial.contains(todayStart)

        var nextDay: RoutineDay?
        var nextDate: Date?
        if let program {
            let startOffset = (todayDay != nil && !todayCompleted) ? 0 : 1
            for offset in startOffset..<(startOffset + 7) {
                guard let date = calendar.date(byAdding: .day, value: offset, to: todayStart) else { continue }
                let candidateWeekday = calendar.component(.weekday, from: date)
                if let day = program.day(forWeekday: candidateWeekday) {
                    if offset == 0 { continue }
                    nextDay = day
                    nextDate = date
                    break
                }
            }
        }

        return TrainingSnapshot(
            now: now,
            calendar: calendar,
            sessions: sessions,
            bodyweight: bodyweight,
            program: program,
            thisWeek: thisWeek,
            lastWeek: lastWeek,
            streak: streak,
            recovery: recovery,
            weekMuscleSets: weekSets,
            todayDay: todayDay,
            todayCompleted: todayCompleted,
            nextDay: nextDay,
            nextDate: nextDate,
            recentRecords: Array(repository.personalRecords().prefix(12)),
            totalWorkouts: sessions.count,
            trackingStart: trackingStart
        )
    }

    /// Progreso de un desafío a partir del estado actual.
    static func progress(for challenge: Challenge, snapshot: TrainingSnapshot) -> ChallengeProgress {
        let unit = AppSettings.shared.unit
        let since = snapshot.sessions.filter { $0.date >= challenge.startDate }
        switch challenge.kind {
        case .consistencyDays:
            let days = snapshot.calendar.dateComponents(
                [.day], from: snapshot.calendar.startOfDay(for: challenge.startDate),
                to: snapshot.calendar.startOfDay(for: snapshot.now)
            ).day ?? 0
            let elapsed = Double(max(0, days + 1))
            let grid = ConsistencyCalendar.grid(
                days: max(1, Int(elapsed)), completed: snapshot.completedDays, partial: snapshot.partialDays,
                trainingWeekdays: snapshot.program?.trainingWeekdays, trackingStart: challenge.startDate,
                today: snapshot.now, calendar: snapshot.calendar
            )
            let missed = grid.filter { $0.status == .missed }.count
            let current = max(0, min(challenge.target, elapsed) - Double(missed))
            return ChallengeProgress(current: current, target: challenge.target,
                                     caption: "\(Int(current))/\(Int(challenge.target))")
        case .workoutCount:
            let current = Double(since.count)
            return ChallengeProgress(current: current, target: challenge.target,
                                     caption: "\(Int(current))/\(Int(challenge.target))")
        case .programWeeks:
            let days = snapshot.now.timeIntervalSince(challenge.startDate) / 86400
            let current = max(0, min(challenge.target, days / 7))
            return ChallengeProgress(current: current, target: challenge.target,
                                     caption: "\(Int(current))/\(Int(challenge.target))")
        case .exerciseStrength:
            var best = 0.0
            if let exerciseID = challenge.exerciseID {
                best = snapshot.history(for: exerciseID).map { OneRepMax.best(in: $0) }.max() ?? 0
            }
            return ChallengeProgress(
                current: best, target: challenge.target,
                caption: "\(OverloadFormat.weight(best, unit: unit)) / \(OverloadFormat.weight(challenge.target, unit: unit))"
            )
        case .totalVolume:
            let current = since.reduce(0.0) { $0 + snapshot.volume(of: $1) }
            return ChallengeProgress(
                current: current, target: challenge.target,
                caption: "\(OverloadFormat.volume(current, unit: unit)) / \(OverloadFormat.volume(challenge.target, unit: unit))"
            )
        }
    }
}
