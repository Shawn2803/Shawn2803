import SwiftUI
import SwiftData
import OverloadKit

/// Destinos de navegación desde el dashboard.
enum HomeRoute: Hashable {
    case records
    case muscleMap
    case consistency
}

/// Dashboard: estado y progreso de un vistazo.
@MainActor
struct HomeView: View {
    @Binding var selectedTab: AppTab

    @Environment(\.modelContext) private var context
    @Environment(AppSettings.self) private var settings
    @Environment(WorkoutManager.self) private var workout

    @State private var snapshot: TrainingSnapshot?
    @State private var hasPrograms: Bool = false
    @State private var path: [HomeRoute] = []

    init(selectedTab: Binding<AppTab>) {
        self._selectedTab = selectedTab
    }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(spacing: OL.Space.l) {
                    HomeHeader(streak: snapshot?.streak ?? 0, name: settings.displayName)
                    content
                }
                .padding(OL.Space.l)
            }
            .olScreenBackground()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: HomeRoute.self) { route in
                destination(for: route)
            }
        }
        .onAppear(perform: refresh)
        .onChange(of: workout.lastSummary) { _, _ in refresh() }
        .onChange(of: workout.isActive) { _, _ in refresh() }
        .onChange(of: settings.hasCompletedOnboarding) { _, _ in refresh() }
        .onChange(of: selectedTab) { _, newValue in
            if newValue == .home { refresh() }
        }
    }

    @ViewBuilder
    private var content: some View {
        if let snapshot {
            if isFirstRun(snapshot) {
                HomeFirstRunCard(onChooseRoutine: goToTrain, onLoadDemo: loadDemo)
            } else {
                dashboard(snapshot)
            }
        }
    }

    @ViewBuilder
    private func dashboard(_ snapshot: TrainingSnapshot) -> some View {
        HomeTodayCard(snapshot: snapshot, selectedTab: $selectedTab)
        HomeWeekStrip(snapshot: snapshot)
        HomeStatsGrid(snapshot: snapshot)
        HomeRecordsSection(records: snapshot.recentRecords) { path.append(.records) }
        HomeRecoverySection(recovery: snapshot.recovery, hasSessions: !snapshot.sessions.isEmpty) {
            path.append(.muscleMap)
        }
        HomeNextWorkoutCard(snapshot: snapshot)
        HomeConsistencySection(days: snapshot.grid(days: 364)) { path.append(.consistency) }
    }

    @ViewBuilder
    private func destination(for route: HomeRoute) -> some View {
        switch route {
        case .records:
            PersonalRecordsView()
        case .muscleMap:
            MuscleMapScreen()
        case .consistency:
            ConsistencyCalendarScreen()
        }
    }

    private func isFirstRun(_ snapshot: TrainingSnapshot) -> Bool {
        !hasPrograms && snapshot.sessions.isEmpty && !workout.isActive
    }

    private func refresh() {
        let repository = WorkoutRepository(context: context)
        hasPrograms = !repository.programs().isEmpty
        snapshot = StatsService.snapshot(context: context)
    }

    private func goToTrain() {
        Haptics.tap()
        selectedTab = .train
    }

    private func loadDemo() {
        DemoDataSeeder.seed(context: context)
        Haptics.success()
        refresh()
    }
}

/// Cabecera: marca, saludo con fecha y racha.
struct HomeHeader: View {
    let streak: Int
    let name: String

    @Environment(\.accent) private var accent

    var body: some View {
        VStack(alignment: .leading, spacing: OL.Space.m) {
            HStack {
                OverloadWordmark(size: 15)
                Spacer()
                streakBadge
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(greeting)
                    .font(.olDisplay(24))
                    .foregroundStyle(OL.Palette.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Text(dateText)
                    .font(.olCaption)
                    .foregroundStyle(OL.Palette.textSecondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var streakBadge: some View {
        HStack(spacing: 4) {
            Image(systemName: "flame.fill")
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(streak > 0 ? accent : OL.Palette.textTertiary)
            Text(verbatim: "\(streak)")
                .font(.olNumber(17))
                .foregroundStyle(OL.Palette.textPrimary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .background(OL.Palette.surfaceRaised, in: Capsule())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Racha: \(streak) entrenamientos"))
    }

    private var greeting: String {
        let hour: Int = Calendar.current.component(.hour, from: Date())
        let base: String
        if hour < 12 {
            base = String(localized: "Buenos días")
        } else if hour < 20 {
            base = String(localized: "Buenas tardes")
        } else {
            base = String(localized: "Buenas noches")
        }
        let trimmed: String = name.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return base }
        return "\(base), \(trimmed)"
    }

    private var dateText: String {
        let text: String = Date().formatted(.dateTime.weekday(.wide).day().month(.wide))
        return text.prefix(1).uppercased() + text.dropFirst()
    }
}

/// Primer uso: sin rutinas ni sesiones.
struct HomeFirstRunCard: View {
    let onChooseRoutine: () -> Void
    let onLoadDemo: () -> Void

    @Environment(\.accent) private var accent

    var body: some View {
        OLCard(padding: OL.Space.xl) {
            VStack(alignment: .leading, spacing: OL.Space.l) {
                OverloadMark(size: 40)
                VStack(alignment: .leading, spacing: OL.Space.s) {
                    Text("Empieza tu primera semana")
                        .font(.olDisplay(22))
                        .foregroundStyle(OL.Palette.textPrimary)
                    Text("Elige una rutina y registra tu primer entrenamiento. Aquí verás tu volumen, tus récords, tu recuperación estimada y tu constancia.")
                        .font(.olBody)
                        .foregroundStyle(OL.Palette.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                PrimaryButton(title: String(localized: "Elegir una rutina"), systemImage: "list.bullet.rectangle", action: onChooseRoutine)
                SecondaryButton(title: String(localized: "Cargar datos de demostración"), systemImage: "sparkles", action: onLoadDemo)
                Text("Los datos de demostración se marcan como tales y puedes eliminarlos en Perfil → Datos.")
                    .font(.olCaption)
                    .foregroundStyle(OL.Palette.textTertiary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
