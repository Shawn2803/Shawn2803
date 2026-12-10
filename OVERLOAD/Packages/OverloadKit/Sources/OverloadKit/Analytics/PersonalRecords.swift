import Foundation

public enum PersonalRecordKind: String, CaseIterable, Codable, Sendable, Identifiable {
    case maxWeight
    case repsAtWeight
    case exerciseVolume
    case estimatedOneRepMax
    case sessionVolume
    case weeklyFrequency
    case totalWorkouts

    public var id: String { rawValue }

    public var name: L10n {
        switch self {
        case .maxWeight: return L10n("Mayor peso", "Heaviest weight")
        case .repsAtWeight: return L10n("Más repeticiones", "Most reps")
        case .exerciseVolume: return L10n("Mayor volumen en el ejercicio", "Best exercise volume")
        case .estimatedOneRepMax: return L10n("Mejor 1RM estimado", "Best estimated 1RM")
        case .sessionVolume: return L10n("Mayor volumen en una sesión", "Best session volume")
        case .weeklyFrequency: return L10n("Mejor frecuencia semanal", "Best weekly frequency")
        case .totalWorkouts: return L10n("Entrenamientos acumulados", "Total workouts")
        }
    }
}

public struct PersonalRecord: Hashable, Codable, Sendable, Identifiable {
    public var id: UUID
    public var kind: PersonalRecordKind
    /// nil para récords globales (sesión, frecuencia, acumulado).
    public var exerciseID: String?
    public var value: Double
    public var previousValue: Double?
    /// Datos de la serie que generó el récord, si aplica.
    public var weight: Double?
    public var reps: Int?
    public var date: Date

    public init(
        id: UUID = UUID(),
        kind: PersonalRecordKind,
        exerciseID: String?,
        value: Double,
        previousValue: Double?,
        weight: Double? = nil,
        reps: Int? = nil,
        date: Date
    ) {
        self.id = id
        self.kind = kind
        self.exerciseID = exerciseID
        self.value = value
        self.previousValue = previousValue
        self.weight = weight
        self.reps = reps
        self.date = date
    }

    public var improvement: Double? {
        guard let previousValue else { return nil }
        return value - previousValue
    }
}

public enum PersonalRecordDetector {
    /// Hitos de entrenamientos acumulados que se celebran como récord.
    public static let workoutMilestones = [1, 10, 25, 50, 100, 150, 200, 300, 400, 500, 750, 1000]

    /// Récords de un ejercicio comparando el registro actual con todo su historial previo.
    /// Sin historial previo no se generan récords (la primera sesión establece la línea base).
    public static func detect(
        current: ExerciseSessionRecord,
        history: [ExerciseSessionRecord],
        exercise: ExerciseDefinition,
        bodyweight: Double?
    ) -> [PersonalRecord] {
        let previous = history.filter { $0.date < current.date && !$0.workSets.isEmpty }
        let currentSets = current.workSets
        guard !previous.isEmpty, !currentSets.isEmpty else { return [] }
        let previousSets = previous.flatMap { $0.workSets }
        var records: [PersonalRecord] = []

        // Mayor peso levantado
        let previousMaxWeight = previousSets.map { $0.weight }.max() ?? 0
        var weightRecordSet: SetRecord?
        if let top = currentSets.max(by: { $0.weight < $1.weight }), top.weight > previousMaxWeight, top.weight > 0 {
            weightRecordSet = top
            records.append(PersonalRecord(
                kind: .maxWeight, exerciseID: current.exerciseID,
                value: top.weight, previousValue: previousMaxWeight,
                weight: top.weight, reps: top.reps, date: current.date
            ))
        }

        // Más repeticiones con un peso ya utilizado (el mejor de la sesión)
        var bestRepRecord: PersonalRecord?
        for set in currentSets where set.weight > 0 {
            if let w = weightRecordSet, w.weight == set.weight { continue }
            let previousAtWeight = previousSets.filter { abs($0.weight - set.weight) < 0.01 }
            guard let previousBest = previousAtWeight.map({ $0.reps }).max() else { continue }
            if set.reps > previousBest {
                let gain = set.reps - previousBest
                let currentGain = bestRepRecord.map { Int($0.value - ($0.previousValue ?? 0)) } ?? 0
                let heavier = set.weight > (bestRepRecord?.weight ?? 0)
                if bestRepRecord == nil || gain > currentGain || (gain == currentGain && heavier) {
                    bestRepRecord = PersonalRecord(
                        kind: .repsAtWeight, exerciseID: current.exerciseID,
                        value: Double(set.reps), previousValue: Double(previousBest),
                        weight: set.weight, reps: set.reps, date: current.date
                    )
                }
            }
        }
        if let bestRepRecord { records.append(bestRepRecord) }

        // Mayor volumen en el ejercicio
        let currentVolume = VolumeCalculator.volume(of: current, exercise: exercise, bodyweight: bodyweight)
        let previousBestVolume = previous
            .map { VolumeCalculator.volume(of: $0, exercise: exercise, bodyweight: bodyweight) }
            .max() ?? 0
        if currentVolume > previousBestVolume, currentVolume > 0 {
            records.append(PersonalRecord(
                kind: .exerciseVolume, exerciseID: current.exerciseID,
                value: currentVolume, previousValue: previousBestVolume, date: current.date
            ))
        }

        // Mejor 1RM estimado
        let previousBest1RM = previous.map { OneRepMax.best(in: $0) }.max() ?? 0
        let reliable = currentSets.filter { OneRepMax.isReliable(reps: $0.reps) && $0.weight > 0 }
        if let top = reliable.max(by: {
            OneRepMax.epley(weight: $0.weight, reps: $0.reps) < OneRepMax.epley(weight: $1.weight, reps: $1.reps)
        }) {
            let estimate = OneRepMax.epley(weight: top.weight, reps: top.reps)
            if estimate > previousBest1RM + 0.01, previousBest1RM > 0 {
                records.append(PersonalRecord(
                    kind: .estimatedOneRepMax, exerciseID: current.exerciseID,
                    value: estimate, previousValue: previousBest1RM,
                    weight: top.weight, reps: top.reps, date: current.date
                ))
            }
        }
        return records
    }

    /// Récords globales de la sesión: volumen total y hitos de entrenamientos acumulados.
    public static func detectSessionRecords(
        current: SessionRecord,
        history: [SessionRecord],
        bodyweight: Double?,
        resolve: (String) -> ExerciseDefinition?
    ) -> [PersonalRecord] {
        let previous = history.filter { $0.id != current.id && $0.date < current.date }
        var records: [PersonalRecord] = []

        let currentVolume = VolumeCalculator.volume(of: current, bodyweight: bodyweight, resolve: resolve)
        let previousBest = previous
            .map { VolumeCalculator.volume(of: $0, bodyweight: bodyweight, resolve: resolve) }
            .max() ?? 0
        if !previous.isEmpty, currentVolume > previousBest, currentVolume > 0 {
            records.append(PersonalRecord(
                kind: .sessionVolume, exerciseID: nil,
                value: currentVolume, previousValue: previousBest, date: current.date
            ))
        }

        let total = previous.count + 1
        if workoutMilestones.contains(total) && total > 1 {
            records.append(PersonalRecord(
                kind: .totalWorkouts, exerciseID: nil,
                value: Double(total), previousValue: Double(total - 1), date: current.date
            ))
        }
        return records
    }

    /// Mejor frecuencia semanal histórica (entrenamientos en una misma semana).
    public static func bestWeeklyFrequency(dates: [Date], calendar: Calendar) -> Int {
        var counts: [Date: Int] = [:]
        for date in dates {
            guard let week = calendar.dateInterval(of: .weekOfYear, for: date)?.start else { continue }
            counts[week, default: 0] += 1
        }
        return counts.values.max() ?? 0
    }
}
