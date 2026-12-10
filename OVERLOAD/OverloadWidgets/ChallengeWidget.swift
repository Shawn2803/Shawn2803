import WidgetKit
import SwiftUI
import OverloadKit

struct ChallengeWidget: Widget {
    let kind: String = "OverloadChallengeWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: OverloadTimelineProvider()) { entry in
            ChallengeWidgetView(entry: entry)
        }
        .configurationDisplayName("Desafío")
        .description("El progreso de tu desafío activo.")
        .supportedFamilies([.systemSmall])
    }
}

struct ChallengeWidgetView: View {
    let entry: OverloadEntry

    var body: some View {
        content
            .overloadWidgetBackground()
    }

    @ViewBuilder
    private var content: some View {
        if let snapshot = entry.snapshot {
            if let challenge = snapshot.challenge {
                ChallengeContent(challenge: challenge, accent: snapshot.accentColor)
            } else {
                ChallengeEmptyContent()
            }
        } else {
            WidgetEmptyView()
        }
    }
}

struct ChallengeContent: View {
    let challenge: WidgetSnapshot.ChallengeItem
    let accent: Color

    var body: some View {
        let percent: Int = Int((min(1, max(0, challenge.progress)) * 100).rounded())
        VStack(alignment: .leading, spacing: 6) {
            WidgetLabel("Desafío")
            ZStack {
                WidgetRing(progress: challenge.progress, tint: accent, lineWidth: 8)
                Text("\(percent) %")
                    .font(WidgetTheme.numberFont(18))
                    .foregroundStyle(WidgetTheme.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .padding(16)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            Text(challenge.title)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(WidgetTheme.textPrimary)
                .lineLimit(1)
            Text(challenge.caption)
                .font(.system(size: 11, weight: .medium).monospacedDigit())
                .foregroundStyle(WidgetTheme.textSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
    }
}

struct ChallengeEmptyContent: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                WidgetLabel("Desafío")
                Spacer(minLength: 0)
                Image(systemName: "flag.checkered")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(WidgetTheme.textSecondary)
            }
            Spacer(minLength: 0)
            Text("Sin desafío activo")
                .font(WidgetTheme.displayFont(16))
                .foregroundStyle(WidgetTheme.textPrimary)
                .lineLimit(2)
                .minimumScaleFactor(0.7)
            Text("Crea uno en OVERLOAD")
                .font(WidgetTheme.captionFont)
                .foregroundStyle(WidgetTheme.textSecondary)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}
