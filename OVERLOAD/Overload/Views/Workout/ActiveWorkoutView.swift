import SwiftUI
import SwiftData
import OverloadKit

/// Recuento de series capturado al abrir la hoja de finalización.
struct WorkoutFinishCounts: Identifiable {
    let id = UUID()
    let completed: Int
    let total: Int
    let exercises: Int
}

/// Registro del entrenamiento en curso. Completar una serie es un solo toque.
@MainActor
struct ActiveWorkoutView: View {
    @Environment(WorkoutManager.self) private var workout
    @Environment(\.accent) private var accent
    @State private var showPicker = false
    @State private var finishCounts: WorkoutFinishCounts?

    var body: some View {
        NavigationStack {
            content
                .olScreenBackground()
                .navigationTitle(workout.session?.name ?? "")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    toolbarContent
                }
                .sheet(isPresented: $showPicker) {
                    ExercisePickerView { definition in
                        _ = workout.addExercise(id: definition.id)
                    }
                }
                .sheet(item: $finishCounts) { counts in
                    WorkoutFinishSheet(counts: counts)
                }
        }
    }

    @ViewBuilder
    private var content: some View {
        if let session = workout.session {
            WorkoutSessionScroll(session: session) {
                showPicker = true
            }
        } else {
            Color.clear
        }
    }

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            Button(action: minimise) {
                Image(systemName: "chevron.down")
                    .font(.system(size: 15, weight: .bold))
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel(Text("Minimizar"))
        }
        ToolbarItem(placement: .topBarTrailing) {
            Button(action: askFinish) {
                Text("Terminar")
                    .font(.system(size: 15, weight: .bold))
            }
        }
        ToolbarItemGroup(placement: .keyboard) {
            Spacer()
            Button("Listo") {
                TrainFormat.hideKeyboard()
            }
            .font(.system(size: 16, weight: .semibold))
        }
    }

    private func minimise() {
        TrainFormat.hideKeyboard()
        workout.isPresentingWorkout = false
    }

    private func askFinish() {
        TrainFormat.hideKeyboard()
        guard let session = workout.session else { return }
        finishCounts = WorkoutFinishCounts(
            completed: session.completedSetCount,
            total: session.totalSetCount,
            exercises: session.exercises.count
        )
    }
}

/// Contenido desplazable: progreso, tarjetas de ejercicio y barra de descanso.
@MainActor
struct WorkoutSessionScroll: View {
    let session: WorkoutSession
    let onAddExercise: () -> Void

    @Environment(WorkoutManager.self) private var workout
    @Environment(\.accent) private var accent

    var body: some View {
        ScrollView {
            VStack(spacing: OL.Space.m) {
                WorkoutProgressHeader(session: session)
                exerciseList
                addExerciseButton
            }
            .padding(.horizontal, OL.Space.m)
            .padding(.vertical, OL.Space.l)
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom) {
            restInset
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.85), value: workout.rest.isRunning)
    }

    @ViewBuilder
    private var exerciseList: some View {
        let ordered: [WorkoutExercise] = session.sortedExercises
        if ordered.isEmpty {
            OLCard {
                EmptyStateView(
                    systemImage: "dumbbell",
                    title: String(localized: "Entrenamiento vacío"),
                    message: String(localized: "Añade tu primer ejercicio para empezar a registrar series.")
                )
            }
        } else {
            ForEach(ordered) { exercise in
                WorkoutExerciseCard(
                    exercise: exercise,
                    canMoveUp: exercise.id != ordered.first?.id,
                    canMoveDown: exercise.id != ordered.last?.id
                )
            }
        }
    }

    private var addExerciseButton: some View {
        Button(action: onAddExercise) {
            HStack(spacing: OL.Space.s) {
                Image(systemName: "plus")
                    .font(.system(size: 15, weight: .bold))
                Text("Añadir ejercicio")
                    .font(.system(size: 15, weight: .bold))
            }
            .foregroundStyle(accent)
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(accent.opacity(0.5), style: StrokeStyle(lineWidth: 1.5, dash: [6, 5]))
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(PressScaleStyle())
    }

    @ViewBuilder
    private var restInset: some View {
        if workout.rest.isRunning {
            WorkoutRestBar()
                .transition(.move(edge: .bottom).combined(with: .opacity))
        }
    }
}

/// Cronómetro de la sesión y progreso de series.
struct WorkoutProgressHeader: View {
    let session: WorkoutSession

    @Environment(\.accent) private var accent

    var body: some View {
        let completed: Int = session.completedSetCount
        let total: Int = session.totalSetCount
        let fraction: Double = total > 0 ? Double(completed) / Double(total) : 0
        VStack(alignment: .leading, spacing: OL.Space.m) {
            HStack(alignment: .lastTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    OLLabel(String(localized: "Tiempo"))
                    Text(session.startedAt, style: .timer)
                        .font(.olNumber(34))
                        .foregroundStyle(OL.Palette.textPrimary)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    OLLabel(String(localized: "Series"))
                    HStack(alignment: .firstTextBaseline, spacing: 2) {
                        Text("\(completed)")
                            .font(.olNumber(34))
                            .foregroundStyle(accent)
                            .contentTransition(.numericText())
                        Text("/\(total)")
                            .font(.olNumber(20, weight: .semibold))
                            .foregroundStyle(OL.Palette.textSecondary)
                    }
                }
            }
            ProgressBar(progress: fraction, height: 6)
                .animation(.spring(response: 0.4, dampingFraction: 0.8), value: fraction)
        }
        .padding(.horizontal, OL.Space.xs)
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: completed)
    }
}

// MARK: - Finalizar

@MainActor
struct WorkoutFinishSheet: View {
    let counts: WorkoutFinishCounts

    @Environment(WorkoutManager.self) private var workout
    @Environment(\.dismiss) private var dismiss
    @State private var fatigue: Int?
    @State private var notes = ""
    @State private var showDiscardConfirm = false
    @State private var isClosing = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: OL.Space.l) {
                    countsCard
                    if counts.completed > 0 {
                        fatigueCard
                        notesCard
                    } else {
                        emptyNotice
                    }
                    buttons
                }
                .padding(OL.Space.l)
            }
            .scrollDismissesKeyboard(.interactively)
            .olScreenBackground()
            .navigationTitle("Terminar entrenamiento")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Seguir entrenando") {
                        dismiss()
                    }
                }
            }
            .confirmationDialog("¿Descartar este entrenamiento?", isPresented: $showDiscardConfirm, titleVisibility: .visible) {
                Button("Descartar entrenamiento", role: .destructive, action: discard)
                Button("Cancelar", role: .cancel) {}
            } message: {
                Text("Se borrarán todas las series registradas en esta sesión. No se puede deshacer.")
            }
        }
        .presentationDetents([.large])
        .disabled(isClosing)
    }

    private var countsCard: some View {
        OLCard {
            HStack(spacing: OL.Space.l) {
                StatTile(title: String(localized: "Series hechas"), value: "\(counts.completed)")
                StatTile(title: String(localized: "Planificadas"), value: "\(counts.total)")
                StatTile(title: String(localized: "Ejercicios"), value: "\(counts.exercises)")
            }
        }
    }

    private var fatigueCard: some View {
        OLCard {
            VStack(alignment: .leading, spacing: OL.Space.m) {
                OLLabel(String(localized: "Fatiga (opcional)"))
                HStack(spacing: OL.Space.s) {
                    ForEach(1...5, id: \.self) { level in
                        fatigueButton(level)
                    }
                }
                Text(fatigueCaption)
                    .font(.olCaption)
                    .foregroundStyle(OL.Palette.textSecondary)
            }
        }
    }

    private func fatigueButton(_ level: Int) -> some View {
        let isOn: Bool = fatigue == level
        return Button {
            fatigue = isOn ? nil : level
            Haptics.tap()
        } label: {
            Text("\(level)")
                .font(.olNumber(20))
                .foregroundStyle(isOn ? OL.Palette.onAccent : OL.Palette.textPrimary)
                .frame(maxWidth: .infinity)
                .frame(height: 48)
                .background(WorkoutFinishFatigueFill(isOn: isOn))
        }
        .buttonStyle(PressScaleStyle())
    }

    private var fatigueCaption: String {
        guard let fatigue else {
            return String(localized: "1 = fresco · 5 = agotado. Ayuda a ajustar las sugerencias de carga.")
        }
        switch fatigue {
        case 1: return String(localized: "Fresco: podrías haber hecho más.")
        case 2: return String(localized: "Bien: buen entrenamiento, con margen.")
        case 3: return String(localized: "Normal: exigente pero sostenible.")
        case 4: return String(localized: "Cansado: te ha costado terminar.")
        default: return String(localized: "Agotado: necesitas recuperar.")
        }
    }

    private var notesCard: some View {
        OLCard {
            VStack(alignment: .leading, spacing: OL.Space.s) {
                OLLabel(String(localized: "Notas"))
                TextField("¿Cómo ha ido la sesión?", text: $notes, axis: .vertical)
                    .lineLimit(2...6)
                    .font(.olBody)
            }
        }
    }

    private var emptyNotice: some View {
        OLCard {
            HStack(alignment: .top, spacing: OL.Space.m) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(OL.Palette.warning)
                Text("No has completado ninguna serie. Si terminas ahora, el entrenamiento se descartará y no contará en tu historial.")
                    .font(.olBody)
                    .foregroundStyle(OL.Palette.textPrimary)
            }
        }
    }

    private var buttons: some View {
        VStack(spacing: OL.Space.m) {
            if counts.completed > 0 {
                PrimaryButton(title: String(localized: "Guardar entrenamiento"), systemImage: "checkmark", action: finish)
                if counts.completed < counts.total {
                    Text("Las series sin completar no se guardan.")
                        .font(.olCaption)
                        .foregroundStyle(OL.Palette.textSecondary)
                }
            }
            Button(role: .destructive) {
                showDiscardConfirm = true
            } label: {
                Text("Descartar entrenamiento")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(OL.Palette.negative)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
            }
        }
    }

    // MARK: Acciones

    private func finish() {
        guard !isClosing else { return }
        isClosing = true
        let chosenFatigue: Int? = fatigue
        let trimmed: String = notes.trimmingCharacters(in: .whitespacesAndNewlines)
        let chosenNotes: String? = trimmed.isEmpty ? nil : trimmed
        let manager: WorkoutManager = workout
        dismiss()
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 350_000_000)
            _ = manager.finish(fatigue: chosenFatigue, notes: chosenNotes)
        }
    }

    private func discard() {
        guard !isClosing else { return }
        isClosing = true
        let manager: WorkoutManager = workout
        dismiss()
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 350_000_000)
            manager.discard()
        }
    }
}

struct WorkoutFinishFatigueFill: View {
    let isOn: Bool

    @Environment(\.accent) private var accent

    var body: some View {
        RoundedRectangle(cornerRadius: OL.Radius.tile, style: .continuous)
            .fill(isOn ? accent : OL.Palette.surfaceRaised)
    }
}
