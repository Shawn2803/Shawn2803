import SwiftUI
import SwiftData
import OverloadKit

/// Anchos de columna compartidos por la cabecera y las filas de la tabla de series.
enum WorkoutSetColumn {
    static let spacing: CGFloat = 6
    static let index: CGFloat = 34
    static let weight: CGFloat = 64
    static let reps: CGFloat = 48
    static let rir: CGFloat = 40
    static let check: CGFloat = 46
    static let rowHeight: CGFloat = 44
    static let rirOptions: [Double] = [0, 0.5, 1, 1.5, 2, 2.5, 3, 4, 5]
    static let rpeOptions: [Double] = [6, 6.5, 7, 7.5, 8, 8.5, 9, 9.5, 10]
}

struct WorkoutSetRowInfo: Identifiable {
    let entry: WorkoutSet
    /// Número entre las series de trabajo (0 para aproximación y calentamiento).
    let number: Int
    let previous: SetRecord?

    var id: UUID { entry.id }
}

/// Tabla de series de un ejercicio.
@MainActor
struct WorkoutSetTable: View {
    let exercise: WorkoutExercise

    @Environment(WorkoutManager.self) private var workout
    @Environment(AppSettings.self) private var settings

    var body: some View {
        VStack(spacing: 4) {
            headerRow
            ForEach(rows) { row in
                WorkoutSetRowView(entry: row.entry, number: row.number, previous: row.previous)
            }
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.85), value: exercise.sets.count)
    }

    private var rows: [WorkoutSetRowInfo] {
        let previous: [SetRecord] = workout.previousSets(for: exercise.exerciseID)
        var result: [WorkoutSetRowInfo] = []
        var workIndex = 0
        for item in exercise.sortedSets {
            if item.type.isPreparatory {
                result.append(WorkoutSetRowInfo(entry: item, number: 0, previous: nil))
            } else {
                let reference: SetRecord? = workIndex < previous.count ? previous[workIndex] : nil
                workIndex += 1
                result.append(WorkoutSetRowInfo(entry: item, number: workIndex, previous: reference))
            }
        }
        return result
    }

    private var headerRow: some View {
        HStack(spacing: WorkoutSetColumn.spacing) {
            headerLabel(String(localized: "Serie"))
                .frame(width: WorkoutSetColumn.index)
            headerLabel(String(localized: "Anterior"))
                .frame(maxWidth: .infinity)
            headerLabel(settings.unit.symbol)
                .frame(width: WorkoutSetColumn.weight)
            headerLabel(String(localized: "Reps"))
                .frame(width: WorkoutSetColumn.reps)
            headerLabel("RIR")
                .frame(width: WorkoutSetColumn.rir)
            Image(systemName: "checkmark")
                .font(.system(size: 10, weight: .heavy))
                .foregroundStyle(OL.Palette.textTertiary)
                .frame(width: WorkoutSetColumn.check)
        }
        .padding(.horizontal, 6)
    }

    private func headerLabel(_ text: String) -> some View {
        Text(text.uppercased())
            .font(.system(size: 10, weight: .semibold).width(.expanded))
            .foregroundStyle(OL.Palette.textTertiary)
            .lineLimit(1)
            .minimumScaleFactor(0.6)
    }
}

enum WorkoutSetField: Hashable {
    case weight
    case reps
}

/// Fila de una serie: peso, repeticiones, RIR y un botón grande para completarla.
@MainActor
struct WorkoutSetRowView: View {
    @Bindable var entry: WorkoutSet
    let number: Int
    let previous: SetRecord?

    @Environment(AppSettings.self) private var settings
    @Environment(WorkoutManager.self) private var workout
    @Environment(\.accent) private var accent
    @State private var weightText = ""
    @State private var repsText = ""
    @State private var showDetails = false
    @State private var isRemoved = false
    @FocusState private var focus: WorkoutSetField?

    var body: some View {
        HStack(spacing: WorkoutSetColumn.spacing) {
            indexCell
            previousCell
            weightField
            repsField
            rirMenu
            checkButton
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 3)
        .background(rowBackground)
        .contextMenu {
            menuItems
        }
        .onAppear(perform: syncBuffers)
        .onChange(of: entry.weight) { _, _ in
            syncWeight()
        }
        .onChange(of: entry.reps) { _, _ in
            syncReps()
        }
        .onChange(of: focus) { oldValue, newValue in
            focusChanged(from: oldValue, to: newValue)
        }
        .sheet(isPresented: $showDetails) {
            WorkoutSetDetailSheet(entry: entry)
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: entry.isCompleted)
    }

    // MARK: Celdas

    private var rowBackground: some View {
        let fill: Color = entry.isCompleted ? accent.opacity(0.14) : Color.clear
        return RoundedRectangle(cornerRadius: OL.Radius.tile, style: .continuous).fill(fill)
    }

    private var fieldFill: Color {
        entry.isCompleted ? accent.opacity(0.1) : OL.Palette.surfaceRaised
    }

    private var indexText: String {
        let badge: String = entry.type.badge
        if !badge.isEmpty {
            return badge
        }
        return "\(number)"
    }

    private var indexColor: Color {
        if entry.type.isPreparatory {
            return OL.Palette.textSecondary
        }
        return entry.type == .working ? OL.Palette.textPrimary : accent
    }

    private var indexCell: some View {
        Menu {
            menuItems
        } label: {
            Text(indexText)
                .font(.olNumber(15))
                .foregroundStyle(indexColor)
                .frame(width: WorkoutSetColumn.index, height: WorkoutSetColumn.rowHeight)
                .background(fieldFill, in: RoundedRectangle(cornerRadius: OL.Radius.chip, style: .continuous))
        }
        .accessibilityLabel(Text("Opciones de la serie"))
    }

    private var previousText: String {
        guard let previous else { return "—" }
        return TrainFormat.setText(previous, settings: settings)
    }

    private var previousCell: some View {
        Button(action: copyPrevious) {
            Text(previousText)
                .font(.olNumber(13, weight: .medium))
                .foregroundStyle(OL.Palette.textSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .frame(maxWidth: .infinity, minHeight: WorkoutSetColumn.rowHeight)
                .contentShape(Rectangle())
        }
        .buttonStyle(PressScaleStyle())
        .disabled(previous == nil || entry.isCompleted)
        .accessibilityHint(Text("Copia el peso y las repeticiones de la sesión anterior"))
    }

    private var weightField: some View {
        TextField("0", text: $weightText)
            .keyboardType(.decimalPad)
            .multilineTextAlignment(.center)
            .font(.olNumber(18))
            .foregroundStyle(OL.Palette.textPrimary)
            .focused($focus, equals: .weight)
            .onSubmit(commitBuffers)
            .frame(width: WorkoutSetColumn.weight, height: WorkoutSetColumn.rowHeight)
            .background(fieldFill, in: RoundedRectangle(cornerRadius: OL.Radius.chip, style: .continuous))
            .accessibilityLabel(Text("Peso"))
    }

    private var repsField: some View {
        TextField("0", text: $repsText)
            .keyboardType(.numberPad)
            .multilineTextAlignment(.center)
            .font(.olNumber(18))
            .foregroundStyle(OL.Palette.textPrimary)
            .focused($focus, equals: .reps)
            .onSubmit(commitBuffers)
            .frame(width: WorkoutSetColumn.reps, height: WorkoutSetColumn.rowHeight)
            .background(fieldFill, in: RoundedRectangle(cornerRadius: OL.Radius.chip, style: .continuous))
            .accessibilityLabel(Text("Repeticiones"))
    }

    private var rirText: String {
        guard let rir = entry.rir else { return "—" }
        return TrainFormat.decimal(rir)
    }

    private var rirMenu: some View {
        Menu {
            Button("Sin RIR") {
                setRIR(nil)
            }
            ForEach(WorkoutSetColumn.rirOptions, id: \.self) { value in
                Button(TrainFormat.decimal(value)) {
                    setRIR(value)
                }
            }
        } label: {
            Text(rirText)
                .font(.olNumber(15, weight: .semibold))
                .foregroundStyle(entry.rir == nil ? OL.Palette.textTertiary : OL.Palette.textPrimary)
                .frame(width: WorkoutSetColumn.rir, height: WorkoutSetColumn.rowHeight)
                .background(fieldFill, in: RoundedRectangle(cornerRadius: OL.Radius.chip, style: .continuous))
        }
        .accessibilityLabel(Text("RIR"))
    }

    private var checkButton: some View {
        Button(action: toggle) {
            Image(systemName: "checkmark")
                .font(.system(size: 17, weight: .heavy))
                .foregroundStyle(entry.isCompleted ? OL.Palette.onAccent : OL.Palette.textTertiary)
                .frame(width: WorkoutSetColumn.check, height: WorkoutSetColumn.rowHeight)
                .background(checkFill, in: RoundedRectangle(cornerRadius: OL.Radius.chip, style: .continuous))
                .scaleEffect(entry.isCompleted ? 1 : 0.92)
        }
        .buttonStyle(PressScaleStyle())
        .accessibilityLabel(Text("Completar serie"))
    }

    private var checkFill: Color {
        entry.isCompleted ? accent : OL.Palette.surfaceRaised
    }

    @ViewBuilder
    private var menuItems: some View {
        Picker(selection: typeBinding) {
            ForEach(SetType.allCases) { type in
                Text(type.name.localized).tag(type)
            }
        } label: {
            Label("Tipo de serie", systemImage: "tag")
        }
        .pickerStyle(.menu)
        Button {
            showDetails = true
        } label: {
            Label("RPE, tempo, duración y nota", systemImage: "slider.horizontal.3")
        }
        Button(role: .destructive, action: remove) {
            Label("Eliminar serie", systemImage: "trash")
        }
    }

    private var typeBinding: Binding<SetType> {
        Binding<SetType>(
            get: { entry.type },
            set: { newValue in
                entry.type = newValue
                workout.commitEdits()
            }
        )
    }

    // MARK: Búferes de texto

    private func syncBuffers() {
        syncWeight()
        syncReps()
    }

    private func syncWeight() {
        guard !isRemoved, focus != .weight else { return }
        weightText = TrainFormat.fieldText(settings.unit.fromKilograms(entry.weight))
    }

    private func syncReps() {
        guard !isRemoved, focus != .reps else { return }
        repsText = entry.reps > 0 ? "\(entry.reps)" : ""
    }

    private func focusChanged(from oldValue: WorkoutSetField?, to newValue: WorkoutSetField?) {
        if oldValue != nil && oldValue != newValue {
            commitBuffers()
        }
    }

    /// Vuelca los textos en la serie (convirtiendo a kg) y guarda solo si algo cambió.
    private func commitBuffers() {
        guard !isRemoved else { return }
        var changed = false
        let typedWeight: Double = max(0, TrainFormat.parseDecimal(weightText) ?? 0)
        let shownWeight: Double = TrainFormat.parseDecimal(TrainFormat.fieldText(settings.unit.fromKilograms(entry.weight))) ?? 0
        if abs(typedWeight - shownWeight) > 0.0001 {
            entry.weight = settings.unit.toKilograms(typedWeight)
            changed = true
        }
        let typedReps: Int = max(0, TrainFormat.parseInt(repsText) ?? 0)
        if typedReps != entry.reps {
            entry.reps = typedReps
            changed = true
        }
        if changed {
            workout.commitEdits()
        }
    }

    // MARK: Acciones

    private func toggle() {
        commitBuffers()
        workout.toggleSet(entry)
    }

    private func setRIR(_ value: Double?) {
        entry.rir = value
        workout.commitEdits()
    }

    private func copyPrevious() {
        guard let previous else { return }
        entry.weight = previous.weight
        entry.reps = previous.reps
        focus = nil
        weightText = TrainFormat.fieldText(settings.unit.fromKilograms(previous.weight))
        repsText = previous.reps > 0 ? "\(previous.reps)" : ""
        Haptics.tap()
        workout.commitEdits()
    }

    private func remove() {
        isRemoved = true
        focus = nil
        withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) {
            workout.removeSet(entry)
        }
    }
}

// MARK: - Detalles de la serie

/// Datos opcionales de una serie: tipo, RPE, tempo, duración y nota.
@MainActor
struct WorkoutSetDetailSheet: View {
    @Bindable var entry: WorkoutSet

    @Environment(WorkoutManager.self) private var workout
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                effortSection
                executionSection
                noteSection
            }
            .navigationTitle("Detalles de la serie")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Listo") {
                        dismiss()
                    }
                    .font(.system(size: 16, weight: .semibold))
                }
            }
        }
        .presentationDetents([.medium, .large])
        .onDisappear {
            workout.commitEdits()
        }
    }

    private var effortSection: some View {
        Section {
            Picker("Tipo de serie", selection: typeBinding) {
                ForEach(SetType.allCases) { type in
                    Text(type.name.localized).tag(type)
                }
            }
            Picker("RPE", selection: $entry.rpe) {
                Text("Sin RPE").tag(Double?.none)
                ForEach(WorkoutSetColumn.rpeOptions, id: \.self) { value in
                    Text(TrainFormat.decimal(value)).tag(Double?.some(value))
                }
            }
        } footer: {
            Text("RPE: esfuerzo percibido de 6 a 10. Las series de aproximación y calentamiento no cuentan como trabajo efectivo.")
        }
    }

    private var executionSection: some View {
        Section {
            HStack {
                Text("Tempo")
                TextField("3-1-1-0", text: $entry.tempo)
                    .multilineTextAlignment(.trailing)
                    .keyboardType(.numbersAndPunctuation)
            }
            HStack {
                Text("Duración (s)")
                TextField("0", text: durationBinding)
                    .multilineTextAlignment(.trailing)
                    .keyboardType(.numberPad)
            }
        } header: {
            Text("Ejecución")
        }
    }

    private var noteSection: some View {
        Section {
            TextField("Nota de la serie", text: $entry.note, axis: .vertical)
                .lineLimit(1...4)
        } header: {
            Text("Nota")
        }
    }

    private var typeBinding: Binding<SetType> {
        Binding<SetType>(
            get: { entry.type },
            set: { newValue in entry.type = newValue }
        )
    }

    private var durationBinding: Binding<String> {
        Binding<String>(
            get: {
                guard let seconds = entry.durationSeconds, seconds > 0 else { return "" }
                return "\(Int(seconds))"
            },
            set: { newValue in
                if let seconds = TrainFormat.parseInt(newValue), seconds > 0 {
                    entry.durationSeconds = Double(seconds)
                } else {
                    entry.durationSeconds = nil
                }
            }
        )
    }
}
