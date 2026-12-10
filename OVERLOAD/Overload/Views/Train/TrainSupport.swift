import SwiftUI
import SwiftData
import UIKit
import OverloadKit

/// Utilidades de formato y entrada compartidas por Entrenar, el registro y la biblioteca.
enum TrainFormat {
    /// Presets de descanso en segundos.
    static let restPresets: [Int] = [60, 90, 120, 180, 240]

    /// Acepta "82,5" y "82.5".
    static func parseDecimal(_ text: String) -> Double? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        let normalized = trimmed.replacingOccurrences(of: ",", with: ".")
        return Double(normalized)
    }

    static func parseInt(_ text: String) -> Int? {
        let digits = text.filter { $0.isNumber }
        guard !digits.isEmpty else { return nil }
        return Int(digits)
    }

    /// Texto editable de un valor (sin separador de miles): "82,5", "80", "" para cero.
    static func fieldText(_ value: Double) -> String {
        guard value > 0 else { return "" }
        let rounded = (value * 100).rounded() / 100
        var text = String(format: "%.2f", rounded)
        while text.hasSuffix("0") {
            text.removeLast()
        }
        if text.hasSuffix(".") {
            text.removeLast()
        }
        let separator = Locale.current.decimalSeparator ?? "."
        return text.replacingOccurrences(of: ".", with: separator)
    }

    /// "2" / "1,5"
    static func decimal(_ value: Double) -> String {
        OverloadFormat.number(value, maxDecimals: 1)
    }

    /// "8–12" o "10" si el rango es de un solo valor.
    static func repRange(_ minimum: Int, _ maximum: Int) -> String {
        minimum == maximum ? "\(minimum)" : "\(minimum)–\(maximum)"
    }

    /// "2:00"
    static func rest(_ seconds: Int) -> String {
        OverloadFormat.timer(Double(seconds))
    }

    /// Letra de la superserie (1 → A, 2 → B, 3 → C).
    static func supersetLetter(_ group: Int?) -> String? {
        guard let group else { return nil }
        switch group {
        case 1: return "A"
        case 2: return "B"
        case 3: return "C"
        default: return "\(group)"
        }
    }

    /// "80 kg × 10" o "10 reps" cuando no hay carga.
    static func setText(_ record: SetRecord, settings: AppSettings) -> String {
        if record.weight > 0 {
            return "\(settings.weightText(record.weight)) × \(record.reps)"
        }
        return String(localized: "\(record.reps) reps")
    }

    /// Resume las series agrupando por peso: "80 kg × 10, 9, 8 · 75 kg × 10".
    static func setsSummary(_ sets: [SetRecord], settings: AppSettings) -> String {
        var groups: [String] = []
        var currentWeight: Double?
        var currentReps: [String] = []
        for item in sets {
            if let weight = currentWeight, abs(weight - item.weight) < 0.01 {
                currentReps.append("\(item.reps)")
            } else {
                if let weight = currentWeight {
                    groups.append(groupText(weight: weight, reps: currentReps, settings: settings))
                }
                currentWeight = item.weight
                currentReps = ["\(item.reps)"]
            }
        }
        if let weight = currentWeight {
            groups.append(groupText(weight: weight, reps: currentReps, settings: settings))
        }
        return groups.joined(separator: " · ")
    }

    private static func groupText(weight: Double, reps: [String], settings: AppSettings) -> String {
        let list = reps.joined(separator: ", ")
        if weight > 0 {
            return "\(settings.weightText(weight)) × \(list)"
        }
        return String(localized: "\(list) reps")
    }

    @MainActor
    static func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

/// Días de la semana en orden lunes → domingo, con los enteros de `Calendar` (1 = domingo).
enum TrainWeekday {
    static let ordered: [Int] = [2, 3, 4, 5, 6, 7, 1]

    static func name(_ weekday: Int) -> String {
        switch weekday {
        case 2: return String(localized: "Lunes")
        case 3: return String(localized: "Martes")
        case 4: return String(localized: "Miércoles")
        case 5: return String(localized: "Jueves")
        case 6: return String(localized: "Viernes")
        case 7: return String(localized: "Sábado")
        default: return String(localized: "Domingo")
        }
    }

    static func shortName(_ weekday: Int) -> String {
        String(name(weekday).prefix(3)).uppercased()
    }
}

/// Exportación de una rutina como texto plano para compartir.
enum TrainRoutineExport {
    static func text(for program: Program) -> String {
        var lines: [String] = []
        lines.append("OVERLOAD · \(program.name)")
        var meta = String(localized: "\(program.weeks) semanas · \(program.days.count) días por semana")
        if !program.deloadWeeks.isEmpty {
            let weeks = program.deloadWeeks.sorted().map { "\($0)" }.joined(separator: ", ")
            meta += " · " + String(localized: "descarga en semana \(weeks)")
        }
        lines.append(meta)
        for day in program.sortedDays {
            lines.append("")
            lines.append("\(TrainWeekday.name(day.weekday).uppercased()) — \(day.name)")
            for item in day.sortedExercises {
                lines.append(line(for: item))
            }
        }
        return lines.joined(separator: "\n")
    }

    private static func line(for item: RoutineExercise) -> String {
        let name = ExerciseLibrary.shared.exercise(id: item.exerciseID)?.name.localized ?? item.exerciseID
        let range = TrainFormat.repRange(item.repMin, item.repMax)
        let rir = TrainFormat.decimal(item.targetRIR)
        let rest = TrainFormat.rest(item.restSeconds)
        var text = "• \(name) — \(item.targetSets) × \(range) · RIR \(rir) · " + String(localized: "descanso \(rest)")
        if let letter = TrainFormat.supersetLetter(item.supersetGroup) {
            text += " · " + String(localized: "superserie \(letter)")
        }
        if !item.notes.isEmpty {
            text += "\n  \(item.notes)"
        }
        return text
    }
}

/// Resumen corto de un ejercicio planificado: "3 × 8–12 · RIR 2 · 2:00".
enum TrainRoutineText {
    static func prescription(sets: Int, repMin: Int, repMax: Int, rir: Double, rest: Int) -> String {
        let range = TrainFormat.repRange(repMin, repMax)
        return "\(sets) × \(range) · RIR \(TrainFormat.decimal(rir)) · \(TrainFormat.rest(rest))"
    }

    static func exerciseName(_ id: String) -> String {
        ExerciseLibrary.shared.exercise(id: id)?.name.localized ?? id
    }

    static func muscles(_ muscles: [MuscleGroup], limit: Int = 3) -> String {
        muscles.prefix(limit).map { $0.name.localized }.joined(separator: " · ")
    }
}
