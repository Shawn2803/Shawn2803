import XCTest
import SwiftData
import OverloadKit
@testable import Overload

/// Pruebas de persistencia y del flujo de registro con una base de datos en memoria.
@MainActor
final class WorkoutFlowTests: XCTestCase {
    private var container: ModelContainer!
    private var context: ModelContext!

    override func setUp() async throws {
        container = try OverloadSchema.makeContainer(inMemory: true)
        context = ModelContext(container)
    }

    override func tearDown() async throws {
        context = nil
        container = nil
    }

    private func makeProgram() throws -> Program {
        let program = Program.make(from: RoutineTemplates.pushPullLegs)
        context.insert(program)
        try context.save()
        return program
    }

    private func makeManager() -> WorkoutManager {
        let manager = WorkoutManager()
        manager.configure(context: context)
        return manager
    }

    func testProgramFromTemplatePersists() throws {
        let program = try makeProgram()
        let repository = WorkoutRepository(context: context)
        XCTAssertEqual(repository.programs().count, 1)
        XCTAssertEqual(program.sortedDays.count, 3)
        XCTAssertEqual(program.sortedDays.first?.sortedExercises.first?.exerciseID, "barbell_bench_press")
        XCTAssertEqual(program.trainingWeekdays, [2, 4, 6])
        repository.activate(program)
        XCTAssertEqual(repository.activeProgram()?.id, program.id)
    }

    func testDuplicateProgramIsDeepCopy() throws {
        let program = try makeProgram()
        let copy = program.duplicate(named: "Copia")
        context.insert(copy)
        try context.save()
        XCTAssertEqual(copy.days.count, program.days.count)
        XCTAssertNotEqual(copy.sortedDays.first?.id, program.sortedDays.first?.id)
        copy.sortedDays.first?.sortedExercises.first?.targetSets = 9
        XCTAssertNotEqual(program.sortedDays.first?.sortedExercises.first?.targetSets, 9)
    }

    func testWorkoutIsSavedContinuouslyAndResumes() throws {
        let program = try makeProgram()
        let day = try XCTUnwrap(program.sortedDays.first)
        let manager = makeManager()
        manager.start(day: day)
        let session = try XCTUnwrap(manager.session)
        XCTAssertEqual(session.sortedExercises.count, day.exercises.count)
        let firstSet = try XCTUnwrap(session.sortedExercises.first?.sortedSets.first)
        firstSet.weight = 80
        firstSet.reps = 10
        manager.toggleSet(firstSet)
        XCTAssertTrue(manager.rest.isRunning)

        // Simula que la app se cierra: un gestor nuevo recupera la sesión abierta desde disco.
        let fresh = ModelContext(container)
        let resumed = WorkoutManager()
        resumed.configure(context: fresh)
        let restored = try XCTUnwrap(resumed.session)
        XCTAssertEqual(restored.id, session.id)
        XCTAssertEqual(restored.completedSetCount, 1)
        XCTAssertEqual(restored.sortedExercises.first?.sortedSets.first?.weight, 80)
    }

    func testFinishDropsIncompleteSetsAndStoresSummary() throws {
        let program = try makeProgram()
        let day = try XCTUnwrap(program.sortedDays.first)
        let manager = makeManager()
        manager.start(day: day)
        let exercise = try XCTUnwrap(manager.session?.sortedExercises.first)
        for set in exercise.sortedSets.prefix(3) {
            set.weight = 80
            set.reps = 10
            manager.toggleSet(set)
        }
        let summary = try XCTUnwrap(manager.finish(fatigue: 2))
        XCTAssertNil(manager.session)
        XCTAssertEqual(summary.exerciseCount, 1)
        XCTAssertEqual(summary.effectiveSets, 3)
        XCTAssertEqual(summary.volumeKg, 2400, accuracy: 0.001)
        XCTAssertTrue(summary.isPartial)
        XCTAssertTrue(summary.records.isEmpty, "La primera sesión establece la línea base")

        let repository = WorkoutRepository(context: context)
        let stored = try XCTUnwrap(repository.completedSessions().first)
        XCTAssertEqual(stored.exercises.count, 1)
        XCTAssertEqual(stored.totalSetCount, 3)
        XCTAssertNil(repository.activeSession())
    }

    func testNextSessionPrefillsPreviousPerformanceAndDetectsRecords() throws {
        let program = try makeProgram()
        let day = try XCTUnwrap(program.sortedDays.first)
        let manager = makeManager()

        manager.start(day: day)
        var bench = try XCTUnwrap(manager.session?.sortedExercises.first)
        for (index, set) in bench.sortedSets.enumerated() {
            set.weight = 80
            set.reps = 10 - index
            manager.toggleSet(set)
        }
        manager.session?.startedAt = Date().addingTimeInterval(-7 * 86400)
        manager.finish()

        manager.start(day: day)
        bench = try XCTUnwrap(manager.session?.sortedExercises.first)
        XCTAssertEqual(bench.sortedSets.first?.weight, 80)
        XCTAssertEqual(bench.sortedSets.first?.reps, 10)
        XCTAssertEqual(manager.previousSets(for: "barbell_bench_press").map { $0.reps }, [10, 9, 8, 7])
        let suggestion = try XCTUnwrap(manager.suggestion(for: bench))
        XCTAssertEqual(suggestion.action, .increaseReps)

        let top = try XCTUnwrap(bench.sortedSets.first)
        top.weight = 85
        top.reps = 8
        manager.toggleSet(top)
        let summary = try XCTUnwrap(manager.finish())
        XCTAssertTrue(summary.records.contains { $0.kind == .maxWeight && $0.value == 85 })
        let entries = WorkoutRepository(context: context).personalRecords()
        XCTAssertTrue(entries.contains { $0.kind == .maxWeight && $0.exerciseID == "barbell_bench_press" })
    }

    func testFinishWithoutCompletedSetsDiscards() throws {
        let program = try makeProgram()
        let manager = makeManager()
        manager.start(day: try XCTUnwrap(program.sortedDays.first))
        XCTAssertNil(manager.finish())
        XCTAssertNil(manager.session)
        XCTAssertTrue(WorkoutRepository(context: context).allSessions().isEmpty)
    }

    func testAddAndRemoveExerciseKeepsOrder() throws {
        let manager = makeManager()
        manager.startEmpty(name: "Libre")
        let a = try XCTUnwrap(manager.addExercise(id: "back_squat"))
        let b = try XCTUnwrap(manager.addExercise(id: "leg_press"))
        let c = try XCTUnwrap(manager.addExercise(id: "leg_extension"))
        XCTAssertEqual(a.sets.count, 3)
        manager.moveExercise(c, by: -2)
        XCTAssertEqual(manager.session?.sortedExercises.map { $0.exerciseID }, ["leg_extension", "back_squat", "leg_press"])
        manager.removeExercise(a)
        XCTAssertEqual(manager.session?.sortedExercises.map { $0.order }, [0, 1])
        let added = manager.addSet(to: b, type: .dropSet)
        XCTAssertEqual(added.order, 3)
        manager.removeSet(added)
        XCTAssertEqual(b.sets.count, 3)
        manager.discard()
        XCTAssertNil(manager.session)
    }

    func testSnapshotReflectsCompletedWork() throws {
        let program = try makeProgram()
        WorkoutRepository(context: context).activate(program)
        let manager = makeManager()
        manager.start(day: try XCTUnwrap(program.sortedDays.first))
        let exercise = try XCTUnwrap(manager.session?.sortedExercises.first)
        for set in exercise.sortedSets {
            set.weight = 60
            set.reps = 10
            manager.toggleSet(set)
        }
        manager.finish()
        let snapshot = StatsService.snapshot(context: context)
        XCTAssertEqual(snapshot.totalWorkouts, 1)
        XCTAssertEqual(snapshot.thisWeek.workouts, 1)
        XCTAssertEqual(snapshot.streak, 1)
        XCTAssertEqual(snapshot.weekMuscleSets[.chest]?.direct, 4)
        XCTAssertLessThan(snapshot.recovery[.chest] ?? 1, 1)
        XCTAssertEqual(snapshot.grid(days: 30).last?.status, .partial)
    }

    func testCustomExerciseResolvesThroughLibrary() throws {
        let custom = CustomExercise(name: "Press Landmine a una mano", primary: .frontDelts, secondary: [.triceps],
                                    equipment: .barbell, pattern: .verticalPush, isCompound: true)
        context.insert(custom)
        try context.save()
        ExerciseLibrary.shared.reload(from: context)
        let resolved = try XCTUnwrap(ExerciseLibrary.shared.exercise(id: custom.exerciseID))
        XCTAssertTrue(resolved.isCustom)
        XCTAssertEqual(resolved.primary, .frontDelts)
        XCTAssertFalse(ExerciseLibrary.shared.search("landmine a una").isEmpty)
    }
}
