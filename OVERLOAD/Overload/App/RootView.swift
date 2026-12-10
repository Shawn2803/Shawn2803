import SwiftUI
import SwiftData
import OverloadKit

enum AppTab: Hashable {
    case home, train, progress, community, profile
}

/// Navegación principal: cinco secciones y el registro de entrenamiento a pantalla completa.
struct RootView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @Environment(AppSettings.self) private var settings
    @Environment(WorkoutManager.self) private var workout
    @State private var tab: AppTab = .home
    @State private var didConfigure = false

    var body: some View {
        @Bindable var workout = workout
        TabView(selection: $tab) {
            HomeView(selectedTab: $tab)
                .tabItem { Label("Inicio", systemImage: "house.fill") }
                .tag(AppTab.home)
            TrainView()
                .tabItem { Label("Entrenar", systemImage: "dumbbell.fill") }
                .tag(AppTab.train)
            ProgressTabView()
                .tabItem { Label("Progreso", systemImage: "chart.line.uptrend.xyaxis") }
                .tag(AppTab.progress)
            CommunityView()
                .tabItem { Label("Comunidad", systemImage: "person.2.fill") }
                .tag(AppTab.community)
            ProfileView()
                .tabItem { Label("Perfil", systemImage: "person.crop.circle.fill") }
                .tag(AppTab.profile)
        }
        .safeAreaInset(edge: .bottom) {
            if workout.isActive && !workout.isPresentingWorkout {
                ActiveWorkoutBanner()
                    .padding(.horizontal, OL.Space.l)
                    .padding(.bottom, 54)
            }
        }
        .fullScreenCover(isPresented: $workout.isPresentingWorkout) {
            ActiveWorkoutView()
                .environment(settings)
                .environment(workout)
                .environment(\.accent, settings.accent.adaptiveColor)
                .tint(settings.accent.adaptiveColor)
        }
        .sheet(item: $workout.lastSummary) { summary in
            WorkoutSummaryView(summary: summary)
                .environment(settings)
                .environment(\.accent, settings.accent.adaptiveColor)
                .tint(settings.accent.adaptiveColor)
        }
        .fullScreenCover(isPresented: onboardingBinding) {
            OnboardingView()
                .environment(settings)
                .environment(\.accent, settings.accent.adaptiveColor)
                .tint(settings.accent.adaptiveColor)
        }
        .onAppear(perform: configureIfNeeded)
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                ServiceHub.shared.appDidBecomeActive(context: context)
            }
        }
    }

    private var onboardingBinding: Binding<Bool> {
        Binding(
            get: { !settings.hasCompletedOnboarding },
            set: { newValue in settings.hasCompletedOnboarding = !newValue }
        )
    }

    private func configureIfNeeded() {
        guard !didConfigure else { return }
        didConfigure = true
        workout.configure(context: context)
        ServiceHub.shared.start(context: context, workout: workout)
    }
}

/// Barra flotante que permite volver al entrenamiento en curso desde cualquier pestaña.
struct ActiveWorkoutBanner: View {
    @Environment(WorkoutManager.self) private var workout
    @Environment(\.accent) private var accent

    var body: some View {
        Button {
            workout.isPresentingWorkout = true
        } label: {
            HStack(spacing: OL.Space.m) {
                Circle()
                    .fill(accent)
                    .frame(width: 8, height: 8)
                VStack(alignment: .leading, spacing: 2) {
                    Text(workout.session?.name ?? "")
                        .font(.olBodyStrong)
                        .foregroundStyle(OL.Palette.textPrimary)
                        .lineLimit(1)
                    if let start = workout.session?.startedAt {
                        Text(start, style: .timer)
                            .font(.olCaption.monospacedDigit())
                            .foregroundStyle(OL.Palette.textSecondary)
                    }
                }
                Spacer()
                Text("Continuar")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(OL.Palette.onAccent)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(accent, in: Capsule())
            }
            .padding(OL.Space.m)
            .background(OL.Palette.surfaceRaised, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(OL.Palette.stroke, lineWidth: 1)
            )
        }
        .buttonStyle(PressScaleStyle())
    }
}
