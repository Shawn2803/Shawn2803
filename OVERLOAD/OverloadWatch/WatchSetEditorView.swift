import SwiftUI
import OverloadKit

/// Editor de una serie: peso y repeticiones con la corona digital (o con los botones − / +).
/// El peso se edita en la unidad del usuario y se envía siempre en kilogramos.
struct WatchSetEditorView: View {
    let set: WatchWorkoutState.SetItem
    let unit: WeightUnit
    let onComplete: (Double, Int) -> Void

    private enum Field: Hashable {
        case weight, reps
    }

    @State private var weight: Double
    @State private var reps: Double
    @FocusState private var focus: Field?

    init(set: WatchWorkoutState.SetItem, unit: WeightUnit, onComplete: @escaping (Double, Int) -> Void) {
        self.set = set
        self.unit = unit
        self.onComplete = onComplete
        _weight = State(initialValue: WatchFormat.displayWeight(kilograms: set.weightKg, unit: unit))
        _reps = State(initialValue: Double(max(0, set.reps)))
    }

    var body: some View {
        VStack(spacing: 6) {
            weightRow
            repsRow
            Button {
                complete()
            } label: {
                Text("Completar")
                    .font(.system(size: 16, weight: .bold))
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(WatchTheme.accent)
            .foregroundStyle(WatchTheme.onAccent)
        }
        .padding(.horizontal, 2)
        .onAppear {
            focus = .weight
        }
    }

    private var weightStep: Double {
        WatchFormat.step(for: unit)
    }

    private var weightRow: some View {
        WatchStepperRow(
            value: OverloadFormat.number(weight, maxDecimals: 1),
            caption: unit.symbol,
            isFocused: focus == .weight,
            onMinus: { weight = max(0, weight - weightStep) },
            onPlus: { weight = min(999, weight + weightStep) }
        )
        .focusable(true)
        .focused($focus, equals: .weight)
        .digitalCrownRotation($weight, from: 0, through: 999, by: weightStep, sensitivity: .medium,
                              isContinuous: false, isHapticFeedbackEnabled: true)
    }

    private var repsRow: some View {
        WatchStepperRow(
            value: "\(Int(reps.rounded()))",
            caption: String(localized: "reps"),
            isFocused: focus == .reps,
            onMinus: { reps = max(0, reps - 1) },
            onPlus: { reps = min(100, reps + 1) }
        )
        .focusable(true)
        .focused($focus, equals: .reps)
        .digitalCrownRotation($reps, from: 0, through: 100, by: 1, sensitivity: .low,
                              isContinuous: false, isHapticFeedbackEnabled: true)
    }

    private func complete() {
        let kilograms: Double = unit.toKilograms(max(0, weight))
        let count: Int = Int(reps.rounded())
        onComplete(kilograms, count)
    }
}

/// Fila "− valor +". La fila enfocada es la que mueve la corona digital.
struct WatchStepperRow: View {
    let value: String
    let caption: String
    let isFocused: Bool
    let onMinus: () -> Void
    let onPlus: () -> Void

    var body: some View {
        HStack(spacing: 4) {
            stepButton(systemImage: "minus", action: onMinus)
            VStack(spacing: 0) {
                Text(value)
                    .font(WatchTheme.numberFont(22))
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Text(caption)
                    .font(WatchTheme.labelFont)
                    .foregroundStyle(WatchTheme.textSecondary)
            }
            .frame(maxWidth: .infinity)
            stepButton(systemImage: "plus", action: onPlus)
        }
        .padding(.vertical, 3)
        .padding(.horizontal, 4)
        .background(WatchTheme.surface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(isFocused ? WatchTheme.accent : Color.clear, lineWidth: 1.5)
        )
    }

    private func stepButton(systemImage: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 14, weight: .bold))
                .frame(width: 30, height: 30)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .foregroundStyle(WatchTheme.accent)
    }
}
