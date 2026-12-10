import SwiftUI
import SwiftData
import OverloadKit

/// Editor de un día de rutina: nombre, día de la semana y ejercicios.
@MainActor
struct TrainDayEditorView: View {
    @Bindable var day: RoutineDay

    @Environment(\.modelContext) private var context
    @Environment(WorkoutManager.self) private var workout
    @State private var showPicker = false

    var body: some View {
        List {
            infoSection
            exercisesSection
            startSection
        }
        .scrollContentBackground(.hidden)
        .olScreenBackground()
        .navigationTitle("Día")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                EditButton()
            }
        }
        .sheet(isPresented: $showPicker) {
            ExercisePickerView { definition in
                add(definition)
            }
        }
        .onDisappear(perform: save)
    }

    private var infoSection: some View {
        Section {
            TextField("Nombre del día", text: $day.name)
                .font(.olBodyStrong)
            Picker("Día de la semana", selection: $day.weekday) {
                ForEach(TrainWeekday.ordered, id: \.self) { weekday in
                    Text(TrainWeekday.name(weekday)).tag(weekday)
                }
            }
        } header: {
            Text("Día")
        }
        .listRowBackground(OL.Palette.surface)
    }

    private var exercisesSection: some View {
        Section {
            ForEach(day.sortedExercises) { item in
                NavigationLink {
                    TrainExerciseEditorView(item: item)
                } label: {
                    TrainRoutineExerciseRow(item: item)
                }
            }
            .onMove(perform: move)
            .onDelete(perform: delete)
            Button {
                showPicker = true
            } label: {
                Label("Añadir ejercicio", systemImage: "plus.circle.fill")
                    .font(.olBodyStrong)
            }
        } header: {
            Text("Ejercicios")
        } footer: {
            Text("Mantén pulsada una fila y arrástrala para reordenar.")
        }
        .listRowBackground(OL.Palette.surface)
    }

    private var startSection: some View {
        Section {
            PrimaryButton(title: startTitle, systemImage: "play.fill", action: start)
                .listRowInsets(EdgeInsets())
        }
        .listRowBackground(Color.clear)
    }

    private var startTitle: String {
        if workout.isActive {
            return String(localized: "Continuar entrenamiento")
        }
        return String(localized: "Empezar este día ahora")
    }

    // MARK: Acciones

    private func save() {
        try? context.save()
    }

    private func start() {
        save()
        workout.start(day: day)
    }

    private func add(_ definition: ExerciseDefinition) {
        let defaults = WorkoutRepository(context: context).settings(for: definition.id)
        let order: Int = (day.exercises.map { $0.order }.max() ?? -1) + 1
        let item = RoutineExercise(
            exerciseID: definition.id, order: order, targetSets: 3,
            repMin: defaults.repMin, repMax: defaults.repMax,
            targetRIR: defaults.targetRIR, restSeconds: defaults.restSeconds
        )
        day.exercises.append(item)
        save()
    }

    private func move(from source: IndexSet, to destination: Int) {
        var ordered: [RoutineExercise] = day.sortedExercises
        ordered.move(fromOffsets: source, toOffset: destination)
        var index = 0
        for item in ordered {
            item.order = index
            index += 1
        }
        save()
    }

    private func delete(at offsets: IndexSet) {
        let ordered: [RoutineExercise] = day.sortedExercises
        for offset in offsets where offset < ordered.count {
            let item = ordered[offset]
            day.exercises.removeAll { $0.id == item.id }
            context.delete(item)
        }
        var index = 0
        for item in day.sortedExercises {
            item.order = index
            index += 1
        }
        save()
    }
}

/// Fila de un ejercicio planificado.
struct TrainRoutineExerciseRow: View {
    let item: RoutineExercise

    @Environment(\.accent) private var accent

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(spacing: OL.Space.s) {
                Text(TrainRoutineText.exerciseName(item.exerciseID))
                    .font(.olBodyStrong)
                    .foregroundStyle(OL.Palette.textPrimary)
                    .lineLimit(1)
                if let letter = TrainFormat.supersetLetter(item.supersetGroup) {
                    Text("SS \(letter)")
                        .font(.system(size: 10, weight: .heavy))
                        .foregroundStyle(accent)
                }
            }
            Text(prescription)
                .font(.olNumber(13, weight: .medium))
                .foregroundStyle(OL.Palette.textSecondary)
        }
        .frame(minHeight: 44, alignment: .leading)
    }

    private var prescription: String {
        TrainRoutineText.prescription(sets: item.targetSets, repMin: item.repMin, repMax: item.repMax,
                                      rir: item.targetRIR, rest: item.restSeconds)
    }
}

/// Editor de un ejercicio planificado: series, rango, RIR, descanso, notas y superserie.
struct TrainExerciseEditorView: View {
    @Bindable var item: RoutineExercise

    @Environment(\.modelContext) private var context

    var body: some View {
        List {
            volumeSection
            restSection
            extraSection
        }
        .scrollContentBackground(.hidden)
        .olScreenBackground()
        .navigationTitle(TrainRoutineText.exerciseName(item.exerciseID))
        .navigationBarTitleDisplayMode(.inline)
        .onDisappear {
            try? context.save()
        }
    }

    private var volumeSection: some View {
        Section {
            Stepper(value: $item.targetSets, in: 1...12) {
                valueRow(String(localized: "Series"), value: "\(item.targetSets)")
            }
            Stepper(value: $item.repMin, in: 1...max(1, item.repMax)) {
                valueRow(String(localized: "Repeticiones mínimas"), value: "\(item.repMin)")
            }
            Stepper(value: $item.repMax, in: min(50, max(1, item.repMin))...50) {
                valueRow(String(localized: "Repeticiones máximas"), value: "\(item.repMax)")
            }
            Stepper(value: $item.targetRIR, in: 0...5, step: 0.5) {
                valueRow(String(localized: "RIR objetivo"), value: TrainFormat.decimal(item.targetRIR))
            }
        } header: {
            Text("Objetivo")
        } footer: {
            Text("RIR: repeticiones que dejas en reserva antes del fallo.")
        }
        .listRowBackground(OL.Palette.surface)
    }

    private var restSection: some View {
        Section {
            Stepper(value: $item.restSeconds, in: 0...600, step: 15) {
                valueRow(String(localized: "Descanso"), value: TrainFormat.rest(item.restSeconds))
            }
            HStack(spacing: OL.Space.s) {
                ForEach(TrainFormat.restPresets, id: \.self) { seconds in
                    restChip(seconds)
                }
            }
        } header: {
            Text("Descanso entre series")
        }
        .listRowBackground(OL.Palette.surface)
    }

    private func restChip(_ seconds: Int) -> some View {
        Button {
            item.restSeconds = seconds
            Haptics.tap()
        } label: {
            Chip(text: TrainFormat.rest(seconds), isSelected: item.restSeconds == seconds)
        }
        .buttonStyle(PressScaleStyle())
    }

    private var extraSection: some View {
        Section {
            Picker("Superserie", selection: $item.supersetGroup) {
                Text("Ninguna").tag(Int?.none)
                Text("Grupo A").tag(Int?.some(1))
                Text("Grupo B").tag(Int?.some(2))
                Text("Grupo C").tag(Int?.some(3))
            }
            TextField("Notas (agarre, ajuste de la máquina…)", text: $item.notes, axis: .vertical)
                .lineLimit(1...4)
        } header: {
            Text("Opciones")
        } footer: {
            Text("Los ejercicios del mismo grupo se hacen seguidos y solo se descansa tras el último.")
        }
        .listRowBackground(OL.Palette.surface)
    }

    private func valueRow(_ title: String, value: String) -> some View {
        HStack {
            Text(title)
                .foregroundStyle(OL.Palette.textPrimary)
            Spacer()
            Text(value)
                .font(.olNumber(17))
                .foregroundStyle(OL.Palette.textPrimary)
        }
    }
}
