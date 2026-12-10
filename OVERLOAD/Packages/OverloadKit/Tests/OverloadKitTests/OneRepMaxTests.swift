import XCTest
@testable import OverloadKit

final class OneRepMaxTests: XCTestCase {
    func testEpley() {
        XCTAssertEqual(OneRepMax.epley(weight: 100, reps: 10), 133.333, accuracy: 0.001)
        XCTAssertEqual(OneRepMax.epley(weight: 100, reps: 1), 100)
        XCTAssertEqual(OneRepMax.epley(weight: 0, reps: 5), 0)
        XCTAssertEqual(OneRepMax.epley(weight: 100, reps: 0), 0)
    }

    func testBrzycki() {
        XCTAssertEqual(OneRepMax.brzycki(weight: 100, reps: 10), 133.333, accuracy: 0.001)
        XCTAssertEqual(OneRepMax.brzycki(weight: 100, reps: 5), 112.5, accuracy: 0.001)
        XCTAssertEqual(OneRepMax.brzycki(weight: 100, reps: 1), 100)
        XCTAssertEqual(OneRepMax.brzycki(weight: 100, reps: 37), 0)
    }

    func testAverageAndReliability() {
        let e = OneRepMax.epley(weight: 100, reps: 5)
        let b = OneRepMax.brzycki(weight: 100, reps: 5)
        XCTAssertEqual(OneRepMax.average(weight: 100, reps: 5), (e + b) / 2, accuracy: 0.0001)
        XCTAssertTrue(OneRepMax.isReliable(reps: 12))
        XCTAssertFalse(OneRepMax.isReliable(reps: 13))
        XCTAssertFalse(OneRepMax.isReliable(reps: 0))
    }

    func testBestIgnoresHighRepAndWarmupSets() {
        let sets = [
            SetRecord(weight: 60, reps: 25),
            SetRecord(weight: 120, reps: 3, type: .warmup),
            SetRecord(weight: 100, reps: 5)
        ]
        let record = ExerciseSessionRecord(exerciseID: "x", date: Fixtures.day(0), sets: sets)
        XCTAssertEqual(OneRepMax.best(in: record), OneRepMax.epley(weight: 100, reps: 5), accuracy: 0.0001)
    }
}
