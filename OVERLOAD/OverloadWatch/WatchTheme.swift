import SwiftUI
import OverloadKit

/// Constantes de diseño del reloj (no puede ver el sistema de diseño de la app).
enum WatchTheme {
    /// Acento por defecto de OVERLOAD ("volt").
    static let accent = Color(red: 0.776, green: 1.0, blue: 0.239)
    static let onAccent = Color(red: 0.04, green: 0.04, blue: 0.043)
    static let surface = Color(red: 0.118, green: 0.118, blue: 0.129)
    static let textSecondary = Color(red: 0.604, green: 0.604, blue: 0.627)

    static func numberFont(_ size: CGFloat) -> Font {
        .system(size: size, weight: .bold, design: .rounded).monospacedDigit()
    }

    static var labelFont: Font {
        .system(size: 10, weight: .semibold)
    }
}

enum WatchFormat {
    /// "80 kg × 8"
    static func setText(_ set: WatchWorkoutState.SetItem, unit: WeightUnit) -> String {
        "\(OverloadFormat.weight(set.weightKg, unit: unit)) × \(set.reps)"
    }

    /// Paso de la corona: 0,5 kg o 1 lb.
    static func step(for unit: WeightUnit) -> Double {
        unit == .kg ? 0.5 : 1
    }

    /// Peso en la unidad del usuario redondeado al paso de la corona.
    static func displayWeight(kilograms: Double, unit: WeightUnit) -> Double {
        let step: Double = WatchFormat.step(for: unit)
        let value: Double = unit.fromKilograms(kilograms)
        return (value / step).rounded() * step
    }
}
