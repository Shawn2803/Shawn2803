import WidgetKit
import SwiftUI
import OverloadKit

struct NextWorkoutWidget: Widget {
    let kind: String = "OverloadNextWorkoutWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: OverloadTimelineProvider()) { entry in
            NextWorkoutWidgetView(entry: entry)
        }
        .configurationDisplayName("Próximo entrenamiento")
        .description("El siguiente entrenamiento de tu programa.")
        .supportedFamilies([.systemSmall])
    }
}

struct NextWorkoutWidgetView: View {
    let entry: OverloadEntry

    var body: some View {
        content
            .overloadWidgetBackground()
    }

    @ViewBuilder
    private var content: some View {
        if let snapshot = entry.snapshot {
            NextWorkoutContent(snapshot: snapshot, date: entry.date)
        } else {
            WidgetEmptyView()
        }
    }
}

struct NextWorkoutContent: View {
    let snapshot: WidgetSnapshot
    let date: Date

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                WidgetLabel("Próximo")
                Spacer(minLength: 0)
                Image(systemName: "calendar")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(WidgetTheme.textSecondary)
            }
            Spacer(minLength: 0)
            detail
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    @ViewBuilder
    private var detail: some View {
        if let upcoming = snapshot.upcomingWorkout(at: date) {
            Text(upcoming.name)
                .font(WidgetTheme.displayFont(20))
                .foregroundStyle(WidgetTheme.textPrimary)
                .lineLimit(2)
                .minimumScaleFactor(0.6)
            Text(WidgetFormat.dayLabel(for: upcoming.date, relativeTo: date))
                .font(WidgetTheme.captionFont)
                .foregroundStyle(snapshot.accentColor)
                .lineLimit(1)
        } else if snapshot.weekTarget == 0 {
            Text("Sin programa activo")
                .font(WidgetTheme.displayFont(16))
                .foregroundStyle(WidgetTheme.textPrimary)
                .lineLimit(2)
                .minimumScaleFactor(0.7)
            Text("Activa uno en OVERLOAD")
                .font(WidgetTheme.captionFont)
                .foregroundStyle(WidgetTheme.textSecondary)
                .lineLimit(2)
        } else {
            Text("Abre OVERLOAD")
                .font(WidgetTheme.displayFont(16))
                .foregroundStyle(WidgetTheme.textPrimary)
                .lineLimit(2)
                .minimumScaleFactor(0.7)
            Text("Para actualizar tu plan")
                .font(WidgetTheme.captionFont)
                .foregroundStyle(WidgetTheme.textSecondary)
                .lineLimit(2)
        }
    }
}
