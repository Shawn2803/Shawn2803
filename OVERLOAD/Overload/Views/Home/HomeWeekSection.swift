import SwiftUI
import SwiftData
import OverloadKit

/// Un día de la tira semanal.
struct HomeWeekDay: Identifiable {
    let date: Date
    let status: DayStatus
    let isPlanned: Bool
    let isToday: Bool
    let letter: String

    var id: Date { date }
}

enum HomeWeekBuilder {
    /// Lunes a domingo de la semana actual con su estado.
    static func days(snapshot: TrainingSnapshot) -> [HomeWeekDay] {
        let calendar: Calendar = snapshot.calendar
        let today: Date = calendar.startOfDay(for: snapshot.now)
        let weekday: Int = calendar.component(.weekday, from: today)
        let mondayOffset: Int = (weekday + 5) % 7
        let completed: Set<Date> = snapshot.completedDays
        let partial: Set<Date> = snapshot.partialDays
        let planned: Set<Int>? = snapshot.program?.trainingWeekdays
        var result: [HomeWeekDay] = []
        for index in 0..<7 {
            guard let date = calendar.date(byAdding: .day, value: index - mondayOffset, to: today) else { continue }
            let status: DayStatus = ConsistencyCalendar.status(
                for: date, completed: completed, partial: partial,
                trainingWeekdays: planned, trackingStart: snapshot.trackingStart,
                today: snapshot.now, calendar: calendar
            )
            let dayWeekday: Int = calendar.component(.weekday, from: date)
            let isPlanned: Bool = planned?.contains(dayWeekday) ?? false
            let letter: String = date.formatted(.dateTime.weekday(.narrow)).uppercased()
            result.append(HomeWeekDay(date: date, status: status, isPlanned: isPlanned,
                                      isToday: date == today, letter: letter))
        }
        return result
    }
}

/// Tira semanal de lunes a domingo.
struct HomeWeekStrip: View {
    let snapshot: TrainingSnapshot

    var body: some View {
        let days: [HomeWeekDay] = HomeWeekBuilder.days(snapshot: snapshot)
        let done: Int = days.filter { $0.status == .completed || $0.status == .partial }.count
        OLCard {
            VStack(alignment: .leading, spacing: OL.Space.m) {
                HStack(alignment: .firstTextBaseline) {
                    OLLabel(String(localized: "Esta semana"))
                    Spacer()
                    Text(countText(done: done))
                        .font(.olBodyStrong)
                        .foregroundStyle(OL.Palette.textPrimary)
                }
                HStack(spacing: 0) {
                    ForEach(days) { day in
                        HomeWeekDot(day: day)
                            .frame(maxWidth: .infinity)
                    }
                }
            }
        }
    }

    private func countText(done: Int) -> String {
        let target: Int = snapshot.weeklyTarget
        if target > 0 {
            return String(localized: "\(done)/\(target) entrenamientos")
        }
        return String(localized: "\(done) entrenamientos")
    }
}

/// Punto de un día con su estado.
struct HomeWeekDot: View {
    let day: HomeWeekDay

    @Environment(\.accent) private var accent

    var body: some View {
        VStack(spacing: 6) {
            Text(day.letter)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(day.isToday ? OL.Palette.textPrimary : OL.Palette.textTertiary)
            ZStack {
                Circle().fill(fill)
                Circle().strokeBorder(stroke, lineWidth: 1.5)
                symbol
            }
            .frame(width: 32, height: 32)
            Circle()
                .fill(day.isToday ? accent : Color.clear)
                .frame(width: 4, height: 4)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(DayStatusStyle.name(for: day.status)))
    }

    private var fill: Color {
        switch day.status {
        case .completed: return accent
        case .partial: return accent.opacity(0.45)
        case .missed: return OL.Palette.negative.opacity(0.14)
        case .rest, .future, .untracked: return OL.Palette.surfaceRaised
        }
    }

    private var stroke: Color {
        switch day.status {
        case .missed: return OL.Palette.negative.opacity(0.55)
        case .future: return day.isPlanned ? accent.opacity(0.6) : Color.clear
        case .completed, .partial, .rest, .untracked: return Color.clear
        }
    }

    @ViewBuilder
    private var symbol: some View {
        switch day.status {
        case .completed, .partial:
            Image(systemName: "checkmark")
                .font(.system(size: 12, weight: .heavy))
                .foregroundStyle(OL.Palette.onAccent)
        case .missed:
            Image(systemName: "xmark")
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(OL.Palette.negative)
        case .rest, .future, .untracked:
            EmptyView()
        }
    }
}

/// Métricas de la semana en dos columnas.
struct HomeStatsGrid: View {
    let snapshot: TrainingSnapshot

    @Environment(AppSettings.self) private var settings

    private let columns: [GridItem] = [
        GridItem(.flexible(), spacing: OL.Space.m),
        GridItem(.flexible(), spacing: OL.Space.m)
    ]

    var body: some View {
        LazyVGrid(columns: columns, spacing: OL.Space.m) {
            volumeTile
            durationTile
            setsTile
            streakTile
        }
    }

    private var volumeTile: some View {
        let displayed: Double = settings.unit.fromKilograms(snapshot.thisWeek.volume).rounded()
        let value: String = OverloadFormat.number(displayed, maxDecimals: 0)
        let change: Double? = PeriodStats.change(current: snapshot.thisWeek.volume, previous: snapshot.lastWeek.volume)
        return OLCard(padding: OL.Space.l) {
            StatTile(title: String(localized: "Volumen semanal"), value: value,
                     unit: settings.unit.symbol, change: change)
        }
    }

    private var durationTile: some View {
        let value: String = OverloadFormat.duration(snapshot.thisWeek.durationSeconds)
        let change: Double? = PeriodStats.change(current: snapshot.thisWeek.durationSeconds,
                                                 previous: snapshot.lastWeek.durationSeconds)
        return OLCard(padding: OL.Space.l) {
            StatTile(title: String(localized: "Tiempo entrenado"), value: value, change: change)
        }
    }

    private var setsTile: some View {
        let change: Double? = PeriodStats.change(current: Double(snapshot.thisWeek.effectiveSets),
                                                 previous: Double(snapshot.lastWeek.effectiveSets))
        return OLCard(padding: OL.Space.l) {
            StatTile(title: String(localized: "Series efectivas"), value: "\(snapshot.thisWeek.effectiveSets)",
                     change: change)
        }
    }

    private var streakTile: some View {
        OLCard(padding: OL.Space.l) {
            StatTile(title: String(localized: "Racha"), value: "\(snapshot.streak)",
                     unit: String(localized: "entrenos"))
        }
    }
}
