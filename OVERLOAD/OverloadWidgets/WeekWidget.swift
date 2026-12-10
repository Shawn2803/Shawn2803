import WidgetKit
import SwiftUI
import OverloadKit

struct WeekWidget: Widget {
    let kind: String = "OverloadWeekWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: OverloadTimelineProvider()) { entry in
            WeekWidgetView(entry: entry)
        }
        .configurationDisplayName("Semana")
        .description("Entrenamientos y volumen de esta semana.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryCircular])
    }
}

struct WeekWidgetView: View {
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
            case .accessoryCircular:
                WeekAccessoryView(snapshot: snapshot, date: entry.date)
            case .systemMedium:
                WeekMediumView(snapshot: snapshot, date: entry.date)
            default:
                WeekSmallView(snapshot: snapshot, date: entry.date)
            }
        } else if family == .accessoryCircular {
            Image(systemName: "dumbbell.fill")
        } else {
            WidgetEmptyView()
        }
    }
}

struct WeekRingView: View {
    let snapshot: WidgetSnapshot
    let date: Date
    var lineWidth: CGFloat = 8
    var fontSize: CGFloat = 22

    var body: some View {
        ZStack {
            WidgetRing(progress: snapshot.weekProgress(at: date), tint: snapshot.accentColor, lineWidth: lineWidth)
            Text(countText)
                .font(WidgetTheme.numberFont(fontSize))
                .foregroundStyle(WidgetTheme.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .padding(lineWidth * 2)
        }
    }

    private var countText: String {
        let done: Int = snapshot.weekWorkouts(at: date)
        return snapshot.weekTarget > 0 ? "\(done)/\(snapshot.weekTarget)" : "\(done)"
    }
}

struct WeekSmallView: View {
    let snapshot: WidgetSnapshot
    let date: Date

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            WidgetLabel("Semana")
            WeekRingView(snapshot: snapshot, date: date)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            Text(OverloadFormat.volume(snapshot.weekVolume(at: date), unit: snapshot.unit))
                .font(WidgetTheme.captionFont.monospacedDigit())
                .foregroundStyle(WidgetTheme.textSecondary)
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .center)
        }
    }
}

struct WeekMediumView: View {
    let snapshot: WidgetSnapshot
    let date: Date

    var body: some View {
        HStack(spacing: 18) {
            WeekRingView(snapshot: snapshot, date: date, lineWidth: 10, fontSize: 26)
                .frame(width: 104, height: 104)
            VStack(alignment: .leading, spacing: 10) {
                WeekStatRow(title: "Entrenamientos", value: workoutsText)
                WeekStatRow(title: "Volumen", value: OverloadFormat.volume(snapshot.weekVolume(at: date), unit: snapshot.unit))
                WeekStatRow(title: "Racha", value: "\(snapshot.streak)")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var workoutsText: String {
        let done: Int = snapshot.weekWorkouts(at: date)
        return snapshot.weekTarget > 0 ? "\(done) / \(snapshot.weekTarget)" : "\(done)"
    }
}

struct WeekStatRow: View {
    let title: LocalizedStringKey
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 1) {
            WidgetLabel(title)
            Text(value)
                .font(WidgetTheme.numberFont(17))
                .foregroundStyle(WidgetTheme.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
    }
}

struct WeekAccessoryView: View {
    let snapshot: WidgetSnapshot
    let date: Date

    var body: some View {
        let done: Int = snapshot.weekWorkouts(at: date)
        let label: String = snapshot.weekTarget > 0 ? "\(done)/\(snapshot.weekTarget)" : "\(done)"
        Gauge(value: snapshot.weekProgress(at: date)) {
            Image(systemName: "dumbbell.fill")
        } currentValueLabel: {
            Text(label)
        }
        .gaugeStyle(.accessoryCircularCapacity)
    }
}
