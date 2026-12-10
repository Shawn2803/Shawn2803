import XCTest
@testable import OverloadKit

final class PersonalRecordTests: XCTestCase {
    func testFirstSessionCreatesNoRecords() {
        let current = Fixtures.record(day: 0, weight: 80, reps: [10, 9, 8])
        let records = PersonalRecordDetector.detect(current: current, history: [], exercise: Fixtures.bench, bodyweight: nil)
        XCTAssertTrue(records.isEmpty)
    }

    func testHeavierWeightIsARecord() {
        let history = [Fixtures.record(day: 0, weight: 95, reps: [8, 8, 8])]
        let current = Fixtures.record(day: 7, weight: 100, reps: [8, 7, 6])
        let records = PersonalRecordDetector.detect(current: current, history: history, exercise: Fixtures.bench, bodyweight: nil)
        let weight = records.first { $0.kind == .maxWeight }
        XCTAssertEqual(weight?.value, 100)
        XCTAssertEqual(weight?.previousValue, 95)
        XCTAssertEqual(weight?.improvement, 5)
        XCTAssertEqual(weight?.reps, 8)
        XCTAssertNotNil(records.first { $0.kind == .estimatedOneRepMax })
        XCTAssertNil(records.first { $0.kind == .repsAtWeight })
    }

    func testMoreRepsAtSameWeightIsARecord() {
        let history = [Fixtures.record(day: 0, weight: 80, reps: [10, 9, 8])]
        let current = Fixtures.record(day: 7, weight: 80, reps: [11, 10, 8])
        let records = PersonalRecordDetector.detect(current: current, history: history, exercise: Fixtures.bench, bodyweight: nil)
        let reps = records.first { $0.kind == .repsAtWeight }
        XCTAssertEqual(reps?.value, 11)
        XCTAssertEqual(reps?.previousValue, 10)
        XCTAssertNil(records.first { $0.kind == .maxWeight })
        XCTAssertNotNil(records.first { $0.kind == .exerciseVolume })
    }

    func testEqualPerformanceIsNotARecord() {
        let history = [Fixtures.record(day: 0, weight: 80, reps: [10, 9, 8])]
        let current = Fixtures.record(day: 7, weight: 80, reps: [10, 9, 8])
        let records = PersonalRecordDetector.detect(current: current, history: history, exercise: Fixtures.bench, bodyweight: nil)
        XCTAssertTrue(records.isEmpty)
    }

    func testFutureSessionsAreNotHistory() {
        let later = Fixtures.record(day: 14, weight: 120, reps: [5])
        let earlier = Fixtures.record(day: 0, weight: 80, reps: [8])
        let current = Fixtures.record(day: 7, weight: 90, reps: [8])
        let records = PersonalRecordDetector.detect(current: current, history: [later, earlier], exercise: Fixtures.bench, bodyweight: nil)
        XCTAssertEqual(records.first { $0.kind == .maxWeight }?.value, 90)
    }

    func testSessionVolumeRecordAndMilestone() {
        func session(_ offset: Int, reps: [Int]) -> SessionRecord {
            SessionRecord(name: "S", date: Fixtures.day(offset), durationSeconds: 3600,
                          exercises: [Fixtures.record(day: offset, weight: 80, reps: reps)])
        }
        var history: [SessionRecord] = []
        for index in 0..<9 { history.append(session(index, reps: [8, 8])) }
        let current = session(10, reps: [10, 10, 10])
        let records = PersonalRecordDetector.detectSessionRecords(current: current, history: history, bodyweight: nil, resolve: Fixtures.resolve)
        XCTAssertEqual(records.first { $0.kind == .sessionVolume }?.value, 2400)
        XCTAssertEqual(records.first { $0.kind == .totalWorkouts }?.value, 10)
    }

    func testBestWeeklyFrequency() {
        let dates = [0, 1, 2, 4, 7, 8].map { Fixtures.day($0) }
        XCTAssertEqual(PersonalRecordDetector.bestWeeklyFrequency(dates: dates, calendar: Fixtures.calendar), 4)
        XCTAssertEqual(PersonalRecordDetector.bestWeeklyFrequency(dates: [], calendar: Fixtures.calendar), 0)
    }
}
