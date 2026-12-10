import Foundation
import SwiftData
import OverloadKit

/// Ejercicio creado por el usuario.
@Model
final class CustomExercise {
    var id: UUID = UUID()
    /// Identificador usado en las sesiones ("custom_<uuid>").
    var exerciseID: String = ""
    var name: String = ""
    var primaryRaw: String = MuscleGroup.chest.rawValue
    var secondaryRaw: [String] = []
    var equipmentRaw: String = Equipment.barbell.rawValue
    var patternRaw: String = MovementPattern.horizontalPush.rawValue
    var isCompound: Bool = false
    var notes: String = ""
    /// Nombre del archivo de foto o vídeo propio guardado por `PhotoStore` (opcional).
    var mediaFilename: String?
    var createdAt: Date = Date()

    init(name: String, primary: MuscleGroup, secondary: [MuscleGroup], equipment: Equipment,
         pattern: MovementPattern, isCompound: Bool, notes: String = "") {
        let uuid = UUID()
        self.id = uuid
        self.exerciseID = "custom_\(uuid.uuidString.lowercased())"
        self.name = name
        self.primaryRaw = primary.rawValue
        self.secondaryRaw = secondary.map { $0.rawValue }
        self.equipmentRaw = equipment.rawValue
        self.patternRaw = pattern.rawValue
        self.isCompound = isCompound
        self.notes = notes
        self.createdAt = Date()
    }

    var definition: ExerciseDefinition {
        ExerciseDefinition(
            id: exerciseID,
            name: L10n(name, name),
            primary: MuscleGroup(rawValue: primaryRaw) ?? .chest,
            secondary: secondaryRaw.compactMap { MuscleGroup(rawValue: $0) },
            equipment: Equipment(rawValue: equipmentRaw) ?? .barbell,
            pattern: MovementPattern(rawValue: patternRaw) ?? .horizontalPush,
            difficulty: .intermediate,
            isCompound: isCompound,
            summary: L10n(notes, notes),
            isCustom: true
        )
    }
}

/// Preferencias de progresión por ejercicio (incremento mínimo, rango, descanso, notas).
@Model
final class ExerciseSettings {
    var exerciseID: String = ""
    /// Incremento mínimo de carga disponible, en kilogramos.
    var increment: Double = 2.5
    var repMin: Int = 8
    var repMax: Int = 12
    var targetRIR: Double = 2
    var restSeconds: Int = 120
    var notes: String = ""

    init(exerciseID: String) {
        self.exerciseID = exerciseID
    }

    func config(targetSets: Int = 3) -> ProgressionConfig {
        ProgressionConfig(repMin: repMin, repMax: repMax, targetRIR: targetRIR, increment: increment, targetSets: targetSets)
    }
}
