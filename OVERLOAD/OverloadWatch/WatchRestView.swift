import SwiftUI

/// Pantalla de descanso: cuenta atrás, "Saltar" y acceso a las series.
struct WatchRestView: View {
    let endsAt: Date
    let onHide: () -> Void
    @EnvironmentObject private var model: WatchSessionModel

    var body: some View {
        VStack(spacing: 6) {
            Text("Descanso")
                .font(WatchTheme.labelFont)
                .textCase(.uppercase)
                .tracking(1.2)
                .foregroundStyle(WatchTheme.textSecondary)
            countdown
            Button {
                model.skipRest()
            } label: {
                Text("Saltar")
                    .font(.system(size: 16, weight: .bold))
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(WatchTheme.accent)
            .foregroundStyle(WatchTheme.onAccent)
            Button("Ver series") {
                onHide()
            }
            .buttonStyle(.plain)
            .font(.footnote)
            .foregroundStyle(WatchTheme.textSecondary)
        }
        .padding(.horizontal, 6)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black.ignoresSafeArea())
    }

    @ViewBuilder
    private var countdown: some View {
        let now = Date()
        if endsAt > now {
            Text(timerInterval: now...endsAt, countsDown: true)
                .font(WatchTheme.numberFont(44))
                .foregroundStyle(WatchTheme.accent)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
        } else {
            Text(verbatim: "0:00")
                .font(WatchTheme.numberFont(44))
                .foregroundStyle(WatchTheme.accent)
        }
    }
}
