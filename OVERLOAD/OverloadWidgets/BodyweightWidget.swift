import WidgetKit
import SwiftUI
import OverloadKit

struct BodyweightWidget: Widget {
    let kind: String = "OverloadBodyweightWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: OverloadTimelineProvider()) { entry in
            BodyweightWidgetView(entry: entry)
        }
        .configurationDisplayName("Peso corporal")
        .description("Tu último peso y el cambio respecto a la medición anterior.")
        .supportedFamilies([.systemSmall])
    }
}

struct BodyweightWidgetView: View {
    let entry: OverloadEntry

    var body: some View {
        content
            .overloadWidgetBackground()
    }

    @ViewBuilder
    private var content: some View {
        if let snapshot = entry.snapshot {
            BodyweightContent(snapshot: snapshot)
        } else {
            WidgetEmptyView()
        }
    }
}

struct BodyweightContent: View {
    let snapshot: WidgetSnapshot

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                WidgetLabel("Peso")
                Spacer(minLength: 0)
                Image(systemName: "scalemass.fill")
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
        if let kilograms = snapshot.bodyweightKg {
            let value: String = OverloadFormat.number(snapshot.unit.fromKilograms(kilograms), maxDecimals: 1)
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(value)
                    .font(WidgetTheme.numberFont(34))
                    .foregroundStyle(WidgetTheme.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Text(snapshot.unit.symbol)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(WidgetTheme.textSecondary)
            }
            deltaLine
        } else {
            Text("Sin mediciones")
                .font(WidgetTheme.displayFont(16))
                .foregroundStyle(WidgetTheme.textPrimary)
                .lineLimit(2)
                .minimumScaleFactor(0.7)
            Text("Registra tu peso en OVERLOAD")
                .font(WidgetTheme.captionFont)
                .foregroundStyle(WidgetTheme.textSecondary)
                .lineLimit(2)
        }
    }

    @ViewBuilder
    private var deltaLine: some View {
        if let delta = snapshot.bodyweightDeltaKg {
            Text(WidgetFormat.signedWeight(delta, unit: snapshot.unit))
                .font(WidgetTheme.captionFont.monospacedDigit())
                .foregroundStyle(snapshot.accentColor)
                .lineLimit(1)
        } else {
            Text("Primera medición")
                .font(WidgetTheme.captionFont)
                .foregroundStyle(WidgetTheme.textSecondary)
                .lineLimit(1)
        }
    }
}
