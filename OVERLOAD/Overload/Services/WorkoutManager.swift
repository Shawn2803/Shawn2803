import Foundation
import SwiftData
import Observation
import OverloadKit

/// Resumen de una sesión finalizada (para la pantalla final, tarjetas y comunidad).
struct WorkoutSummary: Identifiable, Hashable {
    var id: UUID
    var name: String
    var date: Date
    var durationSeconds: Double
    var volumeKg: Double
    var effectiveSets: Int
    var totalReps: Int
    var exerciseCount: Int
    var records: [PersonalRecord]
    var muscles: [MuscleGroup]
    var isPartial: Bool
}

/// Servicios que reaccionan al ciclo de vida del entrenamiento (Live Activity, notificaciones, Salud, widgets, Watch).
@MainActor
protocol WorkoutObserver: AnyObject {
    func workoutDidStart(_ session: WorkoutSession)
    /// Se llama tras cualquier cambio: serie completada, descanso iniciado o detenido, ejercicio añadido…
    func workoutDidChange(_ session: WorkoutSession, rest: RestTimerState)
    func workoutDidFinish(_ session: WorkoutSession, summary: WorkoutSummary)
    func workoutDidDiscard()
}

/// Motor del entrenamiento en curso. Guarda en disco tras cada cambio para no perder datos.
@MainActor
@Observable
final class WorkoutManager {
    private(set) var session: WorkoutSession?
    private(set) var rest = RestTimerState()
    /// Ejercicio al que pertenece el descanso en curso.
    private(set) var restExerciseID: UUID?
    /// Resumen de la última sesión finalizada, para mostrar la pantalla de celebración.
    var lastSummary: WorkoutSummary?
    /// Controla la presentación a pantalla completa del registro.
    var isPresentingWorkout = false

    @ObservationIgnored private var context: ModelContext?
    @ObservationIgnored private var observers: [WorkoutObserver] = []
    @ObservationIgnored private var restTask: Task<Void, Never>?
    @ObservationIgnored private var previousCache: [String: [SetRecord]] = [:]
    @ObservationIgnored private var suggestionCache: [String: ProgressionSuggestion] = [:]

    init() {}

    var isActive: Bool { session != nil }

    private var repository: WorkoutRepository? {
        context.map { WorkoutRepository(context: $0) }
    }

    func configure(context: ModelContext) {
        self.context = context
        ExerciseLibrary.shared.reload(from: context)
        resumeIfNeeded()
    }

    func addObserver(_ observer: WorkoutObserver) {
        if !observers.contains(where: { $0 === observer }) {
            observers.append(observer)
        }
    }

    // MARK: Inicio

    /// Recupera una sesión que quedó abierta (p. ej. si la app se cerró a mitad del entrenamiento).
    func resumeIfNeeded() {
        guard session == nil, let active = repository?.activeSession() else { return }
        session = active
        notifyChange()
    }

    /// Inicia el entrenamiento de un día de rutina, precargando el rendimiento anterior.
    func start(day: RoutineDay) {
        guard session == nil, let context, let repository else {
            isPresentingWorkout = session != nil
            return
        }
        let new = WorkoutSession(name: day.name)
        new.routineDayID = day.id
        new.programID = day.program?.id
        context.insert(new)
        let deload = day.program?.isDeloadWeek() ?? false
        var index = 0
        for item in day.sortedExercises {
            let exercise = WorkoutExercise(exerciseID: item.exerciseID, order: index)
            exercise.restSeconds = item.restSeconds
            exercise.repMin = item.repMin
            exercise.repMax = item.repMax
            exercise.targetRIR = item.targetRIR
            exercise.supersetGroup = item.supersetGroup
            exercise.notes = item.notes
            new.exercises.append(exercise)
            let previous = repository.previousSets(for: item.exerciseID)
            let setCount = deload ? max(1, item.targetSets - 1) : item.targetSets
            for setIndex in 0..<setCount {
                let reference = setIndex < previous.count ? previous[setIndex] : previous.last
                let set = WorkoutSet(order: setIndex, type: .working,
                                     weight: reference?.weight ?? 0,
                                     reps: reference?.reps ?? item.repMin)
                exercise.sets.append(set)
            }
            index += 1
        }
        begin(new)
    }

    func startEmpty(name: String) {
        guard session == nil, let context else {
            isPresentingWorkout = session != nil
            return
        }
        let new = WorkoutSession(name: name)
        context.insert(new)
        begin(new)
    }

    private func begin(_ new: WorkoutSession) {
        session = new
        previousCache = [:]
        suggestionCache = [:]
        if AppSettings.shared.trackingStart == nil {
            AppSettings.shared.trackingStart = new.startedAt
        }
        save()
        isPresentingWorkout = true
        Haptics.impact()
        for observer in observers { observer.workoutDidStart(new) }
        notifyChange()
    }

    // MARK: Edición

    @discardableResult
    func addExercise(id exerciseID: String) -> WorkoutExercise? {
        guard let session, let repository else { return nil }
        let settings = repository.settings(for: exerciseID)
        let exercise = WorkoutExercise(exerciseID: exerciseID, order: (session.exercises.map { $0.order }.max() ?? -1) + 1)
        exercise.restSeconds = settings.restSeconds
        exercise.repMin = settings.repMin
        exercise.repMax = settings.repMax
        exercise.targetRIR = settings.targetRIR
        session.exercises.append(exercise)
        let previous = repository.previousSets(for: exerciseID, excluding: session.id)
        let count = max(3, min(previous.count, 6))
        for index in 0..<count {
            let reference = index < previous.count ? previous[index] : previous.last
            exercise.sets.append(WorkoutSet(order: index, type: .working,
                                            weight: reference?.weight ?? 0,
                                            reps: reference?.reps ?? settings.repMin))
        }
        save()
        notifyChange()
        return exercise
    }

    func removeExercise(_ exercise: WorkoutExercise) {
        guard let session, let context else { return }
        session.exercises.removeAll { $0.id == exercise.id }
        context.delete(exercise)
        var index = 0
        for item in session.sortedExercises {
            item.order = index
            index += 1
        }
        save()
        notifyChange()
    }

    func moveExercise(_ exercise: WorkoutExercise, by offset: Int) {
        guard let session else { return }
        var ordered = session.sortedExercises
        guard let from = ordered.firstIndex(where: { $0.id == exercise.id }) else { return }
        let to = max(0, min(ordered.count - 1, from + offset))
        guard to != from else { return }
        let item = ordered.remove(at: from)
        ordered.insert(item, at: to)
        var index = 0
        for entry in ordered {
            entry.order = index
            index += 1
        }
        save()
        notifyChange()
    }

    @discardableResult
    func addSet(to exercise: WorkoutExercise, type: SetType = .working) -> WorkoutSet {
        let last = exercise.sortedSets.last
        let set = WorkoutSet(order: (last?.order ?? -1) + 1, type: type,
                             weight: last?.weight ?? 0, reps: last?.reps ?? exercise.repMin)
        exercise.sets.append(set)
        save()
        notifyChange()
        return set
    }

    func removeSet(_ set: WorkoutSet) {
        guard let context, let exercise = set.exercise else { return }
        exercise.sets.removeAll { $0.id == set.id }
        context.delete(set)
        var index = 0
        for item in exercise.sortedSets {
            item.order = index
            index += 1
        }
        save()
        notifyChange()
    }

    /// Marca o desmarca una serie con un solo toque. Al completarla inicia el descanso.
    func toggleSet(_ set: WorkoutSet) {
        set.isCompleted.toggle()
        if set.isCompleted {
            set.completedAt = Date()
            Haptics.success()
            if AppSettings.shared.autoStartRest, let exercise = set.exercise, !skipsRestInSuperset(set, in: exercise) {
                startRest(seconds: Double(exercise.restSeconds), exerciseID: exercise.id)
            }
        } else {
            set.completedAt = nil
        }
        save()
        notifyChange()
    }

    /// En una superserie solo se descansa tras el último ejercicio del grupo: devuelve `true` si este no es el último.
    private func skipsRestInSuperset(_ set: WorkoutSet, in exercise: WorkoutExercise) -> Bool {
        guard let group = exercise.supersetGroup, let session else { return false }
        let members = session.sortedExercises.filter { $0.supersetGroup == group }
        guard let last = members.last else { return false }
        return last.id != exercise.id
    }

    /// Guarda los cambios hechos directamente sobre una serie o ejercicio (peso, repeticiones, RIR, notas…).
    func commitEdits() {
        save()
        notifyChange()
    }

    // MARK: Descanso

    func startRest(seconds: Double, exerciseID: UUID?) {
        rest.start(seconds: seconds, now: Date())
        restExerciseID = exerciseID
        scheduleRestEnd()
        notifyChange()
    }

    func adjustRest(by delta: Double) {
        rest.adjust(by: delta, now: Date())
        scheduleRestEnd()
        notifyChange()
    }

    func skipRest() {
        rest.stop()
        restExerciseID = nil
        restTask?.cancel()
        notifyChange()
    }

    private func scheduleRestEnd() {
        restTask?.cancel()
        guard let endsAt = rest.endsAt else { return }
        let interval = max(0, endsAt.timeIntervalSinceNow)
        restTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: UInt64(interval * 1_000_000_000))
            guard !Task.isCancelled else { return }
            self?.restDidFinish(expected: endsAt)
        }
    }

    private func restDidFinish(expected: Date) {
        guard rest.endsAt == expected else { return }
        rest.stop()
        restExerciseID = nil
        Haptics.restFinished()
        notifyChange()
    }

    // MARK: Historial y sugerencias

    /// Series de trabajo de la sesión anterior de este ejercicio ("Anterior" en la tabla).
    func previousSets(for exerciseID: String) -> [SetRecord] {
        if let cached = previousCache[exerciseID] { return cached }
        let value = repository?.previousSets(for: exerciseID, excluding: session?.id) ?? []
        previousCache[exerciseID] = value
        return value
    }

    /// Sugerencia de sobrecarga progresiva, opcional y justificada.
    func suggestion(for exercise: WorkoutExercise) -> ProgressionSuggestion? {
        if let cached = suggestionCache[exercise.exerciseID] { return cached }
        guard let repository else { return nil }
        let settings = repository.settings(for: exercise.exerciseID)
        let config = ProgressionConfig(
            repMin: exercise.repMin, repMax: exercise.repMax, targetRIR: exercise.targetRIR,
            increment: settings.increment, targetSets: max(1, exercise.sets.count)
        )
        let history = repository.history(for: exercise.exerciseID, excluding: session?.id)
        let value = ProgressionEngine.suggest(
            history: history, config: config,
            weeklyFrequency: repository.weeklyFrequency(for: exercise.exerciseID)
        )
        suggestionCache[exercise.exerciseID] = value
        return value
    }

    /// Aplica la sugerencia a las series aún no completadas. Solo se ejecuta si el usuario lo pide.
    func apply(_ suggestion: ProgressionSuggestion, to exercise: WorkoutExercise) {
        let pending = exercise.sortedSets.filter { !$0.isCompleted && !$0.type.isPreparatory }
        var index = 0
        for target in suggestion.targets {
            if index < pending.count {
                pending[index].weight = target.weight
                pending[index].reps = target.reps
            } else {
                let set = WorkoutSet(order: (exercise.sets.map { $0.order }.max() ?? -1) + 1,
                                     type: .working, weight: target.weight, reps: target.reps)
                exercise.sets.append(set)
            }
            index += 1
        }
        Haptics.impact()
        save()
        notifyChange()
    }

    // MARK: Fin

    /// Finaliza la sesión: descarta series sin completar, detecta récords y avisa a los servicios.
    @discardableResult
    func finish(fatigue: Int? = nil, notes: String? = nil) -> WorkoutSummary? {
        guard let session, let context, let repository else { return nil }
        skipRest()

        var planned = 0
        for exercise in session.exercises {
            planned += exercise.sets.count
            for set in exercise.sets where !set.isCompleted {
                context.delete(set)
            }
            exercise.sets.removeAll { !$0.isCompleted }
        }
        for exercise in session.exercises where exercise.sets.isEmpty {
            context.delete(exercise)
        }
        session.exercises.removeAll { $0.sets.isEmpty }

        guard !session.exercises.isEmpty else {
            discard()
            return nil
        }

        let done = session.completedSetCount
        session.endedAt = Date()
        session.fatigue = fatigue
        if let notes { session.notes = notes }
        session.isPartial = planned > 0 && Double(done) / Double(planned) < 0.6

        let bodyweight = repository.latestBodyweight()
        let record = session.record
        let previousSessions = repository.records().filter { $0.id != session.id }
        var records: [PersonalRecord] = []
        for exercise in session.sortedExercises {
            guard let definition = exercise.definition else { continue }
            let history = repository.history(for: exercise.exerciseID, excluding: session.id)
            records += PersonalRecordDetector.detect(current: exercise.record, history: history,
                                                     exercise: definition, bodyweight: bodyweight)
        }
        records += PersonalRecordDetector.detectSessionRecords(current: record, history: previousSessions,
                                                               bodyweight: bodyweight, resolve: ExerciseLibrary.resolve)
        for item in records {
            context.insert(PersonalRecordEntry(record: item, sessionID: session.id))
        }

        let summary = WorkoutManager.makeSummary(session: session, records: records, bodyweight: bodyweight)
        save()

        self.session = nil
        previousCache = [:]
        suggestionCache = [:]
        lastSummary = summary
        isPresentingWorkout = false
        Haptics.celebrate()
        for observer in observers { observer.workoutDidFinish(session, summary: summary) }
        return summary
    }

    func discard() {
        guard let session, let context else { return }
        skipRest()
        context.delete(session)
        save()
        self.session = nil
        previousCache = [:]
        suggestionCache = [:]
        isPresentingWorkout = false
        for observer in observers { observer.workoutDidDiscard() }
    }

    static func makeSummary(session: WorkoutSession, records: [PersonalRecord], bodyweight: Double?) -> WorkoutSummary {
        let record = session.record
        let counts = VolumeCalculator.muscleSets(in: [record], resolve: ExerciseLibrary.resolve)
        let muscles = counts
            .filter { $0.value.direct > 0 }
            .sorted { lhs, rhs in
                if lhs.value.direct != rhs.value.direct { return lhs.value.direct > rhs.value.direct }
                return lhs.key.rawValue < rhs.key.rawValue
            }
            .map { $0.key }
        return WorkoutSummary(
            id: session.id,
            name: session.name,
            date: session.startedAt,
            durationSeconds: record.durationSeconds,
            volumeKg: VolumeCalculator.volume(of: record, bodyweight: bodyweight, resolve: ExerciseLibrary.resolve),
            effectiveSets: VolumeCalculator.effectiveSets(in: record),
            totalReps: VolumeCalculator.totalReps(in: record),
            exerciseCount: record.exercises.count,
            records: records,
            muscles: muscles,
            isPartial: session.isPartial
        )
    }

    // MARK: Interno

    private func save() {
        guard let context else { return }
        do {
            try context.save()
        } catch {
            assertionFailure("No se pudo guardar el entrenamiento: \(error)")
        }
    }

    private func notifyChange() {
        guard let session else { return }
        for observer in observers { observer.workoutDidChange(session, rest: rest) }
    }
}
