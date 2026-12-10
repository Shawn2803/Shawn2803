import Foundation
import SwiftData
import OverloadKit

/// Programa de entrenamiento de una o varias semanas (incluye semanas de descarga).
@Model
final class Program {
    var id: UUID = UUID()
    var name: String = ""
    var summary: String = ""
    var weeks: Int = 6
    /// Semanas de descarga (1 = primera semana).
    var deloadWeeks: [Int] = []
    var isActive: Bool = false
    var startDate: Date = Date()
    var createdAt: Date = Date()
    var templateID: String?
    @Relationship(deleteRule: .cascade, inverse: \RoutineDay.program)
    var days: [RoutineDay] = []

    init(name: String, summary: String = "", weeks: Int = 6, deloadWeeks: [Int] = [], templateID: String? = nil) {
        self.id = UUID()
        self.name = name
        self.summary = summary
        self.weeks = weeks
        self.deloadWeeks = deloadWeeks
        self.templateID = templateID
        self.startDate = Date()
        self.createdAt = Date()
    }

    var sortedDays: [RoutineDay] {
        days.sorted { lhs, rhs in
            if lhs.order != rhs.order { return lhs.order < rhs.order }
            return lhs.weekday < rhs.weekday
        }
    }

    /// Días de la semana con entrenamiento (1 = domingo … 7 = sábado).
    var trainingWeekdays: Set<Int> {
        Set(days.map { $0.weekday })
    }

    func day(forWeekday weekday: Int) -> RoutineDay? {
        sortedDays.first { $0.weekday == weekday }
    }

    /// Semana actual del programa (1…weeks), o `nil` si ya terminó.
    func currentWeek(on date: Date = Date(), calendar: Calendar = .current) -> Int? {
        let start = calendar.startOfDay(for: startDate)
        let days = calendar.dateComponents([.day], from: start, to: calendar.startOfDay(for: date)).day ?? 0
        let week = max(0, days) / 7 + 1
        return week <= weeks ? week : nil
    }

    func isDeloadWeek(on date: Date = Date(), calendar: Calendar = .current) -> Bool {
        guard let week = currentWeek(on: date, calendar: calendar) else { return false }
        return deloadWeeks.contains(week)
    }
}

/// Un día de entrenamiento dentro de un programa.
@Model
final class RoutineDay {
    var id: UUID = UUID()
    var name: String = ""
    /// 1 = domingo … 7 = sábado.
    var weekday: Int = 2
    var order: Int = 0
    var program: Program?
    @Relationship(deleteRule: .cascade, inverse: \RoutineExercise.day)
    var exercises: [RoutineExercise] = []

    init(name: String, weekday: Int, order: Int) {
        self.id = UUID()
        self.name = name
        self.weekday = weekday
        self.order = order
    }

    var sortedExercises: [RoutineExercise] {
        exercises.sorted { $0.order < $1.order }
    }

    /// Grupos musculares principales del día, ordenados por número de series.
    var muscles: [MuscleGroup] {
        var counts: [MuscleGroup: Int] = [:]
        for item in exercises {
            guard let definition = ExerciseLibrary.shared.exercise(id: item.exerciseID) else { continue }
            counts[definition.primary, default: 0] += item.targetSets
        }
        return counts.sorted { lhs, rhs in
            if lhs.value != rhs.value { return lhs.value > rhs.value }
            return lhs.key.rawValue < rhs.key.rawValue
        }.map { $0.key }
    }

    var totalSets: Int {
        exercises.reduce(0) { $0 + $1.targetSets }
    }
}

/// Un ejercicio planificado dentro de un día de rutina.
@Model
final class RoutineExercise {
    var id: UUID = UUID()
    var exerciseID: String = ""
    var order: Int = 0
    var targetSets: Int = 3
    var repMin: Int = 8
    var repMax: Int = 12
    var targetRIR: Double = 2
    var restSeconds: Int = 120
    var notes: String = ""
    /// Ejercicios con el mismo número forman una superserie.
    var supersetGroup: Int?
    var day: RoutineDay?

    init(exerciseID: String, order: Int, targetSets: Int = 3, repMin: Int = 8, repMax: Int = 12,
         targetRIR: Double = 2, restSeconds: Int = 120) {
        self.id = UUID()
        self.exerciseID = exerciseID
        self.order = order
        self.targetSets = targetSets
        self.repMin = repMin
        self.repMax = repMax
        self.targetRIR = targetRIR
        self.restSeconds = restSeconds
    }
}

extension Program {
    /// Crea un programa (sin insertar) a partir de una plantilla predefinida.
    static func make(from template: RoutineTemplate) -> Program {
        let program = Program(
            name: template.name.localized,
            summary: template.summary.localized,
            weeks: template.weeks,
            deloadWeeks: template.deloadWeeks,
            templateID: template.id
        )
        var dayIndex = 0
        for templateDay in template.days {
            let day = RoutineDay(name: templateDay.name.localized, weekday: templateDay.weekday, order: dayIndex)
            var itemIndex = 0
            for item in templateDay.items {
                let exercise = RoutineExercise(
                    exerciseID: item.exerciseID, order: itemIndex, targetSets: item.sets,
                    repMin: item.repMin, repMax: item.repMax, targetRIR: item.rir, restSeconds: item.restSeconds
                )
                day.exercises.append(exercise)
                itemIndex += 1
            }
            program.days.append(day)
            dayIndex += 1
        }
        return program
    }

    /// Copia profunda del programa (para duplicar rutinas).
    func duplicate(named newName: String) -> Program {
        let copy = Program(name: newName, summary: summary, weeks: weeks, deloadWeeks: deloadWeeks, templateID: templateID)
        for day in sortedDays {
            let newDay = RoutineDay(name: day.name, weekday: day.weekday, order: day.order)
            for item in day.sortedExercises {
                let newItem = RoutineExercise(
                    exerciseID: item.exerciseID, order: item.order, targetSets: item.targetSets,
                    repMin: item.repMin, repMax: item.repMax, targetRIR: item.targetRIR, restSeconds: item.restSeconds
                )
                newItem.notes = item.notes
                newItem.supersetGroup = item.supersetGroup
                newDay.exercises.append(newItem)
            }
            copy.days.append(newDay)
        }
        return copy
    }
}
