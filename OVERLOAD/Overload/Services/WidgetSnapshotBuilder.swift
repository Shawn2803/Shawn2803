import Foundation
import SwiftData
import OverloadKit

/// Construye el resumen que leen los widgets desde el App Group (no pueden abrir la base de datos).
enum WidgetSnapshotBuilder {
    /// Días de la cuadrícula de constancia: 17 semanas.
    static let gridDays = 119

    @MainActor
    static func build(context: ModelContext) -> WidgetSnapshot {
        let snapshot: TrainingSnapshot = StatsService.snapshot(context: context)
        let repository = WorkoutRepository(context: context)
        let unit: WeightUnit = AppSettings.shared.unit

        let muscles: [String] = (snapshot.todayDay?.muscles ?? []).prefix(3).map { $0.name.localized }
        let statuses: [String] = snapshot.grid(days: gridDays).map { $0.status.rawValue }

        let weights: [Double] = repository.measurements().compactMap { $0.weight }
        let bodyweight: Double? = weights.first
        var delta: Double?
        if weights.count >= 2 {
            delta = weights[0] - weights[1]
        }

        return WidgetSnapshot(
            updatedAt: snapshot.now,
            todayWorkoutName: snapshot.todayDay?.name,
            todayMuscles: muscles,
            todayIsRest: snapshot.todayIsRest,
            todayCompleted: snapshot.todayCompleted,
            nextWorkoutName: snapshot.nextDay?.name,
            nextWorkoutDate: snapshot.nextDate,
            weekWorkouts: snapshot.thisWeek.workouts,
            weekTarget: snapshot.weeklyTarget,
            weekVolumeKg: snapshot.thisWeek.volume,
            streak: snapshot.streak,
            recentRecords: recordItems(from: snapshot.recentRecords, unit: unit),
            gridStatuses: statuses,
            bodyweightKg: bodyweight,
            bodyweightDeltaKg: delta,
            challenge: challengeItem(repository: repository, snapshot: snapshot),
            unit: unit,
            accentHex: AppSettings.shared.accent.hexString
        )
    }

    /// Hasta cuatro récords recientes, uno por ejercicio (el más reciente de cada uno).
    private static func recordItems(from entries: [PersonalRecordEntry], unit: WeightUnit) -> [WidgetSnapshot.RecordItem] {
        var items: [WidgetSnapshot.RecordItem] = []
        var seen: Set<String> = []
        for entry in entries {
            let name: String = entry.exerciseName ?? entry.kind.name.localized
            if seen.contains(name) { continue }
            seen.insert(name)
            items.append(WidgetSnapshot.RecordItem(exerciseName: name, detail: detail(for: entry, unit: unit), date: entry.date))
            if items.count == 4 { break }
        }
        return items
    }

    private static func detail(for entry: PersonalRecordEntry, unit: WeightUnit) -> String {
        if let weight = entry.weight, let reps = entry.reps {
            return "\(OverloadFormat.weight(weight, unit: unit)) × \(reps)"
        }
        switch entry.kind {
        case .maxWeight, .estimatedOneRepMax:
            return OverloadFormat.weight(entry.value, unit: unit)
        case .exerciseVolume, .sessionVolume:
            return OverloadFormat.volume(entry.value, unit: unit)
        case .repsAtWeight:
            return "\(Int(entry.value)) reps"
        case .weeklyFrequency, .totalWorkouts:
            return OverloadFormat.number(entry.value, maxDecimals: 0)
        }
    }

    @MainActor
    private static func challengeItem(repository: WorkoutRepository, snapshot: TrainingSnapshot) -> WidgetSnapshot.ChallengeItem? {
        let active: Challenge? = repository.challenges().first { challenge in
            if challenge.completedAt != nil { return false }
            if let endDate = challenge.endDate, endDate < snapshot.now { return false }
            return true
        }
        guard let active else { return nil }
        let progress: ChallengeProgress = StatsService.progress(for: active, snapshot: snapshot)
        return WidgetSnapshot.ChallengeItem(title: active.title, progress: progress.fraction, caption: progress.caption)
    }
}
