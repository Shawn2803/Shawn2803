import SwiftUI
import SwiftData
import OverloadKit

/// Tarjeta de un ejercicio dentro del entrenamiento en curso.
@MainActor
struct WorkoutExerciseCard: View {
    let exercise: WorkoutExercise
    let canMoveUp: Bool
    let canMoveDown: Bool

    @Environment(WorkoutManager.self) private var workout
    @Environment(\.accent) private var accent
    @State private var suggestion: ProgressionSuggestion?
    @State private var showDetail = false
    @State private var showNoteEditor = false
    @State private var noteDraft = ""
    @State private var showRemoveConfirm = false

    var body: some View {
        OLCard(padding: OL.Space.m) {
            VStack(alignment: .leading, spacing: OL.Space.m) {
                header
                flags
                suggestionBanner
                WorkoutSetTable(exercise: exercise)
                WorkoutExerciseFooter(exercise: exercise)
            }
        }
        .onAppear(perform: loadSuggestion)
        .sheet(isPresented: $showDetail) {
            detailSheet
        }
        .alert("Nota del ejercicio", isPresented: $showNoteEditor) {
            TextField("Agarre, ajuste, sensaciones…", text: $noteDraft)
            Button("Guardar", action: saveNote)
            Button("Cancelar", role: .cancel) {}
        }
        .confirmationDialog("¿Quitar este ejercicio?", isPresented: $showRemoveConfirm, titleVisibility: .visible) {
            Button("Quitar ejercicio", role: .destructive) {
                workout.removeExercise(exercise)
            }
            Button("Cancelar", role: .cancel) {}
        }
    }

    // MARK: Cabecera

    private var header: some View {
        HStack(alignment: .top, spacing: OL.Space.s) {
            Button {
                showDetail = true
            } label: {
                titleBlock
            }
            .buttonStyle(PressScaleStyle())
            Menu {
                menuItems
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(OL.Palette.textSecondary)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
        }
    }

    private var titleBlock: some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(spacing: 6) {
                Text(exercise.displayName)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(accent)
                    .multilineTextAlignment(.leading)
                Image(systemName: "info.circle")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(OL.Palette.textTertiary)
            }
            Text(subtitle)
                .font(.olCaption)
                .foregroundStyle(OL.Palette.textSecondary)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        .contentShape(Rectangle())
    }

    private var subtitle: String {
        var parts: [String] = []
        if let definition = exercise.definition {
            parts.append(definition.primary.name.localized)
            parts.append(definition.equipment.name.localized)
        }
        let range = TrainFormat.repRange(exercise.repMin, exercise.repMax)
        parts.append(String(localized: "\(range) reps · RIR \(TrainFormat.decimal(exercise.targetRIR))"))
        return parts.joined(separator: " · ")
    }

    @ViewBuilder
    private var menuItems: some View {
        Button(action: editNote) {
            Label("Añadir nota", systemImage: "note.text")
        }
        Button(action: togglePain) {
            Label(painTitle, systemImage: "bandage")
        }
        Button(action: toggleTechnique) {
            Label(techniqueTitle, systemImage: "exclamationmark.triangle")
        }
        if canMoveUp {
            Button {
                workout.moveExercise(exercise, by: -1)
            } label: {
                Label("Mover arriba", systemImage: "arrow.up")
            }
        }
        if canMoveDown {
            Button {
                workout.moveExercise(exercise, by: 1)
            } label: {
                Label("Mover abajo", systemImage: "arrow.down")
            }
        }
        Button(role: .destructive) {
            showRemoveConfirm = true
        } label: {
            Label("Quitar ejercicio", systemImage: "trash")
        }
    }

    private var painTitle: String {
        if exercise.painReported {
            return String(localized: "Quitar marca de dolor")
        }
        return String(localized: "Marcar dolor o molestia")
    }

    private var techniqueTitle: String {
        if exercise.poorTechnique {
            return String(localized: "Quitar marca de técnica")
        }
        return String(localized: "Marcar técnica deficiente")
    }

    // MARK: Avisos y nota

    @ViewBuilder
    private var flags: some View {
        let letter: String? = TrainFormat.supersetLetter(exercise.supersetGroup)
        let hasFlags: Bool = exercise.painReported || exercise.poorTechnique || letter != nil
        if hasFlags {
            HStack(spacing: OL.Space.s) {
                if let letter {
                    WorkoutFlagBadge(text: String(localized: "Superserie \(letter)"), systemImage: "link", color: accent)
                }
                if exercise.painReported {
                    WorkoutFlagBadge(text: String(localized: "Dolor"), systemImage: "bandage.fill", color: OL.Palette.negative)
                }
                if exercise.poorTechnique {
                    WorkoutFlagBadge(text: String(localized: "Técnica"), systemImage: "exclamationmark.triangle.fill", color: OL.Palette.warning)
                }
            }
        }
        if !exercise.notes.isEmpty {
            Button(action: editNote) {
                Text(exercise.notes)
                    .font(.olCaption)
                    .foregroundStyle(OL.Palette.textSecondary)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .buttonStyle(PressScaleStyle())
        }
    }

    @ViewBuilder
    private var suggestionBanner: some View {
        if let suggestion {
            WorkoutSuggestionBanner(suggestion: suggestion) {
                workout.apply(suggestion, to: exercise)
            }
        }
    }

    private var detailSheet: some View {
        WorkoutExerciseDetailSheet(exerciseID: exercise.exerciseID)
    }

    // MARK: Acciones

    private func loadSuggestion() {
        if suggestion == nil {
            suggestion = workout.suggestion(for: exercise)
        }
    }

    private func editNote() {
        noteDraft = exercise.notes
        showNoteEditor = true
    }

    private func saveNote() {
        exercise.notes = noteDraft.trimmingCharacters(in: .whitespacesAndNewlines)
        workout.commitEdits()
    }

    private func togglePain() {
        exercise.painReported.toggle()
        if exercise.painReported {
            Haptics.warning()
        }
        workout.commitEdits()
    }

    private func toggleTechnique() {
        exercise.poorTechnique.toggle()
        workout.commitEdits()
    }
}

/// Ficha del ejercicio presentada como hoja desde el registro.
struct WorkoutExerciseDetailSheet: View {
    let exerciseID: String

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            content
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("Cerrar") {
                            dismiss()
                        }
                    }
                }
        }
    }

    @ViewBuilder
    private var content: some View {
        if let definition = ExerciseLibrary.shared.exercise(id: exerciseID) {
            ExerciseDetailView(exercise: definition)
        } else {
            EmptyStateView(
                systemImage: "questionmark.circle",
                title: String(localized: "Ejercicio no disponible"),
                message: String(localized: "Este ejercicio ya no está en tu biblioteca.")
            )
            .olScreenBackground()
        }
    }
}

struct WorkoutFlagBadge: View {
    let text: String
    let systemImage: String
    let color: Color

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: systemImage)
                .font(.system(size: 10, weight: .bold))
            Text(text)
                .font(.system(size: 11, weight: .bold))
        }
        .foregroundStyle(color)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(color.opacity(0.14), in: Capsule())
    }
}

// MARK: - Sugerencia de sobrecarga progresiva

/// Sugerencia opcional y explicada. Nunca se aplica sola: solo con "Aplicar".
struct WorkoutSuggestionBanner: View {
    let suggestion: ProgressionSuggestion
    let onApply: () -> Void

    @Environment(AppSettings.self) private var settings
    @Environment(\.accent) private var accent
    @State private var isExpanded = false
    @State private var wasApplied = false

    var body: some View {
        VStack(alignment: .leading, spacing: OL.Space.s) {
            Button(action: toggle) {
                titleRow
            }
            .buttonStyle(PressScaleStyle())
            if isExpanded {
                details
            }
        }
        .padding(.horizontal, OL.Space.m)
        .padding(.vertical, OL.Space.s)
        .background(tint.opacity(0.1), in: RoundedRectangle(cornerRadius: OL.Radius.tile, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: OL.Radius.tile, style: .continuous)
                .strokeBorder(tint.opacity(0.35), lineWidth: 1)
        )
    }

    private var tint: Color {
        suggestion.isCautionary ? OL.Palette.warning : accent
    }

    private var iconName: String {
        suggestion.isCautionary ? "exclamationmark.triangle.fill" : "chart.line.uptrend.xyaxis"
    }

    private var titleRow: some View {
        HStack(spacing: OL.Space.s) {
            Image(systemName: iconName)
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(tint)
            Text(suggestion.title.localized)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(OL.Palette.textPrimary)
                .multilineTextAlignment(.leading)
            Spacer(minLength: OL.Space.s)
            Image(systemName: "chevron.down")
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(OL.Palette.textSecondary)
                .rotationEffect(.degrees(isExpanded ? 180 : 0))
        }
        .frame(minHeight: 36)
        .contentShape(Rectangle())
    }

    private var details: some View {
        VStack(alignment: .leading, spacing: OL.Space.s) {
            ForEach(Array(suggestion.reasons.enumerated()), id: \.offset) { _, reason in
                reasonRow(reason.localized)
            }
            if !suggestion.targets.isEmpty {
                Text(targetsText)
                    .font(.olNumber(13, weight: .semibold))
                    .foregroundStyle(OL.Palette.textPrimary)
                applyButton
            }
            Text("Sugerencia orientativa basada en tu historial. Tú decides.")
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(OL.Palette.textTertiary)
        }
        .transition(.opacity)
    }

    private func reasonRow(_ text: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Text("•")
                .foregroundStyle(tint)
            Text(text)
                .font(.olCaption)
                .foregroundStyle(OL.Palette.textSecondary)
                .multilineTextAlignment(.leading)
        }
    }

    private var targetsText: String {
        let records: [SetRecord] = suggestion.targets.map { SetRecord(weight: $0.weight, reps: $0.reps) }
        return TrainFormat.setsSummary(records, settings: settings)
    }

    private var applyButton: some View {
        Button(action: apply) {
            HStack(spacing: 6) {
                Image(systemName: wasApplied ? "checkmark" : "arrow.down.to.line")
                    .font(.system(size: 12, weight: .bold))
                Text(applyTitle)
                    .font(.system(size: 14, weight: .bold))
            }
            .foregroundStyle(OL.Palette.onAccent)
            .padding(.horizontal, OL.Space.l)
            .frame(height: 44)
            .background(tint, in: Capsule())
        }
        .buttonStyle(PressScaleStyle())
    }

    private var applyTitle: String {
        if wasApplied {
            return String(localized: "Aplicada")
        }
        return String(localized: "Aplicar")
    }

    private func toggle() {
        Haptics.tap()
        withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) {
            isExpanded.toggle()
        }
    }

    private func apply() {
        onApply()
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            wasApplied = true
        }
    }
}

// MARK: - Pie de tarjeta

/// Añadir serie (con tipo) y control de descanso del ejercicio.
@MainActor
struct WorkoutExerciseFooter: View {
    let exercise: WorkoutExercise

    @Environment(WorkoutManager.self) private var workout
    @Environment(\.accent) private var accent

    private static let restOptions: [Int] = [30, 45, 60, 90, 120, 150, 180, 240, 300]

    var body: some View {
        HStack(spacing: OL.Space.s) {
            addSetButton
            typeMenu
            Spacer(minLength: 0)
            restMenu
        }
    }

    private var addSetButton: some View {
        Button {
            addSet(.working)
        } label: {
            HStack(spacing: 6) {
                Image(systemName: "plus")
                    .font(.system(size: 13, weight: .bold))
                Text("Añadir serie")
                    .font(.system(size: 14, weight: .semibold))
            }
            .foregroundStyle(OL.Palette.textPrimary)
            .padding(.horizontal, OL.Space.m)
            .frame(height: 44)
            .background(OL.Palette.surfaceRaised, in: RoundedRectangle(cornerRadius: OL.Radius.tile, style: .continuous))
        }
        .buttonStyle(PressScaleStyle())
    }

    private var typeMenu: some View {
        Menu {
            ForEach(SetType.allCases) { type in
                Button(type.name.localized) {
                    addSet(type)
                }
            }
        } label: {
            Image(systemName: "chevron.down")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(OL.Palette.textSecondary)
                .frame(width: 44, height: 44)
                .background(OL.Palette.surfaceRaised, in: RoundedRectangle(cornerRadius: OL.Radius.tile, style: .continuous))
        }
        .accessibilityLabel(Text("Añadir serie de otro tipo"))
    }

    private var restMenu: some View {
        Menu {
            ForEach(WorkoutExerciseFooter.restOptions, id: \.self) { seconds in
                Button {
                    setRest(seconds)
                } label: {
                    restOptionLabel(seconds)
                }
            }
        } label: {
            HStack(spacing: 6) {
                Image(systemName: "timer")
                    .font(.system(size: 13, weight: .semibold))
                Text(TrainFormat.rest(exercise.restSeconds))
                    .font(.olNumber(15, weight: .semibold))
            }
            .foregroundStyle(accent)
            .padding(.horizontal, OL.Space.m)
            .frame(height: 44)
            .background(OL.Palette.surfaceRaised, in: RoundedRectangle(cornerRadius: OL.Radius.tile, style: .continuous))
        }
        .accessibilityLabel(Text("Descanso entre series"))
    }

    @ViewBuilder
    private func restOptionLabel(_ seconds: Int) -> some View {
        if seconds == exercise.restSeconds {
            Label(TrainFormat.rest(seconds), systemImage: "checkmark")
        } else {
            Text(TrainFormat.rest(seconds))
        }
    }

    private func addSet(_ type: SetType) {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
            _ = workout.addSet(to: exercise, type: type)
        }
        Haptics.tap()
    }

    private func setRest(_ seconds: Int) {
        exercise.restSeconds = seconds
        workout.commitEdits()
    }
}
