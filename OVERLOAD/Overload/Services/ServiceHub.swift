import Foundation
import SwiftData
import WidgetKit
import OverloadKit

/// Punto único de los servicios de plataforma: notificaciones, Apple Salud, Live Activity,
/// widgets y Apple Watch. Observa el ciclo de vida del entrenamiento y los mantiene al día.
@MainActor
final class ServiceHub: WorkoutObserver {
    static let shared = ServiceHub()

    let notifications = NotificationService()
    let health = HealthKitService()
    let liveActivity = LiveActivityService()
    let connectivity = PhoneConnectivityService()

    private var context: ModelContext?
    private weak var workout: WorkoutManager?
    private var didStart = false
    /// Fin de descanso para el que ya hay una notificación programada.
    private var scheduledRestEnd: Date?
    private var lastWatchState: WatchWorkoutState?
    /// Sesiones cuyo guardado en Salud está en curso (evita duplicados por llamadas repetidas).
    private var healthSavesInFlight: Set<UUID> = []

    private init() {}

    // MARK: Arranque

    func start(context: ModelContext, workout: WorkoutManager) {
        self.context = context
        self.workout = workout
        guard !didStart else { return }
        didStart = true

        workout.addObserver(self)
        connectivity.onCommand = { [weak self] command in
            self?.handle(command)
        }
        connectivity.activate()

        if let session = workout.session {
            // Entrenamiento recuperado tras cerrar la app: se reconectan los servicios.
            let state = ServiceHub.activityState(for: session, rest: workout.rest)
            liveActivity.resume(workoutName: session.name, startedAt: session.startedAt, state: state)
            syncRestNotification(session: session, rest: workout.rest)
            sendWatchState(ServiceHub.watchState(for: session, rest: workout.rest), force: true)
        } else {
            liveActivity.end()
            notifications.cancelRestEnd()
            sendWatchState(.idle, force: true)
        }
        refreshWidgets(context: context)
    }

    func appDidBecomeActive(context: ModelContext) {
        self.context = context
        notifications.clearDeliveredRestEnd()
        refreshWidgets(context: context)
        pushCurrentWatchState(force: false)
    }

    func refreshWidgets(context: ModelContext) {
        let snapshot: WidgetSnapshot = WidgetSnapshotBuilder.build(context: context)
        SharedStore.save(snapshot)
        WidgetCenter.shared.reloadAllTimelines()
    }

    // MARK: WorkoutObserver

    func workoutDidStart(_ session: WorkoutSession) {
        let state = ServiceHub.activityState(for: session, rest: RestTimerState())
        liveActivity.start(workoutName: session.name, startedAt: session.startedAt, state: state)
        sendWatchState(ServiceHub.watchState(for: session, rest: RestTimerState()), force: true)
        if AppSettings.shared.healthKitEnabled {
            // La hora de inicio ya queda guardada en la sesión; aquí solo se asegura el permiso
            // para que el guardado al terminar no falle en silencio.
            let health = self.health
            Task {
                _ = await health.requestAuthorization()
            }
        }
    }

    func workoutDidChange(_ session: WorkoutSession, rest: RestTimerState) {
        liveActivity.update(state: ServiceHub.activityState(for: session, rest: rest))
        syncRestNotification(session: session, rest: rest)
        sendWatchState(ServiceHub.watchState(for: session, rest: rest), force: false)
    }

    func workoutDidFinish(_ session: WorkoutSession, summary: WorkoutSummary) {
        liveActivity.end()
        cancelRestNotification()
        sendWatchState(.idle, force: true)
        saveToHealthIfNeeded(session)
        if let context {
            refreshWidgets(context: context)
        }
    }

    func workoutDidDiscard() {
        liveActivity.end()
        cancelRestNotification()
        sendWatchState(.idle, force: true)
    }

    // MARK: Notificación de descanso

    private func syncRestNotification(session: WorkoutSession, rest: RestTimerState) {
        guard AppSettings.shared.restNotifications, let endsAt = rest.endsAt, endsAt > Date() else {
            cancelRestNotification()
            return
        }
        if let scheduledRestEnd, abs(scheduledRestEnd.timeIntervalSince(endsAt)) < 0.5 { return }
        scheduledRestEnd = endsAt
        notifications.scheduleRestEnd(at: endsAt, exerciseName: restExerciseName(in: session))
    }

    private func cancelRestNotification() {
        guard scheduledRestEnd != nil else { return }
        scheduledRestEnd = nil
        notifications.cancelRestEnd()
    }

    /// Ejercicio que toca al acabar el descanso: el siguiente con series pendientes.
    private func restExerciseName(in session: WorkoutSession) -> String {
        if let pending = ServiceHub.currentExercise(in: session) {
            return pending.displayName
        }
        if let restID = workout?.restExerciseID, let exercise = session.exercises.first(where: { $0.id == restID }) {
            return exercise.displayName
        }
        return ""
    }

    // MARK: Apple Salud

    /// Guarda el entrenamiento en Salud una sola vez: si la sesión ya tiene `healthKitUUID`, no hace nada.
    private func saveToHealthIfNeeded(_ session: WorkoutSession) {
        guard AppSettings.shared.healthKitEnabled, health.isAvailable else { return }
        guard session.healthKitUUID == nil, !session.isDemo, let end = session.endedAt else { return }
        let sessionID: UUID = session.id
        guard !healthSavesInFlight.contains(sessionID) else { return }
        healthSavesInFlight.insert(sessionID)
        let start: Date = session.startedAt
        let name: String = session.name
        let health = self.health
        Task { [weak self] in
            let identifier: UUID? = await health.saveStrengthWorkout(
                start: start, end: end, name: name, externalID: sessionID.uuidString
            )
            self?.finishHealthSave(sessionID: sessionID, identifier: identifier)
        }
    }

    private func finishHealthSave(sessionID: UUID, identifier: UUID?) {
        healthSavesInFlight.remove(sessionID)
        guard let identifier, let context else { return }
        // Se vuelve a buscar la sesión por si se borró mientras se guardaba.
        guard let stored = WorkoutRepository(context: context).session(id: sessionID) else { return }
        stored.healthKitUUID = identifier.uuidString
        try? context.save()
    }

    // MARK: Apple Watch

    private func handle(_ command: WatchCommand) {
        guard let workout else { return }
        switch command {
        case .requestState:
            pushCurrentWatchState(force: true)
        case .completeSet(let setID, let weightKg, let reps):
            guard let session = workout.session else {
                pushCurrentWatchState(force: true)
                return
            }
            let allSets: [WorkoutSet] = session.exercises.flatMap { $0.sets }
            guard let set = allSets.first(where: { $0.id == setID }) else {
                pushCurrentWatchState(force: true)
                return
            }
            set.weight = max(0, weightKg)
            set.reps = max(0, reps)
            if set.isCompleted {
                workout.commitEdits()
            } else {
                workout.toggleSet(set)
            }
        case .skipRest:
            guard workout.session != nil else { return }
            workout.skipRest()
        case .finishWorkout:
            guard workout.session != nil else {
                pushCurrentWatchState(force: true)
                return
            }
            workout.finish()
        }
    }

    private func pushCurrentWatchState(force: Bool) {
        if let workout, let session = workout.session {
            sendWatchState(ServiceHub.watchState(for: session, rest: workout.rest), force: force)
        } else {
            sendWatchState(.idle, force: force)
        }
    }

    private func sendWatchState(_ state: WatchWorkoutState, force: Bool) {
        if !force, let lastWatchState, lastWatchState == state { return }
        lastWatchState = state
        connectivity.send(state: state)
    }

    // MARK: Conversión de estado

    /// Ejercicio actual: el primero que aún tiene alguna serie sin completar.
    private static func currentExercise(in session: WorkoutSession) -> WorkoutExercise? {
        session.sortedExercises.first { exercise in
            exercise.sets.contains { !$0.isCompleted }
        }
    }

    private static func activityState(for session: WorkoutSession, rest: RestTimerState) -> WorkoutActivityAttributes.ContentState {
        let ordered: [WorkoutExercise] = session.sortedExercises
        let exercise: WorkoutExercise? = currentExercise(in: session) ?? ordered.last
        var name = ""
        var setIndex = 0
        var setCount = 0
        if let exercise {
            let sets: [WorkoutSet] = exercise.sortedSets
            name = exercise.displayName
            setCount = sets.count
            if let firstPending = sets.firstIndex(where: { !$0.isCompleted }) {
                setIndex = firstPending + 1
            } else {
                setIndex = sets.count
            }
        }
        return WorkoutActivityAttributes.ContentState(
            exerciseName: name,
            setIndex: setIndex,
            setCount: setCount,
            restEndsAt: rest.endsAt,
            restTotalSeconds: rest.totalSeconds,
            completedSets: session.completedSetCount
        )
    }

    private static func watchState(for session: WorkoutSession, rest: RestTimerState) -> WatchWorkoutState {
        var exercises: [WatchWorkoutState.ExerciseItem] = []
        for exercise in session.sortedExercises {
            let sets: [WatchWorkoutState.SetItem] = exercise.sortedSets.map { set in
                WatchWorkoutState.SetItem(id: set.id, weightKg: set.weight, reps: set.reps, isCompleted: set.isCompleted, previous: nil)
            }
            exercises.append(WatchWorkoutState.ExerciseItem(id: exercise.id, name: exercise.displayName, sets: sets))
        }
        return WatchWorkoutState(
            isActive: true,
            workoutName: session.name,
            startedAt: session.startedAt,
            exercises: exercises,
            restEndsAt: rest.endsAt,
            unit: AppSettings.shared.unit
        )
    }
}
