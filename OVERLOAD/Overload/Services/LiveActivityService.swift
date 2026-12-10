import Foundation
import ActivityKit
import OverloadKit

/// Live Activity del entrenamiento en curso (pantalla de bloqueo y Dynamic Island).
/// La interfaz vive en la extensión `OverloadWidgets`; aquí solo se crea, actualiza y termina.
@MainActor
final class LiveActivityService {
    private var activity: Activity<WorkoutActivityAttributes>?
    private var lastState: WorkoutActivityAttributes.ContentState?
    /// Las operaciones se encadenan para que `update` y `end` lleguen al sistema en orden.
    private var pipeline: Task<Void, Never>?

    nonisolated init() {}

    var isEnabled: Bool {
        ActivityAuthorizationInfo().areActivitiesEnabled
    }

    /// Inicia la actividad. Termina antes cualquier actividad antigua que hubiera quedado viva.
    func start(workoutName: String, startedAt: Date, state: WorkoutActivityAttributes.ContentState) {
        guard isEnabled else { return }
        endAll()
        let attributes = WorkoutActivityAttributes(
            workoutName: workoutName,
            startedAt: startedAt,
            accentHex: AppSettings.shared.accent.hexString
        )
        let content = LiveActivityService.content(for: state)
        do {
            activity = try Activity<WorkoutActivityAttributes>.request(attributes: attributes, content: content, pushType: nil)
            lastState = state
        } catch {
            activity = nil
            lastState = nil
        }
    }

    /// Tras reabrir la app con un entrenamiento en curso: reutiliza la actividad existente o crea una nueva.
    func resume(workoutName: String, startedAt: Date, state: WorkoutActivityAttributes.ContentState) {
        guard isEnabled else { return }
        let existing: [Activity<WorkoutActivityAttributes>] = Activity<WorkoutActivityAttributes>.activities
        let match: Activity<WorkoutActivityAttributes>? = existing.first { candidate in
            abs(candidate.attributes.startedAt.timeIntervalSince(startedAt)) < 1
        }
        if let match {
            activity = match
            lastState = nil
            update(state: state)
        } else {
            start(workoutName: workoutName, startedAt: startedAt, state: state)
        }
    }

    func update(state: WorkoutActivityAttributes.ContentState) {
        guard let activity else { return }
        if let lastState, lastState == state { return }
        lastState = state
        let content = LiveActivityService.content(for: state)
        enqueue {
            await activity.update(content)
        }
    }

    func end() {
        activity = nil
        lastState = nil
        endAll()
    }

    // MARK: Interno

    private func endAll() {
        let existing: [Activity<WorkoutActivityAttributes>] = Activity<WorkoutActivityAttributes>.activities
        guard !existing.isEmpty else { return }
        enqueue {
            for item in existing {
                await item.end(nil, dismissalPolicy: .immediate)
            }
        }
    }

    private func enqueue(_ operation: @escaping () async -> Void) {
        let previous: Task<Void, Never>? = pipeline
        pipeline = Task {
            await previous?.value
            await operation()
        }
    }

    /// Mientras hay descanso, la actividad caduca al terminar la cuenta atrás: así el sistema la
    /// vuelve a dibujar (con `isStale`) aunque la app esté suspendida y no pueda actualizarla.
    private static func content(
        for state: WorkoutActivityAttributes.ContentState
    ) -> ActivityContent<WorkoutActivityAttributes.ContentState> {
        var staleDate: Date?
        if let restEndsAt = state.restEndsAt, restEndsAt > Date() {
            staleDate = restEndsAt
        }
        return ActivityContent(state: state, staleDate: staleDate)
    }
}
