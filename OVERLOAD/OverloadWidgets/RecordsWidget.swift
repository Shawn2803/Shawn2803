import WidgetKit
import SwiftUI
import OverloadKit

struct RecordsWidget: Widget {
    let kind: String = "OverloadRecordsWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: OverloadTimelineProvider()) { entry in
            RecordsWidgetView(entry: entry)
        }
        .configurationDisplayName("Récords")
        .description("Tus últimos récords personales.")
        .supportedFamilies([.systemMedium])
    }
}

struct RecordsWidgetView: View {
    let entry: OverloadEntry

    var body: some View {
        content
            .overloadWidgetBackground()
    }

    @ViewBuilder
    private var content: some View {
        if let snapshot = entry.snapshot {
            RecordsContent(snapshot: snapshot)
        } else {
            WidgetEmptyView()
        }
    }
}

struct RecordsContent: View {
    let snapshot: WidgetSnapshot

    var body: some View {
        let items: [WidgetSnapshot.RecordItem] = Array(snapshot.recentRecords.prefix(3))
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                WidgetLabel("Récords")
                Spacer(minLength: 0)
                Image(systemName: "trophy.fill")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(snapshot.accentColor)
            }
            if items.isEmpty {
                Spacer(minLength: 0)
                Text("Aún no hay récords")
                    .font(WidgetTheme.displayFont(16))
                    .foregroundStyle(WidgetTheme.textPrimary)
                Text("Aparecerán aquí cuando superes una marca.")
                    .font(WidgetTheme.captionFont)
                    .foregroundStyle(WidgetTheme.textSecondary)
                    .lineLimit(2)
            } else {
                ForEach(0..<items.count, id: \.self) { index in
                    RecordsRow(item: items[index], accent: snapshot.accentColor)
                }
                Spacer(minLength: 0)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}

struct RecordsRow: View {
    let item: WidgetSnapshot.RecordItem
    let accent: Color

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            VStack(alignment: .leading, spacing: 1) {
                Text(item.exerciseName)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(WidgetTheme.textPrimary)
                    .lineLimit(1)
                Text(item.date, format: .dateTime.day().month(.abbreviated))
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(WidgetTheme.textTertiary)
                    .lineLimit(1)
            }
            Spacer(minLength: 4)
            Text(item.detail)
                .font(WidgetTheme.numberFont(15))
                .foregroundStyle(accent)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
    }
}
