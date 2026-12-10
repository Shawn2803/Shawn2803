import WidgetKit
import SwiftUI
import OverloadKit

struct TodayWidget: Widget {
    let kind: String = "OverloadTodayWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: OverloadTimelineProvider()) { entry in
            TodayWidgetView(entry: entry)
        }
        .configurationDisplayName("Hoy")
        .description("Tu rutina de hoy y los músculos que toca entrenar.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryRectangular])
    }
}

struct TodayWidgetView: View {
    let entry: OverloadEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        content
            .overloadWidgetBackground()
    }

    @ViewBuilder
    private var content: some View {
        if let snapshot = entry.snapshot {
            switch family {
            case .accessoryRectangular:
                TodayAccessoryView(state: snapshot.todayState(at: entry.date))
            case .systemMedium:
                TodayMediumView(snapshot: snapshot, date: entry.date)
            default:
                TodaySummaryView(state: snapshot.todayState(at: entry.date), accent: snapshot.accentColor)
            }
        } else if family == .accessoryRectangular {
            Text("Abre OVERLOAD para empezar")
                .font(.caption)
        } else {
            WidgetEmptyView()
        }
    }
}

/// Textos que describen el estado de hoy.
struct TodayDescriptor {
    var title: String
    var detail: String
    var symbol: String
    var highlighted: Bool

    init(state: WidgetTodayState) {
        switch state {
        case .workout(let name, let muscles):
            title = name
            detail = muscles.isEmpty ? String(localized: "Toca entrenar") : muscles.joined(separator: " · ")
            symbol = "dumbbell.fill"
            highlighted = true
        case .completed(let name):
            title = name ?? String(localized: "Entrenamiento")
            detail = String(localized: "Completado")
            symbol = "checkmark.circle.fill"
            highlighted = true
        case .rest:
            title = String(localized: "Descanso")
            detail = String(localized: "Recupera. No rompe tu racha.")
            symbol = "moon.fill"
            highlighted = false
        case .noPlan:
            title = String(localized: "Sin rutina")
            detail = String(localized: "Activa un programa en OVERLOAD")
            symbol = "calendar.badge.plus"
            highlighted = false
        case .outdated:
            title = String(localized: "Abre OVERLOAD")
            detail = String(localized: "Para actualizar tu plan de hoy")
            symbol = "arrow.clockwise"
            highlighted = false
        }
    }
}

struct TodaySummaryView: View {
    let state: WidgetTodayState
    let accent: Color

    var body: some View {
        let descriptor = TodayDescriptor(state: state)
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                WidgetLabel("Hoy")
                Spacer(minLength: 0)
                Image(systemName: descriptor.symbol)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(descriptor.highlighted ? accent : WidgetTheme.textSecondary)
            }
            Spacer(minLength: 0)
            Text(descriptor.title)
                .font(WidgetTheme.displayFont(20))
                .foregroundStyle(WidgetTheme.textPrimary)
                .lineLimit(2)
                .minimumScaleFactor(0.6)
            Text(descriptor.detail)
                .font(WidgetTheme.captionFont)
                .foregroundStyle(descriptor.highlighted ? accent : WidgetTheme.textSecondary)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}

struct TodayMediumView: View {
    let snapshot: WidgetSnapshot
    let date: Date

    var body: some View {
        HStack(spacing: 16) {
            TodaySummaryView(state: snapshot.todayState(at: date), accent: snapshot.accentColor)
            TodayWeekColumn(snapshot: snapshot, date: date)
                .frame(width: 96)
        }
    }
}

struct TodayWeekColumn: View {
    let snapshot: WidgetSnapshot
    let date: Date

    var body: some View {
        let done: Int = snapshot.weekWorkouts(at: date)
        VStack(spacing: 6) {
            ZStack {
                WidgetRing(progress: snapshot.weekProgress(at: date), tint: snapshot.accentColor, lineWidth: 7)
                Text(weekText(done: done))
                    .font(WidgetTheme.numberFont(17))
                    .foregroundStyle(WidgetTheme.textPrimary)
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
                    .padding(12)
            }
            .frame(width: 74, height: 74)
            WidgetLabel("Semana")
            Text("Racha \(snapshot.streak)")
                .font(WidgetTheme.captionFont)
                .foregroundStyle(WidgetTheme.textSecondary)
                .lineLimit(1)
        }
    }

    private func weekText(done: Int) -> String {
        snapshot.weekTarget > 0 ? "\(done)/\(snapshot.weekTarget)" : "\(done)"
    }
}

struct TodayAccessoryView: View {
    let state: WidgetTodayState

    var body: some View {
        let descriptor = TodayDescriptor(state: state)
        VStack(alignment: .leading, spacing: 1) {
            Text(verbatim: "OVERLOAD")
                .font(.caption2.weight(.semibold))
                .widgetAccentable()
            Text(descriptor.title)
                .font(.headline)
                .lineLimit(1)
            Text(descriptor.detail)
                .font(.caption)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
