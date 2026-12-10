import Foundation
import SwiftData
import OverloadKit

/// Generador congruencial lineal: los datos de demostración son siempre los mismos.
struct DemoRandom {
    private var state: UInt64

    init(seed: UInt64) {
        self.state = seed
    }

    /// Valor uniforme en 0..<1.
    mutating func unit() -> Double {
        state = state &* 6364136223846793005 &+ 1442695040888963407
        let bits: UInt64 = (state >> 33) % 1_000_000
        return Double(bits) / 1_000_000
    }

    /// Entero uniforme en el rango cerrado.
    mutating func int(_ range: ClosedRange<Int>) -> Int {
        let span: Int = range.upperBound - range.lowerBound + 1
        let offset: Int = min(span - 1, Int(unit() * Double(span)))
        return range.lowerBound + offset
    }

    mutating func chance(_ probability: Double) -> Bool {
        unit() < probability
    }
}

/// Estado de progresión de un ejercicio durante la generación.
struct DemoExerciseState {
    var weight: Double
    /// 0 = parte baja del rango, 1 = mitad, 2 = parte alta. Tras 2 se sube el peso.
    var stage: Int
}

/// Datos de demostración, claramente marcados (`WorkoutSession.isDemo`), para explorar la app.
@MainActor
enum DemoDataSeeder {
    /// Marca de las mediciones corporales generadas.
    static let measurementNote = "Demo"
    /// Peso corporal de referencia del atleta de demostración (kg).
    private static let demoBodyweight: Double = 78
    private static let historyDays: Int = 70

    private enum Keys {
        static let programID = "demo.programID"
        static let challengeID = "demo.challengeID"
        static let setTrackingStart = "demo.setTrackingStart"
    }

    /// Cargas iniciales plausibles (kg, tal y como se anotan: por mancuerna en ejercicios con mancuernas).
    private static let startingLoads: [String: Double] = [
        "barbell_bench_press": 70, "incline_dumbbell_press": 24, "dumbbell_shoulder_press": 20,
        "dumbbell_lateral_raise": 8, "cable_fly": 15, "triceps_pushdown": 25,
        "overhead_cable_triceps_extension": 20, "back_squat": 90, "romanian_deadlift": 80,
        "leg_press": 160, "lying_leg_curl": 35, "leg_extension": 45, "standing_calf_raise": 60,
        "cable_crunch": 35, "lat_pulldown": 55, "barbell_row": 60, "seated_cable_row": 55,
        "straight_arm_pulldown": 25, "reverse_pec_deck": 30, "barbell_curl": 30,
        "incline_dumbbell_curl": 10, "incline_barbell_press": 55, "chest_supported_row": 50,
        "machine_chest_press": 60, "pull_up": 0, "cable_lateral_raise": 5, "skull_crusher": 25,
        "close_grip_bench_press": 55, "hammer_curl": 14, "wrist_curl": 20, "hack_squat": 80,
        "hip_thrust": 90, "bulgarian_split_squat": 16, "seated_leg_curl": 40,
        "hip_adduction_machine": 50, "seated_calf_raise": 40, "hanging_leg_raise": 0,
        "overhead_press": 40, "front_squat": 70, "dumbbell_curl": 12, "face_pull": 20,
        "back_extension": 0
    ]

    /// Levantamientos principales para los que se guardan récords.
    private static let recordLifts: Set<String> = [
        "barbell_bench_press", "back_squat", "romanian_deadlift", "lat_pulldown", "barbell_row",
        "incline_barbell_press", "hack_squat", "hip_thrust", "barbell_curl", "close_grip_bench_press"
    ]

    // MARK: Carga

    static func seed(context: ModelContext) {
        let repository = WorkoutRepository(context: context)
        // No se duplican: si ya hay datos de demostración no se hace nada.
        if repository.allSessions().contains(where: { $0.isDemo }) { return }
        ExerciseLibrary.shared.reload(from: context)

        let calendar: Calendar = Calendar.current
        let today: Date = calendar.startOfDay(for: Date())
        guard let firstDay = calendar.date(byAdding: .day, value: -historyDays, to: today) else { return }

        let program: Program = demoProgram(repository: repository, context: context, startDate: firstDay)
        if AppSettings.shared.trackingStart == nil {
            AppSettings.shared.trackingStart = firstDay
            UserDefaults.standard.set(true, forKey: Keys.setTrackingStart)
        }

        generateSessions(program: program, firstDay: firstDay, today: today, calendar: calendar, context: context)
        generateMeasurements(today: today, calendar: calendar, context: context)
        generateChallenge(today: today, calendar: calendar, context: context)

        try? context.save()
        ExerciseLibrary.shared.reload(from: context)
        ServiceHub.shared.refreshWidgets(context: context)
    }

    /// Usa el programa activo si existe; si no hay ninguno, activa la rutina de seis días.
    private static func demoProgram(repository: WorkoutRepository, context: ModelContext, startDate: Date) -> Program {
        let existing: [Program] = repository.programs()
        if let active = existing.first(where: { $0.isActive }) { return active }
        if let first = existing.first { return first }
        let program: Program = Program.make(from: RoutineTemplates.sixDay)
        // Diez semanas de historial dentro de un bloque de doce, para que el programa siga en curso.
        program.weeks = 12
        program.deloadWeeks = [12]
        program.startDate = startDate
        program.isActive = true
        context.insert(program)
        UserDefaults.standard.set(program.id.uuidString, forKey: Keys.programID)
        return program
    }

    // MARK: Sesiones

    private static func generateSessions(program: Program, firstDay: Date, today: Date, calendar: Calendar,
                                         context: ModelContext) {
        var random = DemoRandom(seed: 20_240_611)
        var states: [String: DemoExerciseState] = [:]
        var history: [String: [ExerciseSessionRecord]] = [:]
        var pastSessions: [SessionRecord] = []

        // De hace `historyDays` días hasta ayer; nunca se crea una sesión para hoy.
        for offset in 0..<historyDays {
            guard let date = calendar.date(byAdding: .day, value: offset, to: firstDay), date < today else { continue }
            let weekday: Int = calendar.component(.weekday, from: date)
            guard let day = program.day(forWeekday: weekday) else { continue }
            // Se omite ~10 % de los días, salvo el primero y la última semana (para que haya racha).
            let daysAgo: Int = historyDays - offset
            let skipRoll: Bool = random.chance(0.10)
            if skipRoll && offset > 0 && daysAgo > 8 { continue }

            let session: WorkoutSession = makeSession(
                day: day, program: program, date: date, calendar: calendar,
                random: &random, states: &states, context: context
            )
            let record: SessionRecord = sessionRecord(for: session)
            insertRecords(session: session, record: record, history: history, pastSessions: pastSessions, context: context)
            for exercise in record.exercises {
                history[exercise.exerciseID, default: []].append(exercise)
            }
            pastSessions.append(record)
        }
    }

    private static func makeSession(day: RoutineDay, program: Program, date: Date, calendar: Calendar,
                                    random: inout DemoRandom, states: inout [String: DemoExerciseState],
                                    context: ModelContext) -> WorkoutSession {
        let startMinutes: Int = 18 * 60 + random.int(0...90)
        let start: Date = calendar.date(byAdding: .minute, value: startMinutes, to: date) ?? date
        let durationMinutes: Int = random.int(55...90)
        let duration: TimeInterval = Double(durationMinutes) * 60

        let session = WorkoutSession(name: day.name, startedAt: start)
        session.endedAt = start.addingTimeInterval(duration)
        session.isDemo = true
        session.isPartial = false
        session.fatigue = random.int(2...4)
        session.routineDayID = day.id
        session.programID = program.id
        context.insert(session)

        let items: [RoutineExercise] = day.sortedExercises
        let totalSets: Int = max(1, items.reduce(0) { $0 + $1.targetSets })
        let secondsPerSet: Double = duration / Double(totalSets + 1)
        var setCounter: Int = 0
        var order: Int = 0
        for item in items {
            let exercise = WorkoutExercise(exerciseID: item.exerciseID, order: order)
            exercise.restSeconds = item.restSeconds
            exercise.repMin = item.repMin
            exercise.repMax = item.repMax
            exercise.targetRIR = item.targetRIR
            exercise.supersetGroup = item.supersetGroup
            session.exercises.append(exercise)

            var state: DemoExerciseState = states[item.exerciseID] ?? initialState(for: item.exerciseID)
            let baseReps: Int = targetReps(item: item, stage: state.stage)
            for setIndex in 0..<max(1, item.targetSets) {
                setCounter += 1
                let fatigueDrop: Int = setIndex >= 2 ? 1 : 0
                let noiseRoll: Bool = random.chance(0.3)
                let noise: Int = (setIndex > 0 && noiseRoll) ? 1 : 0
                let reps: Int = max(item.repMin, baseReps - fatigueDrop - noise)
                let set = WorkoutSet(order: setIndex, type: .working, weight: state.weight, reps: reps)
                let isLast: Bool = setIndex == item.targetSets - 1
                let rirRoll: Bool = random.chance(0.35)
                let rirExtra: Double = rirRoll ? 1 : 0
                let rirBase: Double = isLast ? 1 : item.targetRIR + rirExtra
                set.rir = min(3, max(1, rirBase))
                set.isCompleted = true
                set.completedAt = start.addingTimeInterval(secondsPerSet * Double(setCounter))
                exercise.sets.append(set)
            }
            advance(&state, exerciseID: item.exerciseID, random: &random)
            states[item.exerciseID] = state
            order += 1
        }
        return session
    }

    private static func initialState(for exerciseID: String) -> DemoExerciseState {
        DemoExerciseState(weight: startingLoads[exerciseID] ?? 20, stage: 0)
    }

    /// Repeticiones objetivo de la primera serie según la fase: mínimo, mitad o máximo del rango.
    private static func targetReps(item: RoutineExercise, stage: Int) -> Int {
        let span: Int = max(0, item.repMax - item.repMin)
        switch stage {
        case 0: return item.repMin
        case 1: return item.repMin + span / 2
        default: return item.repMax
        }
    }

    /// Doble progresión: se suben repeticiones y, al llegar arriba del rango, se sube el peso (cada 2–3 sesiones).
    private static func advance(_ state: inout DemoExerciseState, exerciseID: String, random: inout DemoRandom) {
        // Estancamiento ocasional: se repite la fase.
        if random.chance(0.12) { return }
        if state.stage >= 2 {
            if state.weight > 0 {
                state.weight += increment(for: state.weight)
                state.stage = random.chance(0.5) ? 0 : 1
            }
            // Peso corporal sin lastre: se mantiene en la parte alta del rango.
        } else {
            state.stage += 1
        }
    }

    private static func increment(for weight: Double) -> Double {
        if weight >= 100 { return 5 }
        if weight >= 15 { return 2.5 }
        return 1
    }

    /// Registro de la sesión construido a partir de los modelos recién creados (ordenados).
    private static func sessionRecord(for session: WorkoutSession) -> SessionRecord {
        var exercises: [ExerciseSessionRecord] = []
        for exercise in session.sortedExercises {
            let sets: [SetRecord] = exercise.sortedSets.map { $0.record }
            exercises.append(ExerciseSessionRecord(exerciseID: exercise.exerciseID, date: session.startedAt,
                                                   sets: sets, fatigue: session.fatigue))
        }
        return SessionRecord(id: session.id, name: session.name, date: session.startedAt,
                             durationSeconds: session.duration, exercises: exercises, isPartial: false)
    }

    // MARK: Récords

    /// Detecta récords con el mismo motor que un entrenamiento real, usando el historial generado hasta ahora.
    private static func insertRecords(session: WorkoutSession, record: SessionRecord,
                                      history: [String: [ExerciseSessionRecord]], pastSessions: [SessionRecord],
                                      context: ModelContext) {
        for exercise in record.exercises where recordLifts.contains(exercise.exerciseID) {
            guard let definition = ExerciseLibrary.shared.exercise(id: exercise.exerciseID) else { continue }
            let previous: [ExerciseSessionRecord] = history[exercise.exerciseID] ?? []
            let detected: [PersonalRecord] = PersonalRecordDetector.detect(
                current: exercise, history: previous, exercise: definition, bodyweight: demoBodyweight
            )
            for item in detected where item.kind == .maxWeight || item.kind == .estimatedOneRepMax {
                context.insert(PersonalRecordEntry(record: item, sessionID: session.id))
            }
        }
        let sessionRecords: [PersonalRecord] = PersonalRecordDetector.detectSessionRecords(
            current: record, history: pastSessions, bodyweight: demoBodyweight, resolve: ExerciseLibrary.resolve
        )
        for item in sessionRecords where item.kind == .totalWorkouts {
            context.insert(PersonalRecordEntry(record: item, sessionID: session.id))
        }
    }

    // MARK: Cuerpo y desafío

    private static func generateMeasurements(today: Date, calendar: Calendar, context: ModelContext) {
        var random = DemoRandom(seed: 77_001)
        let weeks: Int = historyDays / 7
        for week in 0..<weeks {
            let daysAgo: Int = historyDays - week * 7 - 1
            guard let day = calendar.date(byAdding: .day, value: -daysAgo, to: today) else { continue }
            let date: Date = calendar.date(byAdding: .hour, value: 8, to: day) ?? day
            let progress: Double = Double(week) / Double(max(1, weeks - 1))
            let noise: Double = (random.unit() - 0.5) * 0.4
            let weight: Double = ((demoBodyweight + 1.8 * progress + noise) * 10).rounded() / 10
            let measurement = BodyMeasurement(date: date)
            measurement.weight = weight
            measurement.notes = measurementNote
            if week == 1 || week == weeks - 2 {
                measurement.source = "inbody"
                measurement.bodyFat = week == 1 ? 16.8 : 16.1
                measurement.muscleMass = week == 1 ? 36.2 : 36.9
            } else {
                measurement.source = "scale"
            }
            context.insert(measurement)
        }
    }

    private static func generateChallenge(today: Date, calendar: Calendar, context: ModelContext) {
        guard let start = calendar.date(byAdding: .day, value: -23, to: today) else { return }
        let end: Date? = calendar.date(byAdding: .day, value: 60, to: start)
        let challenge = Challenge(title: String(localized: "60 días de constancia"), kind: .consistencyDays,
                                  target: 60, startDate: start, endDate: end)
        context.insert(challenge)
        UserDefaults.standard.set(challenge.id.uuidString, forKey: Keys.challengeID)
    }

    // MARK: Eliminación

    static func removeDemoData(context: ModelContext) {
        let repository = WorkoutRepository(context: context)
        let demoSessions: [WorkoutSession] = repository.allSessions().filter { $0.isDemo }
        let demoIDs: Set<UUID> = Set(demoSessions.map { $0.id })

        for entry in repository.personalRecords() {
            if let sessionID = entry.sessionID, demoIDs.contains(sessionID) {
                context.delete(entry)
            }
        }
        let posts: [SocialPost] = (try? context.fetch(FetchDescriptor<SocialPost>())) ?? []
        for post in posts {
            if let sessionID = post.sessionID, demoIDs.contains(sessionID) {
                context.delete(post)
            }
        }
        for session in demoSessions {
            context.delete(session)
        }
        for measurement in repository.measurements() where measurement.notes == measurementNote {
            context.delete(measurement)
        }
        removeMarkedChallenge(repository: repository, context: context)
        removeMarkedProgram(repository: repository, context: context)
        try? context.save()

        restoreTrackingStart(repository: repository)
        clearMarkers()
        ExerciseLibrary.shared.reload(from: context)
        ServiceHub.shared.refreshWidgets(context: context)
    }

    private static func removeMarkedChallenge(repository: WorkoutRepository, context: ModelContext) {
        guard let stored = UserDefaults.standard.string(forKey: Keys.challengeID) else { return }
        for challenge in repository.challenges() where challenge.id.uuidString == stored {
            context.delete(challenge)
        }
    }

    /// El programa de demostración solo se elimina si lo creó el generador y no tiene sesiones reales.
    private static func removeMarkedProgram(repository: WorkoutRepository, context: ModelContext) {
        guard let stored = UserDefaults.standard.string(forKey: Keys.programID) else { return }
        let realSessions: [WorkoutSession] = repository.allSessions().filter { !$0.isDemo }
        for program in repository.programs() where program.id.uuidString == stored {
            let isUsed: Bool = realSessions.contains { $0.programID == program.id }
            if !isUsed {
                context.delete(program)
            }
        }
    }

    private static func restoreTrackingStart(repository: WorkoutRepository) {
        guard UserDefaults.standard.bool(forKey: Keys.setTrackingStart) else { return }
        let remaining: [Date] = repository.allSessions().filter { !$0.isDemo }.map { $0.startedAt }
        AppSettings.shared.trackingStart = remaining.min()
    }

    /// Olvida los identificadores de los datos generados (tras eliminarlos o tras un borrado total).
    static func clearMarkers() {
        let defaults: UserDefaults = UserDefaults.standard
        defaults.removeObject(forKey: Keys.programID)
        defaults.removeObject(forKey: Keys.challengeID)
        defaults.removeObject(forKey: Keys.setTrackingStart)
    }
}
