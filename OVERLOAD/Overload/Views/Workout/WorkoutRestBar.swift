import SwiftUI
import OverloadKit

/// Barra de descanso fijada abajo mientras el temporizador está en marcha.
@MainActor
struct WorkoutRestBar: View {
    @Environment(WorkoutManager.self) private var workout

    var body: some View {
        TimelineView(.periodic(from: .now, by: 0.25)) { timeline in
            let remaining: Double = workout.rest.remaining(now: timeline.date)
            let progress: Double = workout.rest.progress(now: timeline.date)
            WorkoutRestBarContent(
                remaining: remaining,
                progress: progress,
                onMinus: { workout.adjustRest(by: -15) },
                onPlus: { workout.adjustRest(by: 15) },
                onSkip: { workout.skipRest() }
            )
        }
        .padding(.horizontal, OL.Space.m)
        .padding(.bottom, OL.Space.s)
    }
}

struct WorkoutRestBarContent: View {
    let remaining: Double
    let progress: Double
    let onMinus: () -> Void
    let onPlus: () -> Void
    let onSkip: () -> Void

    @Environment(\.accent) private var accent

    var body: some View {
        VStack(spacing: OL.Space.s) {
            HStack(spacing: OL.Space.s) {
                countdown
                Spacer(minLength: 0)
                adjustButton(title: "−15", action: onMinus)
                adjustButton(title: "+15", action: onPlus)
                skipButton
            }
            ProgressBar(progress: 1 - progress, height: 4)
        }
        .padding(OL.Space.m)
        .background(OL.Palette.surfaceRaised, in: RoundedRectangle(cornerRadius: OL.Radius.card, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: OL.Radius.card, style: .continuous)
                .strokeBorder(accent.opacity(0.4), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.35), radius: 16, x: 0, y: 6)
    }

    private var countdown: some View {
        VStack(alignment: .leading, spacing: 0) {
            OLLabel(String(localized: "Descanso"))
            Text(OverloadFormat.timer(remaining))
                .font(.olNumber(40))
                .foregroundStyle(accent)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
    }

    private func adjustButton(title: String, action: @escaping () -> Void) -> some View {
        Button {
            Haptics.tap()
            action()
        } label: {
            Text(title)
                .font(.olNumber(15))
                .foregroundStyle(OL.Palette.textPrimary)
                .frame(width: 52, height: 46)
                .background(OL.Palette.surface, in: RoundedRectangle(cornerRadius: OL.Radius.tile, style: .continuous))
        }
        .buttonStyle(PressScaleStyle())
    }

    private var skipButton: some View {
        Button {
            Haptics.tap()
            onSkip()
        } label: {
            Text("Saltar")
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(OL.Palette.onAccent)
                .padding(.horizontal, OL.Space.l)
                .frame(height: 46)
                .background(accent, in: RoundedRectangle(cornerRadius: OL.Radius.tile, style: .continuous))
        }
        .buttonStyle(PressScaleStyle())
    }
}
