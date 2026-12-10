import SwiftUI
import SwiftData
import OverloadKit

/// Tarjeta principal "Hoy": qué toca y el botón para empezar.
@MainActor
struct HomeTodayCard: View {
    let snapshot: TrainingSnapshot
    @Binding var selectedTab: AppTab

    @Environment(WorkoutManager.self) private var workout
    @Environment(\.accent) private var accent

    var body: some View {
        OLCard(padding: OL.Space.xl) {
            VStack(alignment: .leading, spacing: OL.Space.l) {
                headerRow
                stateContent
            }
        }
    }

    private var headerRow: some View {
        HStack {
            OLLabel(String(localized: "Hoy"))
            Spacer()
            if isDeload {
                HomeBadge(text: String(localized: "Semana de descarga"), color: OL.Palette.warning)
            }
        }
    }

    private var isDeload: Bool {
        snapshot.program?.isDeloadWeek() ?? false
    }

    @ViewBuilder
    private var stateContent: some View {
        if workout.isActive {
            activeContent
        } else if let day = snapshot.todayDay {
            if snapshot.todayCompleted {
                completedContent(day)
            } else {
                plannedContent(day)
            }
        } else if snapshot.todayCompleted {
            extraCompletedContent
        } else if snapshot.program != nil {
            restContent
        } else {
            noProgramContent
        }
    }

    // MARK: Estados

    private var activeContent: some View {
        VStack(alignment: .leading, spacing: OL.Space.l) {
            title(workout.session?.name ?? String(localized: "Entrenamiento"))
            if let start = workout.session?.startedAt {
                HStack(spacing: OL.Space.s) {
                    Circle().fill(accent).frame(width: 8, height: 8)
                    Text("En curso")
                        .font(.olBodyStrong)
                        .foregroundStyle(OL.Palette.textSecondary)
                    Text(start, style: .timer)
                        .font(.olNumber(17))
                        .foregroundStyle(OL.Palette.textPrimary)
                }
            }
            PrimaryButton(title: String(localized: "Continuar entrenamiento"), systemImage: "play.fill") {
                workout.isPresentingWorkout = true
            }
        }
    }

    private func plannedContent(_ day: RoutineDay) -> some View {
        VStack(alignment: .leading, spacing: OL.Space.l) {
            title(day.name)
            HomeMuscleChips(muscles: day.muscles)
            HomeDayFacts(day: day, isDeload: isDeload)
            HomeReadinessRow(readiness: readiness(for: day))
            PrimaryButton(title: String(localized: "Empezar entrenamiento"), systemImage: "play.fill") {
                workout.start(day: day)
            }
        }
    }

    private func completedContent(_ day: RoutineDay) -> some View {
        VStack(alignment: .leading, spacing: OL.Space.l) {
            title(day.name)
            HomeMuscleChips(muscles: day.muscles)
            completedBanner
        }
    }

    private var extraCompletedContent: some View {
        VStack(alignment: .leading, spacing: OL.Space.l) {
            title(String(localized: "Entrenamiento extra"))
            completedBanner
        }
    }

    private var completedBanner: some View {
        HStack(spacing: OL.Space.s) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 20, weight: .bold))
            Text("Completado hoy ✓")
                .font(.system(size: 16, weight: .bold).width(.expanded))
        }
        .foregroundStyle(accent)
        .frame(maxWidth: .infinity)
        .frame(height: 54)
        .background(accent.opacity(0.14), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var restContent: some View {
        VStack(alignment: .leading, spacing: OL.Space.l) {
            title(String(localized: "Descanso programado"))
            Text("Hoy toca recuperar. El descanso forma parte del plan y no rompe tu racha.")
                .font(.olBody)
                .foregroundStyle(OL.Palette.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            SecondaryButton(title: String(localized: "Entrenar igualmente"), systemImage: "dumbbell.fill") {
                selectedTab = .train
            }
        }
    }

    private var noProgramContent: some View {
        VStack(alignment: .leading, spacing: OL.Space.l) {
            title(String(localized: "Sin rutina activa"))
            Text("Activa una rutina para ver aquí tu entrenamiento de cada día, o empieza un entrenamiento libre.")
                .font(.olBody)
                .foregroundStyle(OL.Palette.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            PrimaryButton(title: String(localized: "Ir a Entrenar"), systemImage: "arrow.right") {
                selectedTab = .train
            }
        }
    }

    // MARK: Piezas

    private func title(_ text: String) -> some View {
        Text(text)
            .font(.olDisplay(26))
            .foregroundStyle(OL.Palette.textPrimary)
            .lineLimit(2)
            .minimumScaleFactor(0.6)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func readiness(for day: RoutineDay) -> Double? {
        guard !snapshot.sessions.isEmpty else { return nil }
        let muscles: [MuscleGroup] = day.muscles
        guard !muscles.isEmpty else { return nil }
        return RecoveryEstimator.readiness(for: muscles, recovery: snapshot.recovery)
    }
}

/// Etiqueta pequeña de estado (p. ej. semana de descarga).
struct HomeBadge: View {
    let text: String
    let color: Color

    var body: some View {
        Text(text.uppercased())
            .font(.system(size: 10, weight: .bold).width(.expanded))
            .tracking(0.8)
            .foregroundStyle(color)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(color.opacity(0.15), in: Capsule())
    }
}

/// Grupos musculares del día.
struct HomeMuscleChips: View {
    let muscles: [MuscleGroup]

    var body: some View {
        if !muscles.isEmpty {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: OL.Space.s) {
                    ForEach(Array(muscles.prefix(6))) { muscle in
                        Chip(text: muscle.name.localized)
                    }
                }
            }
        }
    }
}

/// Ejercicios y series previstas.
struct HomeDayFacts: View {
    let day: RoutineDay
    let isDeload: Bool

    var body: some View {
        HStack(spacing: OL.Space.xl) {
            fact(value: day.exercises.count, label: String(localized: "Ejercicios"))
            fact(value: estimatedSets, label: String(localized: "Series previstas"))
            Spacer(minLength: 0)
        }
    }

    /// En semana de descarga el registro precarga una serie menos por ejercicio.
    private var estimatedSets: Int {
        guard isDeload else { return day.totalSets }
        return day.exercises.reduce(0) { $0 + max(1, $1.targetSets - 1) }
    }

    private func fact(value: Int, label: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(verbatim: "\(value)")
                .font(.olNumber(28))
                .foregroundStyle(OL.Palette.textPrimary)
            OLLabel(label)
        }
    }
}

/// "Recuperación estimada 86 %" para los músculos del día.
struct HomeReadinessRow: View {
    let readiness: Double?

    var body: some View {
        if let readiness {
            let percent: Int = Int((readiness * 100).rounded())
            let percentText: String = "\(percent) %"
            VStack(alignment: .leading, spacing: OL.Space.s) {
                HStack {
                    Text("Recuperación estimada \(percentText)")
                        .font(.olBodyStrong)
                        .foregroundStyle(OL.Palette.textPrimary)
                    Spacer()
                    Text("Estimación")
                        .font(.olCaption)
                        .foregroundStyle(OL.Palette.textTertiary)
                }
                ProgressBar(progress: readiness, height: 6)
            }
        }
    }
}
