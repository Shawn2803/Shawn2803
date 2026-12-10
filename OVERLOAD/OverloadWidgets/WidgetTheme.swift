import SwiftUI
import WidgetKit
import OverloadKit

/// Constantes de diseño de la extensión (no puede ver el sistema de diseño de la app).
enum WidgetTheme {
    static let background = Color(red: 0.04, green: 0.04, blue: 0.043)
    static let surface = Color(red: 0.118, green: 0.118, blue: 0.129)
    static let track = Color(red: 0.165, green: 0.165, blue: 0.18)
    static let textPrimary = Color(red: 0.96, green: 0.96, blue: 0.953)
    static let textSecondary = Color(red: 0.604, green: 0.604, blue: 0.627)
    static let textTertiary = Color(red: 0.42, green: 0.42, blue: 0.445)
    static let negative = Color(red: 1.0, green: 0.353, blue: 0.373)
    static let onAccent = Color(red: 0.04, green: 0.04, blue: 0.043)

    /// Color a partir de "RRGGBB" (con o sin "#"). Si no es válido usa el acento por defecto.
    static func accent(hex: String) -> Color {
        let cleaned: String = hex.replacingOccurrences(of: "#", with: "")
        let value: UInt64 = UInt64(cleaned, radix: 16) ?? 0xC6FF3D
        let red: Double = Double((value >> 16) & 0xFF) / 255
        let green: Double = Double((value >> 8) & 0xFF) / 255
        let blue: Double = Double(value & 0xFF) / 255
        return Color(.sRGB, red: red, green: green, blue: blue, opacity: 1)
    }

    static func displayFont(_ size: CGFloat) -> Font {
        .system(size: size, weight: .heavy).width(.expanded)
    }

    static func numberFont(_ size: CGFloat) -> Font {
        .system(size: size, weight: .bold, design: .rounded).monospacedDigit()
    }

    static var labelFont: Font {
        .system(size: 10, weight: .semibold).width(.expanded)
    }

    static var captionFont: Font {
        .system(size: 12, weight: .medium)
    }
}

/// Etiqueta en mayúsculas con tracking.
struct WidgetLabel: View {
    let title: LocalizedStringKey
    var color: Color = WidgetTheme.textSecondary

    init(_ title: LocalizedStringKey, color: Color = WidgetTheme.textSecondary) {
        self.title = title
        self.color = color
    }

    var body: some View {
        Text(title)
            .font(WidgetTheme.labelFont)
            .textCase(.uppercase)
            .tracking(1.2)
            .foregroundStyle(color)
            .lineLimit(1)
    }
}

/// Anillo de progreso.
struct WidgetRing: View {
    let progress: Double
    let tint: Color
    var lineWidth: CGFloat = 8

    var body: some View {
        let clamped: Double = min(1, max(0, progress))
        ZStack {
            Circle()
                .stroke(WidgetTheme.track, lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: CGFloat(clamped))
                .stroke(tint, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
        .padding(lineWidth / 2)
    }
}

/// Estado vacío honesto: aún no hay datos compartidos por la app.
struct WidgetEmptyView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(verbatim: "OVERLOAD")
                .font(WidgetTheme.displayFont(12))
                .foregroundStyle(WidgetTheme.textPrimary)
            Spacer(minLength: 0)
            Text("Abre OVERLOAD para empezar")
                .font(WidgetTheme.captionFont)
                .foregroundStyle(WidgetTheme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}

/// Fondo del widget según la familia (las de pantalla de bloqueo no llevan fondo propio).
struct WidgetBackgroundModifier: ViewModifier {
    @Environment(\.widgetFamily) private var family

    func body(content: Content) -> some View {
        content.containerBackground(for: .widget) {
            background
        }
    }

    @ViewBuilder
    private var background: some View {
        switch family {
        case .accessoryCircular:
            AccessoryWidgetBackground()
        case .accessoryRectangular, .accessoryInline:
            Color.clear
        default:
            WidgetTheme.background
        }
    }
}

extension View {
    func overloadWidgetBackground() -> some View {
        modifier(WidgetBackgroundModifier())
    }
}

enum WidgetFormat {
    /// "Hoy", "Mañana" o el nombre del día de la semana.
    static func dayLabel(for date: Date, relativeTo now: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDate(date, inSameDayAs: now) {
            return String(localized: "Hoy")
        }
        if let tomorrow = calendar.date(byAdding: .day, value: 1, to: now), calendar.isDate(date, inSameDayAs: tomorrow) {
            return String(localized: "Mañana")
        }
        let formatter = DateFormatter()
        formatter.locale = Locale.current
        formatter.setLocalizedDateFormatFromTemplate("EEEE")
        return formatter.string(from: date).capitalized
    }

    /// "+0,6 kg" / "−0,4 kg" en la unidad del usuario.
    static func signedWeight(_ kilograms: Double, unit: WeightUnit) -> String {
        let value: Double = unit.fromKilograms(kilograms)
        let magnitude: String = OverloadFormat.number(abs(value), maxDecimals: 1)
        let sign: String = value > 0.049 ? "+" : (value < -0.049 ? "−" : "")
        return "\(sign)\(magnitude) \(unit.symbol)"
    }
}
