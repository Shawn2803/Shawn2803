import Foundation
import SwiftData
import OverloadKit

/// Acceso a datos de entrenamiento. Las consultas se filtran en memoria: los volúmenes de datos
/// de un usuario individual son pequeños y así se evita depender de predicados complejos.
struct WorkoutRepository {
    let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    // MARK: Sesiones

    func allSessions() -> [WorkoutSession] {
        let descriptor = FetchDescriptor<WorkoutSession>(sortBy: [SortDescriptor(\.startedAt, order: .reverse)])
        return (try? context.fetch(descriptor)) ?? []
    }

    /// Sesiones finalizadas, de la más reciente a la más antigua.
    func completedSessions() -> [WorkoutSession] {
        allSessions().filter { $0.endedAt != nil }
    }

    func activeSession() -> WorkoutSession? {
        allSessions().first { $0.endedAt == nil }
    }

    func session(id: UUID) -> WorkoutSession? {
        allSessions().first { $0.id == id }
    }

    func records() -> [SessionRecord] {
        completedSessions().map { $0.record }
    }

    /// Historial de un ejercicio (sesiones finalizadas), del más reciente al más antiguo.
    func history(for exerciseID: String, excluding sessionID: UUID? = nil) -> [ExerciseSessionRecord] {
        var result: [ExerciseSessionRecord] = []
        for session in completedSessions() where session.id != sessionID {
            for exercise in session.exercises where exercise.exerciseID == exerciseID {
                result.append(exercise.record)
            }
        }
        return result
    }

    /// Series de trabajo de la última vez que se hizo el ejercicio.
    func previousSets(for exerciseID: String, excluding sessionID: UUID? = nil) -> [SetRecord] {
        history(for: exerciseID, excluding: sessionID).first { !$0.workSets.isEmpty }?.workSets ?? []
    }

    /// Frecuencia semanal media del ejercicio en las últimas cuatro semanas.
    func weeklyFrequency(for exerciseID: String, now: Date = Date()) -> Double {
        let cutoff = now.addingTimeInterval(-28 * 86400)
        let count = history(for: exerciseID).filter { $0.date >= cutoff }.count
        return Double(count) / 4
    }

    // MARK: Programas

    func programs() -> [Program] {
        let descriptor = FetchDescriptor<Program>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)])
        return (try? context.fetch(descriptor)) ?? []
    }

    func activeProgram() -> Program? {
        programs().first { $0.isActive }
    }

    func activate(_ program: Program) {
        for other in programs() {
            other.isActive = other.id == program.id
        }
        program.startDate = Date()
        save()
    }

    // MARK: Ajustes por ejercicio

    func settings(for exerciseID: String) -> ExerciseSettings {
        let descriptor = FetchDescriptor<ExerciseSettings>()
        let all = (try? context.fetch(descriptor)) ?? []
        if let existing = all.first(where: { $0.exerciseID == exerciseID }) {
            return existing
        }
        let created = ExerciseSettings(exerciseID: exerciseID)
        created.increment = AppSettings.shared.unit == .kg ? 2.5 : WeightUnit.lb.toKilograms(5)
        context.insert(created)
        return created
    }

    // MARK: Cuerpo

    func measurements() -> [BodyMeasurement] {
        let descriptor = FetchDescriptor<BodyMeasurement>(sortBy: [SortDescriptor(\.date, order: .reverse)])
        return (try? context.fetch(descriptor)) ?? []
    }

    func latestBodyweight() -> Double? {
        measurements().first { $0.weight != nil }?.weight
    }

    // MARK: Récords

    func personalRecords() -> [PersonalRecordEntry] {
        let descriptor = FetchDescriptor<PersonalRecordEntry>(sortBy: [SortDescriptor(\.date, order: .reverse)])
        return (try? context.fetch(descriptor)) ?? []
    }

    func challenges() -> [Challenge] {
        let descriptor = FetchDescriptor<Challenge>(sortBy: [SortDescriptor(\.startDate, order: .reverse)])
        return (try? context.fetch(descriptor)) ?? []
    }

    func save() {
        do {
            try context.save()
        } catch {
            assertionFailure("No se pudo guardar: \(error)")
        }
    }
}
