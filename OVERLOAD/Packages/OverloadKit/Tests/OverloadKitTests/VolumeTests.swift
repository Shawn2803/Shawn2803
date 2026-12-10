import XCTest
@testable import OverloadKit

final class VolumeTests: XCTestCase {
    func testBarbellVolumeIsWeightTimesReps() {
        let record = Fixtures.record(day: 0, weight: 80, reps: [10, 9, 8])
        XCTAssertEqual(VolumeCalculator.volume(of: record, exercise: Fixtures.bench, bodyweight: nil), 80 * 27, accuracy: 0.001)
    }

    func testDumbbellVolumeCountsBothHands() {
        let record = Fixtures.record(Fixtures.dumbbellPress, day: 0, weight: 30, reps: [10])
        XCTAssertEqual(VolumeCalculator.volume(of: record, exercise: Fixtures.dumbbellPress, bodyweight: nil), 600, accuracy: 0.001)
    }

    func testBodyweightVolumeUsesFractionPlusAddedLoad() {
        let record = Fixtures.record(Fixtures.pullUp, day: 0, weight: 10, reps: [5])
        let expected = (80 * 0.95 + 10) * 5
        XCTAssertEqual(VolumeCalculator.volume(of: record, exercise: Fixtures.pullUp, bodyweight: 80), expected, accuracy: 0.001)
    }

    func testWarmupAndIncompleteSetsDoNotCount() {
        let sets = [
            SetRecord(weight: 40, reps: 10, type: .warmup),
            SetRecord(weight: 60, reps: 5, type: .approach),
            SetRecord(weight: 80, reps: 8, type: .working),
            SetRecord(weight: 80, reps: 8, type: .working, isCompleted: false)
        ]
        let record = ExerciseSessionRecord(exerciseID: Fixtures.bench.id, date: Fixtures.day(0), sets: sets)
        XCTAssertEqual(VolumeCalculator.volume(of: record, exercise: Fixtures.bench, bodyweight: nil), 640, accuracy: 0.001)
        XCTAssertEqual(VolumeCalculator.effectiveSets(in: record), 1)
    }

    func testEffectiveSetsRequireProximityToFailure() {
        let sets = [
            SetRecord(weight: 80, reps: 8, rir: 2),
            SetRecord(weight: 80, reps: 8, rir: 6),
            SetRecord(weight: 80, reps: 8, rpe: 9),
            SetRecord(weight: 80, reps: 8, rpe: 5),
            SetRecord(weight: 80, reps: 8),
            SetRecord(weight: 60, reps: 12, type: .dropSet)
        ]
        let record = ExerciseSessionRecord(exerciseID: Fixtures.bench.id, date: Fixtures.day(0), sets: sets)
        XCTAssertEqual(VolumeCalculator.effectiveSets(in: record), 4)
    }

    func testMuscleSetsSeparateDirectAndIndirect() {
        let session = SessionRecord(name: "Push", date: Fixtures.day(0), durationSeconds: 3600, exercises: [
            Fixtures.record(day: 0, weight: 80, reps: [10, 9, 8]),
            Fixtures.record(Fixtures.curl, day: 0, weight: 20, reps: [12, 12])
        ])
        let counts = VolumeCalculator.muscleSets(in: [session], resolve: Fixtures.resolve)
        XCTAssertEqual(counts[.chest]?.direct, 3)
        XCTAssertEqual(counts[.chest]?.indirect, 0)
        XCTAssertEqual(counts[.triceps]?.direct, 0)
        XCTAssertEqual(counts[.triceps]?.indirect, 3)
        XCTAssertEqual(counts[.triceps]?.weighted ?? 0, 1.5, accuracy: 0.001)
        XCTAssertEqual(counts[.biceps]?.direct, 2)
        XCTAssertNil(counts[.quads])
    }

    func testSessionVolumeAndReps() {
        let session = SessionRecord(name: "Mix", date: Fixtures.day(0), durationSeconds: 3000, exercises: [
            Fixtures.record(day: 0, weight: 100, reps: [5, 5]),
            Fixtures.record(Fixtures.dumbbellPress, day: 0, weight: 20, reps: [10])
        ])
        XCTAssertEqual(VolumeCalculator.volume(of: session, bodyweight: 80, resolve: Fixtures.resolve), 1000 + 400, accuracy: 0.001)
        XCTAssertEqual(VolumeCalculator.totalReps(in: session), 20)
    }

    func testUnitConversionRoundTrips() {
        XCTAssertEqual(WeightUnit.lb.fromKilograms(100), 220.462, accuracy: 0.001)
        XCTAssertEqual(WeightUnit.lb.toKilograms(WeightUnit.lb.fromKilograms(82.5)), 82.5, accuracy: 0.0001)
        XCTAssertEqual(WeightUnit.kg.fromKilograms(82.5), 82.5)
    }
}
