import Foundation

public enum DayStatus: String, Codable, Sendable {
    case completed
    case partial
    /// Descanso programado: nunca penaliza.
    case rest
    case missed
    case future
    /// Día anterior al inicio del seguimiento o sin plan asignado.
    case untracked
}

public struct CalendarDay: Hashable, Sendable, Identifiable {
    public let date: Date
    public let status: DayStatus
    public var id: Date { date }

    public init(date: Date, status: DayStatus) {
        self.date = date
        self.status = status
    }
}

public enum ConsistencyCalendar {
    /// - Parameters:
    ///   - completed: días (cualquier hora) con entrenamiento completado.
    ///   - partial: días con entrenamiento parcial.
    ///   - trainingWeekdays: días de la semana planificados (1 = domingo … 7 = sábado). `nil` = sin plan: los días sin entrenar cuentan como descanso.
    ///   - trackingStart: primer día de seguimiento; antes de él todo es `untracked`.
    public static func status(
        for date: Date,
        completed: Set<Date>,
        partial: Set<Date>,
        trainingWeekdays: Set<Int>?,
        trackingStart: Date?,
        today: Date,
        calendar: Calendar
    ) -> DayStatus {
        let day = calendar.startOfDay(for: date)
        let todayStart = calendar.startOfDay(for: today)
        if completed.contains(day) { return .completed }
        if partial.contains(day) { return .partial }
        if day > todayStart { return .future }
        if let trackingStart, day < calendar.startOfDay(for: trackingStart) { return .untracked }
        guard let trainingWeekdays else { return .rest }
        let weekday = calendar.component(.weekday, from: day)
        if trainingWeekdays.contains(weekday) {
            // El día de hoy aún puede completarse: no se marca como omitido.
            return day == todayStart ? .future : .missed
        }
        return .rest
    }

    /// Normaliza fechas a inicio de día.
    public static func days(from dates: [Date], calendar: Calendar) -> Set<Date> {
        Set(dates.map { calendar.startOfDay(for: $0) })
    }

    /// Cuadrícula de los últimos `count` días terminando en `today` (orden cronológico).
    public static func grid(
        days count: Int,
        completed: Set<Date>,
        partial: Set<Date>,
        trainingWeekdays: Set<Int>?,
        trackingStart: Date?,
        today: Date,
        calendar: Calendar
    ) -> [CalendarDay] {
        let todayStart = calendar.startOfDay(for: today)
        var result: [CalendarDay] = []
        result.reserveCapacity(max(0, count))
        var offset = count - 1
        while offset >= 0 {
            if let date = calendar.date(byAdding: .day, value: -offset, to: todayStart) {
                let s = status(for: date, completed: completed, partial: partial,
                               trainingWeekdays: trainingWeekdays, trackingStart: trackingStart,
                               today: today, calendar: calendar)
                result.append(CalendarDay(date: date, status: s))
            }
            offset -= 1
        }
        return result
    }

    /// Racha actual: entrenamientos consecutivos sin ningún día omitido entre medias.
    /// Los descansos programados no rompen ni suman a la racha.
    public static func currentStreak(
        completed: Set<Date>,
        partial: Set<Date>,
        trainingWeekdays: Set<Int>?,
        trackingStart: Date?,
        today: Date,
        calendar: Calendar,
        maxDays: Int = 730
    ) -> Int {
        let todayStart = calendar.startOfDay(for: today)
        var streak = 0
        var restRun = 0
        for offset in 0..<maxDays {
            guard let date = calendar.date(byAdding: .day, value: -offset, to: todayStart) else { break }
            let s = status(for: date, completed: completed, partial: partial,
                           trainingWeekdays: trainingWeekdays, trackingStart: trackingStart,
                           today: today, calendar: calendar)
            switch s {
            case .completed, .partial:
                streak += 1
                restRun = 0
            case .rest:
                restRun += 1
                // Sin plan, más de 4 días seguidos sin entrenar rompe la racha.
                if trainingWeekdays == nil && restRun > 4 { return streak }
            case .future:
                continue
            case .missed, .untracked:
                return streak
            }
        }
        return streak
    }

    /// Porcentaje de adherencia: completados / (completados + parciales + omitidos).
    public static func adherence(_ days: [CalendarDay]) -> Double {
        let done = days.filter { $0.status == .completed }.count
        let partial = days.filter { $0.status == .partial }.count
        let missed = days.filter { $0.status == .missed }.count
        let total = done + partial + missed
        guard total > 0 else { return 0 }
        return (Double(done) + Double(partial) * 0.5) / Double(total)
    }
}
