import XCTest
@testable import OverloadKit

final class RecoveryTests: XCTestCase {
    func testRecentlyTrainedMuscleIsLessRecovered() {
        let session = SessionRecord(name: "Push", date: Fixtures.day(0), durationSeconds: 3600, exercises: [
            Fixtures.record(day: 0, weight: 80, reps: [10, 10, 10, 10, 10, 10, 10, 10])
        ])
        let soon = RecoveryEstimator.recovery(sessions: [session], now: Fixtures.day(0, hour: 21), resolve: Fixtures.resolve)
        let later = RecoveryEstimator.recovery(sessions: [session], now: Fixtures.day(2, hour: 21), resolve: Fixtures.resolve)
        let muchLater = RecoveryEstimator.recovery(sessions: [session], now: Fixtures.day(4, hour: 21), resolve: Fixtures.resolve)
        XCTAssertLessThan(soon[.chest] ?? 1, 0.2)
        XCTAssertGreaterThan(later[.chest] ?? 0, soon[.chest] ?? 1)
        XCTAssertEqual(muchLater[.chest] ?? 0, 1, accuracy: 0.0001)
        XCTAssertEqual(soon[.quads] ?? 0, 1, accuracy: 0.0001)
        // El trabajo indirecto fatiga menos que el directo.
        XCTAssertGreaterThan(soon[.triceps] ?? 0, soon[.chest] ?? 1)
    }

    func testReadinessAverages() {
        let recovery: [MuscleGroup: Double] = [.chest: 0.5, .triceps: 1]
        XCTAssertEqual(RecoveryEstimator.readiness(for: [.chest, .triceps], recovery: recovery), 0.75, accuracy: 0.0001)
        XCTAssertEqual(RecoveryEstimator.readiness(for: [], recovery: recovery), 1)
    }
}

final class PeriodStatsTests: XCTestCase {
    func testWeekSummaryAndChange() {
        let calendar = Fixtures.calendar
        func session(_ offset: Int) -> SessionRecord {
            SessionRecord(name: "S", date: Fixtures.day(offset), durationSeconds: 3600,
                          exercises: [Fixtures.record(day: offset, weight: 100, reps: [10])])
        }
        let sessions = [session(0), session(2), session(7), session(8), session(9)]
        let thisWeek = PeriodStats.weekInterval(containing: Fixtures.day(9), calendar: calendar)
        let lastWeek = PeriodStats.previousWeekInterval(before: Fixtures.day(9), calendar: calendar)
        let current = PeriodStats.summary(of: sessions, in: thisWeek, bodyweight: nil, resolve: Fixtures.resolve)
        let previous = PeriodStats.summary(of: sessions, in: lastWeek, bodyweight: nil, resolve: Fixtures.resolve)
        XCTAssertEqual(current.workouts, 3)
        XCTAssertEqual(previous.workouts, 2)
        XCTAssertEqual(current.volume, 3000, accuracy: 0.001)
        XCTAssertEqual(current.averageDuration, 3600, accuracy: 0.001)
        XCTAssertEqual(PeriodStats.change(current: current.volume, previous: previous.volume) ?? 0, 0.5, accuracy: 0.0001)
        XCTAssertNil(PeriodStats.change(current: 10, previous: 0))
    }

    func testAverageRIR() {
        let session = SessionRecord(name: "S", date: Fixtures.day(0), durationSeconds: 60, exercises: [
            ExerciseSessionRecord(exerciseID: "x", date: Fixtures.day(0), sets: [
                SetRecord(weight: 80, reps: 8, rir: 1),
                SetRecord(weight: 80, reps: 8, rpe: 7),
                SetRecord(weight: 80, reps: 8)
            ])
        ])
        XCTAssertEqual(PeriodStats.averageRIR(of: [session]) ?? 0, 2, accuracy: 0.0001)
        XCTAssertNil(PeriodStats.averageRIR(of: []))
    }
}

final class RestTimerTests: XCTestCase {
    func testTimerLifecycle() {
        let now = Fixtures.day(0)
        var timer = RestTimerState()
        XCTAssertFalse(timer.isRunning)
        timer.start(seconds: 90, now: now)
        XCTAssertTrue(timer.isRunning)
        XCTAssertEqual(timer.remaining(now: now.addingTimeInterval(30)), 60, accuracy: 0.001)
        XCTAssertEqual(timer.progress(now: now.addingTimeInterval(45)), 0.5, accuracy: 0.001)
        timer.adjust(by: 30, now: now.addingTimeInterval(30))
        XCTAssertEqual(timer.remaining(now: now.addingTimeInterval(30)), 90, accuracy: 0.001)
        XCTAssertFalse(timer.isFinished(now: now.addingTimeInterval(100)))
        XCTAssertTrue(timer.isFinished(now: now.addingTimeInterval(120)))
        timer.adjust(by: -500, now: now.addingTimeInterval(30))
        XCTAssertFalse(timer.isRunning)
    }
}

final class FormattingTests: XCTestCase {
    func testClockAndDuration() {
        XCTAssertEqual(OverloadFormat.clock(5075), "01:24:35")
        XCTAssertEqual(OverloadFormat.timer(90), "1:30")
        XCTAssertEqual(OverloadFormat.duration(5100), "1 h 25 min")
        XCTAssertEqual(OverloadFormat.duration(2700), "45 min")
        XCTAssertEqual(OverloadFormat.percentChange(0.12), "+12 %")
    }

    func testWeightUsesLocaleSeparators() {
        let es = Locale(identifier: "es_ES")
        XCTAssertEqual(OverloadFormat.weight(82.5, unit: .kg, locale: es), "82,5 kg")
        XCTAssertEqual(OverloadFormat.weight(80, unit: .kg, locale: es), "80 kg")
    }
}

final class SharedTypesTests: XCTestCase {
    func testWidgetSnapshotRoundTrip() throws {
        let suite = "overload.tests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        XCTAssertNil(SharedStore.load(from: defaults))
        var snapshot = WidgetSnapshot.placeholder
        snapshot.streak = 42
        SharedStore.save(snapshot, to: defaults)
        XCTAssertEqual(SharedStore.load(from: defaults)?.streak, 42)
        XCTAssertEqual(SharedStore.load(from: defaults)?.gridStatuses.count, 84)
    }

    func testWatchCommandCodecRoundTrip() {
        let id = UUID()
        let message = WatchCodec.encode(WatchCommand.completeSet(setID: id, weightKg: 82.5, reps: 8), key: WatchCodec.commandKey)
        let decoded = WatchCodec.decode(WatchCommand.self, from: message, key: WatchCodec.commandKey)
        XCTAssertEqual(decoded, .completeSet(setID: id, weightKg: 82.5, reps: 8))
        XCTAssertNil(WatchCodec.decode(WatchCommand.self, from: [:], key: WatchCodec.commandKey))
    }
}

final class CatalogTests: XCTestCase {
    func testCatalogIntegrity() {
        let all = ExerciseCatalog.all
        XCTAssertGreaterThanOrEqual(all.count, 100)
        XCTAssertEqual(Set(all.map { $0.id }).count, all.count, "ids duplicados")
        for exercise in all {
            XCTAssertFalse(exercise.name.es.isEmpty)
            XCTAssertFalse(exercise.name.en.isEmpty)
            XCTAssertFalse(exercise.technique.isEmpty, exercise.id)
            XCTAssertFalse(exercise.secondary.contains(exercise.primary), exercise.id)
            for alternative in exercise.alternatives {
                XCTAssertNotNil(ExerciseCatalog.exercise(id: alternative), "\(exercise.id) → \(alternative)")
            }
        }
        for muscle in MuscleGroup.allCases {
            XCTAssertFalse(ExerciseCatalog.exercises(for: muscle).isEmpty, muscle.rawValue)
        }
        for equipment in Equipment.allCases {
            XCTAssertTrue(all.contains { $0.equipment == equipment }, equipment.rawValue)
        }
    }

    func testSearchIsDiacriticInsensitive() {
        XCTAssertFalse(ExerciseCatalog.search("jalon").isEmpty)
        XCTAssertFalse(ExerciseCatalog.search("BENCH").isEmpty)
        XCTAssertEqual(ExerciseCatalog.search("").count, ExerciseCatalog.all.count)
    }

    func testTemplatesReferenceRealExercises() {
        XCTAssertEqual(RoutineTemplates.all.count, 8)
        for template in RoutineTemplates.all {
            XCTAssertFalse(template.days.isEmpty)
            for day in template.days {
                XCTAssertTrue((1...7).contains(day.weekday))
                for item in day.items {
                    XCTAssertNotNil(ExerciseCatalog.exercise(id: item.exerciseID), "\(template.id): \(item.exerciseID)")
                    XCTAssertLessThanOrEqual(item.repMin, item.repMax)
                }
            }
        }
        XCTAssertEqual(RoutineTemplates.sixDay.days.count, 6)
        XCTAssertFalse(RoutineTemplates.sixDay.days.contains { $0.weekday == 1 })
    }

    func testMuscleMapCoversEveryMuscle() {
        for muscle in MuscleGroup.allCases {
            XCTAssertTrue(MuscleMapGeometry.shapes.contains { $0.muscle == muscle }, muscle.rawValue)
        }
        let square = [MuscleMapPoint(0, 0), MuscleMapPoint(10, 0), MuscleMapPoint(10, 10), MuscleMapPoint(0, 10)]
        let segments = MuscleMapGeometry.bezierSegments(for: square)
        XCTAssertEqual(segments.count, 4)
        XCTAssertEqual(segments.first?.start, MuscleMapPoint(0, 0))
        let mirrored = MuscleMapGeometry.bezierSegments(for: square, mirrored: true)
        XCTAssertEqual(mirrored.first?.start.x, MuscleMapGeometry.canvasWidth)
    }
}
