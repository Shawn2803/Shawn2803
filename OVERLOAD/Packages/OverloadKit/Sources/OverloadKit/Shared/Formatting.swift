import Foundation

public enum OverloadFormat {
    /// "82,5" / "80" según la configuración regional.
    public static func number(_ value: Double, maxDecimals: Int = 1, locale: Locale = .current) -> String {
        let formatter = NumberFormatter()
        formatter.locale = locale
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = maxDecimals
        return formatter.string(from: NSNumber(value: value)) ?? String(value)
    }

    /// Peso almacenado en kg mostrado en la unidad elegida: "82,5 kg".
    public static func weight(_ kilograms: Double, unit: WeightUnit, locale: Locale = .current) -> String {
        "\(number(unit.fromKilograms(kilograms), maxDecimals: 1, locale: locale)) \(unit.symbol)"
    }

    /// Volumen sin decimales con separador de miles: "8.450 kg".
    public static func volume(_ kilograms: Double, unit: WeightUnit, locale: Locale = .current) -> String {
        "\(number(unit.fromKilograms(kilograms).rounded(), maxDecimals: 0, locale: locale)) \(unit.symbol)"
    }

    /// "01:24:35"
    public static func clock(_ seconds: Double) -> String {
        let total = max(0, Int(seconds.rounded()))
        let h = total / 3600
        let m = (total % 3600) / 60
        let s = total % 60
        return String(format: "%02d:%02d:%02d", h, m, s)
    }

    /// "1:30" para temporizadores de descanso.
    public static func timer(_ seconds: Double) -> String {
        let total = max(0, Int(seconds.rounded(.up)))
        return String(format: "%d:%02d", total / 60, total % 60)
    }

    /// "1 h 25 min" / "45 min"
    public static func duration(_ seconds: Double) -> String {
        let minutes = max(0, Int((seconds / 60).rounded()))
        let h = minutes / 60
        let m = minutes % 60
        if h > 0 { return m > 0 ? "\(h) h \(m) min" : "\(h) h" }
        return "\(m) min"
    }

    /// "+12 %" / "−5 %"
    public static func percentChange(_ ratio: Double) -> String {
        let value = Int((ratio * 100).rounded())
        if value > 0 { return "+\(value) %" }
        if value < 0 { return "−\(abs(value)) %" }
        return "0 %"
    }
}
