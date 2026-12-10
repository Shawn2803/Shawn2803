import WidgetKit
import SwiftUI
import OverloadKit

struct ConsistencyWidget: Widget {
    let kind: String = "OverloadConsistencyWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: OverloadTimelineProvider()) { entry in
            ConsistencyWidgetView(entry: entry)
        }
        .configurationDisplayName("Constancia")
        .description("Tu calendario de entrenamientos y tu racha.")
        .supportedFamilies([.systemMedium, .systemLarge])
    }
}

struct ConsistencyWidgetView: View {
    let entry: OverloadEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        content
            .overloadWidgetBackground()
    }

    @ViewBuilder
    private var content: some View {
        if let snapshot = entry.snapshot {
            if family == .systemLarge {
                ConsistencyLargeView(snapshot: snapshot, date: entry.date)
            } else {
                ConsistencyMediumView(snapshot: snapshot)
            }
        } else {
            WidgetEmptyView()
        }
    }
}

struct ConsistencyMediumView: View {
    let snapshot: WidgetSnapshot

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                WidgetLabel("Constancia")
                Spacer(minLength: 0)
                Text("Racha \(snapshot.streak)")
                    .font(WidgetTheme.captionFont.monospacedDigit())
                    .foregroundStyle(snapshot.accentColor)
                    .lineLimit(1)
            }
            WidgetConsistencyGrid(statuses: snapshot.gridStatuses, accent: snapshot.accentColor)
        }
    }
}

struct ConsistencyLargeView: View {
    let snapshot: WidgetSnapshot
    let date: Date

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            header
            WidgetConsistencyGrid(statuses: snapshot.gridStatuses, accent: snapshot.accentColor, spacing: 4)
            ConsistencyLegendRow(accent: snapshot.accentColor)
            footer
        }
    }

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 2) {
                WidgetLabel("Constancia")
                Text("\(snapshot.streak)")
                    .font(WidgetTheme.numberFont(40))
                    .foregroundStyle(WidgetTheme.textPrimary)
                    .lineLimit(1)
                Text("entrenamientos seguidos")
                    .font(WidgetTheme.captionFont)
                    .foregroundStyle(WidgetTheme.textSecondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
            Text(verbatim: "OVERLOAD")
                .font(WidgetTheme.displayFont(11))
                .foregroundStyle(WidgetTheme.textTertiary)
        }
    }

    private var footer: some View {
        let done: Int = snapshot.weekWorkouts(at: date)
        let workouts: String = snapshot.weekTarget > 0 ? "\(done) / \(snapshot.weekTarget)" : "\(done)"
        let volume: String = OverloadFormat.volume(snapshot.weekVolume(at: date), unit: snapshot.unit)
        return HStack(spacing: 24) {
            WeekStatRow(title: "Esta semana", value: workouts)
            WeekStatRow(title: "Volumen", value: volume)
            Spacer(minLength: 0)
        }
    }
}

struct ConsistencyLegendRow: View {
    let accent: Color

    var body: some View {
        HStack(spacing: 12) {
            ConsistencyLegendItem(title: "Hecho", color: WidgetConsistencyGrid.fill(for: .completed, accent: accent))
            ConsistencyLegendItem(title: "Parcial", color: WidgetConsistencyGrid.fill(for: .partial, accent: accent))
            ConsistencyLegendItem(title: "Descanso", color: WidgetConsistencyGrid.fill(for: .rest, accent: accent))
            ConsistencyLegendItem(title: "Omitido", color: WidgetConsistencyGrid.fill(for: .missed, accent: accent))
            Spacer(minLength: 0)
        }
    }
}

struct ConsistencyLegendItem: View {
    let title: LocalizedStringKey
    let color: Color

    var body: some View {
        HStack(spacing: 4) {
            RoundedRectangle(cornerRadius: 2, style: .continuous)
                .fill(color)
                .frame(width: 9, height: 9)
            Text(title)
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(WidgetTheme.textSecondary)
                .lineLimit(1)
        }
    }
}

/// Cuadrícula de constancia: una columna por cada 7 días, en orden cronológico (el último cuadro es hoy).
struct WidgetConsistencyGrid: View {
    let statuses: [String]
    let accent: Color
    var spacing: CGFloat = 3

    private static let rows: Int = 7

    var body: some View {
        GeometryReader { proxy in
            let columns: Int = columnCount
            let side: CGFloat = cellSide(size: proxy.size, columns: columns)
            HStack(alignment: .top, spacing: spacing) {
                ForEach(0..<columns, id: \.self) { column in
                    VStack(spacing: spacing) {
                        ForEach(0..<WidgetConsistencyGrid.rows, id: \.self) { row in
                            cell(index: column * WidgetConsistencyGrid.rows + row, side: side)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        }
    }

    private var columnCount: Int {
        let count: Int = statuses.count
        return max(1, (count + WidgetConsistencyGrid.rows - 1) / WidgetConsistencyGrid.rows)
    }

    private func cellSide(size: CGSize, columns: Int) -> CGFloat {
        let rows: Int = WidgetConsistencyGrid.rows
        let byWidth: CGFloat = (size.width - spacing * CGFloat(columns - 1)) / CGFloat(columns)
        let byHeight: CGFloat = (size.height - spacing * CGFloat(rows - 1)) / CGFloat(rows)
        return max(1, min(byWidth, byHeight))
    }

    @ViewBuilder
    private func cell(index: Int, side: CGFloat) -> some View {
        if index < statuses.count {
            let status: DayStatus = DayStatus(rawValue: statuses[index]) ?? .untracked
            RoundedRectangle(cornerRadius: side * 0.28, style: .continuous)
                .fill(WidgetConsistencyGrid.fill(for: status, accent: accent))
                .frame(width: side, height: side)
        } else {
            Color.clear
                .frame(width: side, height: side)
        }
    }

    static func fill(for status: DayStatus, accent: Color) -> Color {
        switch status {
        case .completed: return accent
        case .partial: return accent.opacity(0.45)
        case .rest: return Color.white.opacity(0.16)
        case .missed: return WidgetTheme.negative.opacity(0.75)
        case .future: return Color.white.opacity(0.05)
        case .untracked: return Color.white.opacity(0.05)
        }
    }
}
