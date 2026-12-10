import ActivityKit
import WidgetKit
import SwiftUI
import OverloadKit

typealias WorkoutActivityContext = ActivityViewContext<WorkoutActivityAttributes>

/// Live Activity del entrenamiento: pantalla de bloqueo, aviso y Dynamic Island.
struct WorkoutLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: WorkoutActivityAttributes.self) { context in
            WorkoutLockScreenView(context: context)
                .activityBackgroundTint(WidgetTheme.background.opacity(0.9))
                .activitySystemActionForegroundColor(WidgetTheme.textPrimary)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    WorkoutIslandLeading(context: context)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    WorkoutIslandTrailing(context: context)
                }
                DynamicIslandExpandedRegion(.center) {
                    WorkoutIslandCenter(context: context)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    WorkoutIslandBottom(context: context)
                }
            } compactLeading: {
                WorkoutIslandIcon(context: context)
            } compactTrailing: {
                WorkoutIslandCompactTimer(context: context)
            } minimal: {
                WorkoutIslandIcon(context: context)
            }
            .keylineTint(WidgetTheme.accent(hex: context.attributes.accentHex))
        }
    }
}

/// Datos derivados del contexto de la actividad.
struct WorkoutActivityInfo {
    let accent: Color
    let workoutName: String
    let exerciseName: String
    let startedAt: Date
    let setIndex: Int
    let setCount: Int
    let completedSets: Int
    /// Intervalo que queda de descanso (desde ahora); `nil` si no hay descanso en curso.
    let restRemaining: ClosedRange<Date>?
    /// Intervalo completo del descanso, para la barra de progreso.
    let restFull: ClosedRange<Date>?

    init(context: WorkoutActivityContext) {
        let state = context.state
        accent = WidgetTheme.accent(hex: context.attributes.accentHex)
        workoutName = context.attributes.workoutName
        exerciseName = state.exerciseName.isEmpty ? context.attributes.workoutName : state.exerciseName
        startedAt = context.attributes.startedAt
        setIndex = state.setIndex
        setCount = state.setCount
        completedSets = state.completedSets
        let now = Date()
        // Al acabar el descanso la actividad caduca (`isStale`) y vuelve a mostrarse el tiempo total.
        if !context.isStale, let end = state.restEndsAt, end > now {
            let total: TimeInterval = max(1, state.restTotalSeconds)
            let fullStart: Date = min(now, end.addingTimeInterval(-total))
            restRemaining = now...end
            restFull = fullStart...end
        } else {
            restRemaining = nil
            restFull = nil
        }
    }

    var isResting: Bool { restRemaining != nil }
}

/// "Serie 2/4" o, si el ejercicio no tiene series, el total completado.
struct WorkoutSetText: View {
    let info: WorkoutActivityInfo

    var body: some View {
        if info.setCount > 0 {
            Text("Serie \(info.setIndex)/\(info.setCount)")
        } else {
            Text("\(info.completedSets) series completadas")
        }
    }
}

/// Cuenta atrás del descanso o tiempo total transcurrido, con ancho fijo para que no se expanda.
struct WorkoutTimerText: View {
    let info: WorkoutActivityInfo
    var width: CGFloat = 72
    var alignment: TextAlignment = .trailing

    var body: some View {
        timer
            .monospacedDigit()
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .multilineTextAlignment(alignment)
            .frame(width: width, alignment: frameAlignment)
    }

    @ViewBuilder
    private var timer: some View {
        if let range = info.restRemaining {
            Text(timerInterval: range, countsDown: true)
        } else {
            Text(info.startedAt, style: .timer)
        }
    }

    private var frameAlignment: Alignment {
        switch alignment {
        case .leading: return .leading
        case .center: return .center
        case .trailing: return .trailing
        }
    }
}

struct WorkoutRestBar: View {
    let range: ClosedRange<Date>
    let accent: Color

    var body: some View {
        ProgressView(timerInterval: range, countsDown: true, label: { EmptyView() }, currentValueLabel: { EmptyView() })
            .progressViewStyle(.linear)
            .tint(accent)
    }
}

// MARK: - Pantalla de bloqueo

struct WorkoutLockScreenView: View {
    let context: WorkoutActivityContext

    var body: some View {
        let info = WorkoutActivityInfo(context: context)
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .center, spacing: 12) {
                WorkoutLockScreenTitles(info: info)
                Spacer(minLength: 8)
                WorkoutLockScreenTimer(info: info)
            }
            if let range = info.restFull {
                WorkoutRestBar(range: range, accent: info.accent)
            }
        }
        .padding(16)
    }
}

struct WorkoutLockScreenTitles: View {
    let info: WorkoutActivityInfo

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(info.workoutName)
                .font(WidgetTheme.labelFont)
                .textCase(.uppercase)
                .tracking(1.2)
                .foregroundStyle(info.accent)
                .lineLimit(1)
            Text(info.exerciseName)
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(WidgetTheme.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
            WorkoutSetText(info: info)
                .font(WidgetTheme.captionFont.monospacedDigit())
                .foregroundStyle(WidgetTheme.textSecondary)
                .lineLimit(1)
        }
    }
}

struct WorkoutLockScreenTimer: View {
    let info: WorkoutActivityInfo

    var body: some View {
        VStack(alignment: .trailing, spacing: 2) {
            caption
                .font(WidgetTheme.labelFont)
                .textCase(.uppercase)
                .tracking(1.2)
                .foregroundStyle(WidgetTheme.textSecondary)
                .lineLimit(1)
            WorkoutTimerText(info: info, width: 104)
                .font(WidgetTheme.numberFont(28))
                .foregroundStyle(info.isResting ? info.accent : WidgetTheme.textPrimary)
        }
    }

    @ViewBuilder
    private var caption: some View {
        if info.isResting {
            Text("Descanso")
        } else {
            Text("Tiempo")
        }
    }
}

// MARK: - Dynamic Island

struct WorkoutIslandIcon: View {
    let context: WorkoutActivityContext

    var body: some View {
        let info = WorkoutActivityInfo(context: context)
        Image(systemName: info.isResting ? "timer" : "dumbbell.fill")
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(info.accent)
    }
}

struct WorkoutIslandCompactTimer: View {
    let context: WorkoutActivityContext

    var body: some View {
        let info = WorkoutActivityInfo(context: context)
        WorkoutTimerText(info: info, width: 46)
            .font(.system(size: 13, weight: .semibold, design: .rounded))
            .foregroundStyle(info.isResting ? info.accent : WidgetTheme.textPrimary)
    }
}

struct WorkoutIslandLeading: View {
    let context: WorkoutActivityContext

    var body: some View {
        let info = WorkoutActivityInfo(context: context)
        VStack(alignment: .leading, spacing: 2) {
            Image(systemName: "dumbbell.fill")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(info.accent)
            WorkoutSetText(info: info)
                .font(.system(size: 12, weight: .semibold).monospacedDigit())
                .foregroundStyle(WidgetTheme.textSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .padding(.leading, 4)
    }
}

struct WorkoutIslandTrailing: View {
    let context: WorkoutActivityContext

    var body: some View {
        let info = WorkoutActivityInfo(context: context)
        VStack(alignment: .trailing, spacing: 2) {
            WorkoutTimerText(info: info, width: 76)
                .font(WidgetTheme.numberFont(20))
                .foregroundStyle(info.isResting ? info.accent : WidgetTheme.textPrimary)
            WorkoutIslandTimerCaption(isResting: info.isResting)
        }
        .padding(.trailing, 4)
    }
}

struct WorkoutIslandTimerCaption: View {
    let isResting: Bool

    var body: some View {
        caption
            .font(.system(size: 10, weight: .semibold))
            .textCase(.uppercase)
            .foregroundStyle(WidgetTheme.textSecondary)
            .lineLimit(1)
    }

    @ViewBuilder
    private var caption: some View {
        if isResting {
            Text("Descanso")
        } else {
            Text("Tiempo")
        }
    }
}

struct WorkoutIslandCenter: View {
    let context: WorkoutActivityContext

    var body: some View {
        let info = WorkoutActivityInfo(context: context)
        Text(info.exerciseName)
            .font(.system(size: 15, weight: .bold))
            .foregroundStyle(WidgetTheme.textPrimary)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
    }
}

struct WorkoutIslandBottom: View {
    let context: WorkoutActivityContext

    var body: some View {
        let info = WorkoutActivityInfo(context: context)
        VStack(alignment: .leading, spacing: 8) {
            if let range = info.restFull {
                WorkoutRestBar(range: range, accent: info.accent)
            }
            HStack {
                Text(info.workoutName)
                    .lineLimit(1)
                Spacer(minLength: 8)
                Text("\(info.completedSets) series completadas")
                    .lineLimit(1)
            }
            .font(.system(size: 12, weight: .medium).monospacedDigit())
            .foregroundStyle(WidgetTheme.textSecondary)
        }
        .padding(.horizontal, 4)
    }
}
