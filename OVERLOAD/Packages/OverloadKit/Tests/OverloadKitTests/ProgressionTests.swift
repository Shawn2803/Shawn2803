import XCTest
@testable import OverloadKit

final class ProgressionTests: XCTestCase {
    let config = ProgressionConfig(repMin: 8, repMax: 12, targetRIR: 2, increment: 2.5, targetSets: 3)

    func testNoHistoryAsksForBaseline() {
        let suggestion = ProgressionEngine.suggest(history: [], config: config)
        XCTAssertEqual(suggestion.action, .start)
        XCTAssertTrue(suggestion.targets.isEmpty)
        XCTAssertFalse(suggestion.reasons.isEmpty)
    }

    func testTopOfRangeAtTargetRIRIncreasesWeight() {
        let history = [Fixtures.record(day: 0, weight: 80, reps: [12, 12, 12], rir: 2)]
        let suggestion = ProgressionEngine.suggest(history: history, config: config)
        XCTAssertEqual(suggestion.action, .increaseWeight)
        XCTAssertEqual(suggestion.targets.count, 3)
        XCTAssertEqual(suggestion.targets.first?.weight, 82.5)
        XCTAssertEqual(suggestion.targets.first?.reps, 8)
        XCTAssertFalse(suggestion.isCautionary)
    }

    func testTopOfRangeWithoutRIRStillIncreases() {
        let history = [Fixtures.record(day: 0, weight: 80, reps: [12, 12, 13])]
        XCTAssertEqual(ProgressionEngine.suggest(history: history, config: config).action, .increaseWeight)
    }

    func testTopOfRangeButGrindingSuggestsImprovingRIR() {
        let history = [Fixtures.record(day: 0, weight: 80, reps: [12, 12, 12], rir: 0)]
        let suggestion = ProgressionEngine.suggest(history: history, config: config)
        XCTAssertEqual(suggestion.action, .improveRIR)
        XCTAssertEqual(suggestion.targets.first?.weight, 80)
    }

    func testInsideRangeAddsReps() {
        let history = [Fixtures.record(day: 0, weight: 80, reps: [10, 9, 8], rir: 2)]
        let suggestion = ProgressionEngine.suggest(history: history, config: config)
        XCTAssertEqual(suggestion.action, .increaseReps)
        XCTAssertEqual(suggestion.targets.map { $0.reps }, [11, 10, 9])
        XCTAssertEqual(suggestion.targets.map { $0.weight }, [80, 80, 80])
    }

    func testPainNeverIncreasesLoad() {
        let history = [Fixtures.record(day: 0, weight: 80, reps: [12, 12, 12], rir: 3, pain: true)]
        let suggestion = ProgressionEngine.suggest(history: history, config: config)
        XCTAssertEqual(suggestion.action, .reduceWeight)
        XCTAssertTrue(suggestion.isCautionary)
        XCTAssertLessThan(suggestion.targets.first?.weight ?? 999, 80)
    }

    func testPoorTechniqueHolds() {
        let history = [Fixtures.record(day: 0, weight: 80, reps: [12, 12, 12], rir: 3, poorTechnique: true)]
        let suggestion = ProgressionEngine.suggest(history: history, config: config)
        XCTAssertEqual(suggestion.action, .hold)
        XCTAssertTrue(suggestion.isCautionary)
    }

    func testHighFatigueHoldsEvenAtTopOfRange() {
        let history = [Fixtures.record(day: 0, weight: 80, reps: [12, 12, 12], rir: 2, fatigue: 5)]
        let suggestion = ProgressionEngine.suggest(history: history, config: config)
        XCTAssertEqual(suggestion.action, .hold)
        XCTAssertEqual(suggestion.targets.first?.weight, 80)
    }

    func testSignificantDropHolds() {
        let history = [
            Fixtures.record(day: 0, weight: 80, reps: [10, 10, 10]),
            Fixtures.record(day: 7, weight: 80, reps: [8, 8, 8])
        ]
        let suggestion = ProgressionEngine.suggest(history: history, config: config)
        XCTAssertEqual(suggestion.action, .hold)
        XCTAssertTrue(suggestion.isCautionary)
        XCTAssertEqual(suggestion.targets.map { $0.reps }, [10, 10, 10])
    }

    func testTwoConsecutiveDropsReduceWeight() {
        let history = [
            Fixtures.record(day: 0, weight: 80, reps: [11, 11, 11]),
            Fixtures.record(day: 7, weight: 80, reps: [10, 10, 10]),
            Fixtures.record(day: 14, weight: 80, reps: [8, 8, 8])
        ]
        let suggestion = ProgressionEngine.suggest(history: history, config: config)
        XCTAssertEqual(suggestion.action, .reduceWeight)
        XCTAssertEqual(suggestion.targets.first?.weight, 72.5)
    }

    func testBelowRangeReducesByOneIncrement() {
        let history = [Fixtures.record(day: 0, weight: 80, reps: [6, 5, 5])]
        let suggestion = ProgressionEngine.suggest(history: history, config: config)
        XCTAssertEqual(suggestion.action, .reduceWeight)
        XCTAssertEqual(suggestion.targets.first?.weight, 77.5)
    }

    func testStallSuggestsExtraSet() {
        let history = [
            Fixtures.record(day: 0, weight: 80, reps: [10, 9, 9]),
            Fixtures.record(day: 7, weight: 80, reps: [10, 9, 9]),
            Fixtures.record(day: 14, weight: 80, reps: [10, 9, 9])
        ]
        let suggestion = ProgressionEngine.suggest(history: history, config: config)
        XCTAssertEqual(suggestion.action, .addSet)
        XCTAssertEqual(suggestion.targets.count, 4)
    }

    func testStallDoesNotAddSetsAtHighFrequency() {
        let history = [
            Fixtures.record(day: 0, weight: 80, reps: [10, 9, 9]),
            Fixtures.record(day: 2, weight: 80, reps: [10, 9, 9]),
            Fixtures.record(day: 4, weight: 80, reps: [10, 9, 9])
        ]
        let suggestion = ProgressionEngine.suggest(history: history, config: config, weeklyFrequency: 4)
        XCTAssertEqual(suggestion.action, .increaseReps)
    }

    func testCustomIncrementAndRounding() {
        let custom = ProgressionConfig(repMin: 8, repMax: 12, targetRIR: 2, increment: 1, targetSets: 3)
        let history = [Fixtures.record(day: 0, weight: 14, reps: [12, 12, 12], rir: 2)]
        XCTAssertEqual(ProgressionEngine.suggest(history: history, config: custom).targets.first?.weight, 15)
        XCTAssertEqual(ProgressionEngine.roundToIncrement(73.2, increment: 2.5), 72.5)
        XCTAssertEqual(ProgressionEngine.roundToIncrement(74, increment: 5), 75)
    }

    func testWarmupsAreIgnoredWhenFindingWorkingWeight() {
        let sets = [
            SetRecord(weight: 40, reps: 10, type: .warmup),
            SetRecord(weight: 60, reps: 5, type: .warmup),
            SetRecord(weight: 80, reps: 12, rir: 2),
            SetRecord(weight: 80, reps: 12, rir: 2),
            SetRecord(weight: 80, reps: 12, rir: 2)
        ]
        let history = [ExerciseSessionRecord(exerciseID: "x", date: Fixtures.day(0), sets: sets)]
        let suggestion = ProgressionEngine.suggest(history: history, config: config)
        XCTAssertEqual(suggestion.action, .increaseWeight)
        XCTAssertEqual(suggestion.targets.count, 3)
    }

    func testEverySuggestionIsJustified() {
        let cases: [[ExerciseSessionRecord]] = [
            [],
            [Fixtures.record(day: 0, weight: 80, reps: [12, 12, 12], rir: 2)],
            [Fixtures.record(day: 0, weight: 80, reps: [10, 9, 8])],
            [Fixtures.record(day: 0, weight: 80, reps: [6, 5, 5])]
        ]
        for history in cases {
            let suggestion = ProgressionEngine.suggest(history: history, config: config)
            XCTAssertFalse(suggestion.reasons.isEmpty)
            XCTAssertFalse(suggestion.title.es.isEmpty)
            XCTAssertFalse(suggestion.title.en.isEmpty)
        }
    }
}
