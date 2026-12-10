import Foundation
@testable import OverloadKit

enum Fixtures {
    static var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC") ?? .current
        calendar.firstWeekday = 2
        return calendar
    }

    /// 2026-01-05 es lunes.
    static func day(_ offset: Int, hour: Int = 18) -> Date {
        var components = DateComponents()
        components.year = 2026
        components.month = 1
        components.day = 5
        components.hour = hour
        let base = calendar.date(from: components) ?? Date(timeIntervalSince1970: 0)
        return calendar.date(byAdding: .day, value: offset, to: base) ?? base
    }

    static let bench = ExerciseDefinition(
        id: "test_bench", name: L10n("Press banca", "Bench press"),
        primary: .chest, secondary: [.frontDelts, .triceps],
        equipment: .barbell, pattern: .horizontalPush, isCompound: true
    )
    static let dumbbellPress = ExerciseDefinition(
        id: "test_db_press", name: L10n("Press mancuernas", "Dumbbell press"),
        primary: .chest, secondary: [.frontDelts, .triceps],
        equipment: .dumbbell, pattern: .horizontalPush, isCompound: true
    )
    static let pullUp = ExerciseDefinition(
        id: "test_pull_up", name: L10n("Dominadas", "Pull-up"),
        primary: .lats, secondary: [.biceps],
        equipment: .bodyweight, pattern: .verticalPull, isCompound: true
    )
    static let curl = ExerciseDefinition(
        id: "test_curl", name: L10n("Curl", "Curl"),
        primary: .biceps, secondary: [.forearms],
        equipment: .cable, pattern: .elbowFlexion, isCompound: false
    )

    static func resolve(_ id: String) -> ExerciseDefinition? {
        [bench, dumbbellPress, pullUp, curl].first { $0.id == id }
    }

    static func sets(_ weight: Double, _ reps: [Int], rir: Double? = nil) -> [SetRecord] {
        reps.map { SetRecord(weight: weight, reps: $0, rir: rir) }
    }

    static func record(_ exercise: ExerciseDefinition = bench, day offset: Int, weight: Double, reps: [Int],
                       rir: Double? = nil, fatigue: Int? = nil, pain: Bool = false, poorTechnique: Bool = false) -> ExerciseSessionRecord {
        ExerciseSessionRecord(exerciseID: exercise.id, date: day(offset), sets: sets(weight, reps, rir: rir),
                              fatigue: fatigue, painReported: pain, poorTechnique: poorTechnique)
    }
}
