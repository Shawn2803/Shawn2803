import SwiftUI
import OverloadKit

/// Entrenamiento en curso: tiempo, pulso y lista de ejercicios.
struct WatchWorkoutView: View {
    @EnvironmentObject private var model: WatchSessionModel
    @EnvironmentObject private var heart: WatchHeartRateMonitor
    @State private var isConfirmingFinish = false

    var body: some View {
        List {
            WatchWorkoutHeader(startedAt: model.state.startedAt, heartRate: heart.heartRate)
                .listRowBackground(Color.clear)
            if model.state.exercises.isEmpty {
                Text("Añade ejercicios desde el iPhone")
                    .font(.footnote)
                    .foregroundStyle(WatchTheme.textSecondary)
            }
            ForEach(model.state.exercises) { exercise in
                NavigationLink(value: exercise.id) {
                    WatchExerciseRow(exercise: exercise)
                }
            }
            if !model.isPhoneReachable {
                Text("iPhone fuera de alcance: los cambios se enviarán al reconectar.")
                    .font(.caption2)
                    .foregroundStyle(WatchTheme.textSecondary)
                    .listRowBackground(Color.clear)
            }
            Button("Terminar", role: .destructive) {
                isConfirmingFinish = true
            }
        }
        .navigationTitle(model.state.workoutName)
        .confirmationDialog("¿Terminar el entrenamiento?", isPresented: $isConfirmingFinish, titleVisibility: .visible) {
            Button("Terminar", role: .destructive) {
                model.finishWorkout()
            }
            Button("Cancelar", role: .cancel) {}
        }
    }
}

struct WatchWorkoutHeader: View {
    let startedAt: Date?
    let heartRate: Double?

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            if let startedAt {
                Text(startedAt, style: .timer)
                    .font(WatchTheme.numberFont(22))
                    .foregroundStyle(WatchTheme.accent)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            Spacer(minLength: 4)
            if let heartRate {
                HStack(spacing: 3) {
                    Image(systemName: "heart.fill")
                        .font(.system(size: 11))
                        .foregroundStyle(.red)
                    Text("\(Int(heartRate.rounded()))")
                        .font(WatchTheme.numberFont(16))
                }
            }
        }
    }
}

struct WatchExerciseRow: View {
    let exercise: WatchWorkoutState.ExerciseItem

    var body: some View {
        let done: Int = exercise.sets.filter { $0.isCompleted }.count
        let total: Int = exercise.sets.count
        let finished: Bool = total > 0 && done == total
        VStack(alignment: .leading, spacing: 2) {
            Text(exercise.name)
                .font(.system(size: 15, weight: .semibold))
                .lineLimit(2)
            Text("\(done)/\(total) series")
                .font(.caption2.monospacedDigit())
                .foregroundStyle(finished ? WatchTheme.accent : WatchTheme.textSecondary)
        }
    }
}

/// Series de un ejercicio. Tocar una serie pendiente abre el editor.
struct WatchExerciseView: View {
    let exerciseID: UUID
    @EnvironmentObject private var model: WatchSessionModel
    @State private var editingSet: WatchWorkoutState.SetItem?

    var body: some View {
        List {
            if let exercise = currentExercise {
                ForEach(0..<exercise.sets.count, id: \.self) { index in
                    setRow(exercise.sets[index], number: index + 1)
                }
            } else {
                Text("Este ejercicio ya no está en el entrenamiento")
                    .font(.footnote)
                    .foregroundStyle(WatchTheme.textSecondary)
            }
        }
        .navigationTitle(currentExercise?.name ?? "")
        .sheet(item: $editingSet) { set in
            WatchSetEditorView(set: set, unit: model.state.unit) { weightKg, reps in
                model.completeSet(set, weightKg: weightKg, reps: reps)
                editingSet = nil
            }
        }
    }

    private var currentExercise: WatchWorkoutState.ExerciseItem? {
        model.state.exercises.first { $0.id == exerciseID }
    }

    private func setRow(_ set: WatchWorkoutState.SetItem, number: Int) -> some View {
        Button {
            if !set.isCompleted {
                editingSet = set
            }
        } label: {
            WatchSetRow(set: set, number: number, unit: model.state.unit)
        }
        .disabled(set.isCompleted)
    }
}

struct WatchSetRow: View {
    let set: WatchWorkoutState.SetItem
    let number: Int
    let unit: WeightUnit

    var body: some View {
        HStack(spacing: 8) {
            Text("\(number)")
                .font(WatchTheme.numberFont(14))
                .foregroundStyle(WatchTheme.textSecondary)
                .frame(width: 18, alignment: .leading)
            Text(WatchFormat.setText(set, unit: unit))
                .font(.system(size: 15, weight: .semibold).monospacedDigit())
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Spacer(minLength: 2)
            Image(systemName: set.isCompleted ? "checkmark.circle.fill" : "circle")
                .foregroundStyle(set.isCompleted ? WatchTheme.accent : WatchTheme.textSecondary)
        }
    }
}
