import SwiftUI
import OverloadKit

struct WatchRootView: View {
    @EnvironmentObject private var model: WatchSessionModel
    @EnvironmentObject private var heart: WatchHeartRateMonitor
    @Environment(\.scenePhase) private var scenePhase
    /// Fin del descanso cuya pantalla ha ocultado el usuario para seguir viendo las series.
    @State private var hiddenRestEnd: Date?

    var body: some View {
        ZStack {
            NavigationStack {
                rootContent
                    .navigationDestination(for: UUID.self) { exerciseID in
                        WatchExerciseView(exerciseID: exerciseID)
                    }
            }
            if showsRest, let endsAt = model.state.restEndsAt {
                WatchRestView(endsAt: endsAt) {
                    hiddenRestEnd = endsAt
                }
            }
        }
        .onAppear {
            model.activate()
            syncHeartRate(active: model.state.isActive)
        }
        .onChange(of: model.state.isActive) { _, active in
            syncHeartRate(active: active)
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                model.activate()
            }
        }
    }

    @ViewBuilder
    private var rootContent: some View {
        if model.state.isActive {
            WatchWorkoutView()
        } else {
            WatchIdleView()
        }
    }

    private var showsRest: Bool {
        guard model.state.isActive, model.isResting, let endsAt = model.state.restEndsAt else { return false }
        if let hiddenRestEnd, hiddenRestEnd == endsAt { return false }
        return true
    }

    private func syncHeartRate(active: Bool) {
        if active {
            heart.start()
        } else {
            heart.stop()
        }
    }
}

struct WatchIdleView: View {
    @EnvironmentObject private var model: WatchSessionModel

    var body: some View {
        ScrollView {
            VStack(spacing: 8) {
                Image(systemName: "dumbbell.fill")
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundStyle(WatchTheme.accent)
                Text(verbatim: "OVERLOAD")
                    .font(.system(size: 15, weight: .heavy))
                Text("Empieza un entrenamiento en el iPhone")
                    .font(.footnote)
                    .foregroundStyle(WatchTheme.textSecondary)
                    .multilineTextAlignment(.center)
                Button("Actualizar") {
                    model.activate()
                }
                .font(.footnote)
                .padding(.top, 4)
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 4)
        }
    }
}
