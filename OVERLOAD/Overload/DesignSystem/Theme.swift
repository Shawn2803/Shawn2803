import SwiftUI
import UIKit
import OverloadKit

extension Color {
    /// Color a partir de un entero hexadecimal 0xRRGGBB.
    init(hex: UInt32, opacity: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: opacity
        )
    }

    /// Color a partir de una cadena "RRGGBB".
    init(hexString: String) {
        let cleaned = hexString.replacingOccurrences(of: "#", with: "")
        let value = UInt32(cleaned, radix: 16) ?? 0xC6FF3D
        self.init(hex: value)
    }

    /// Color adaptable a modo claro y oscuro.
    static func adaptive(dark: UInt32, light: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            let hex = traits.userInterfaceStyle == .light ? light : dark
            return UIColor(
                red: CGFloat((hex >> 16) & 0xFF) / 255,
                green: CGFloat((hex >> 8) & 0xFF) / 255,
                blue: CGFloat(hex & 0xFF) / 255,
                alpha: 1
            )
        })
    }
}

/// Colores de acento disponibles. `volt` es la identidad por defecto de OVERLOAD.
enum AccentTheme: String, CaseIterable, Identifiable {
    case volt, ember, ice, violet, crimson, mono

    var id: String { rawValue }

    var hex: UInt32 {
        switch self {
        case .volt: return 0xC6FF3D
        case .ember: return 0xFF7A1A
        case .ice: return 0x4DD8FF
        case .violet: return 0xA78BFA
        case .crimson: return 0xFF4D5E
        case .mono: return 0xF2F2F0
        }
    }

    var hexString: String {
        String(format: "%06X", hex)
    }

    var color: Color { Color(hex: hex) }

    /// En modo claro el acento se oscurece para mantener contraste.
    var adaptiveColor: Color {
        switch self {
        case .volt: return Color.adaptive(dark: 0xC6FF3D, light: 0x5E8F00)
        case .ember: return Color.adaptive(dark: 0xFF7A1A, light: 0xD95F00)
        case .ice: return Color.adaptive(dark: 0x4DD8FF, light: 0x0086B3)
        case .violet: return Color.adaptive(dark: 0xA78BFA, light: 0x6D4AE0)
        case .crimson: return Color.adaptive(dark: 0xFF4D5E, light: 0xD4283A)
        case .mono: return Color.adaptive(dark: 0xF2F2F0, light: 0x1A1A1C)
        }
    }

    var name: String {
        switch self {
        case .volt: return "Volt"
        case .ember: return "Ember"
        case .ice: return "Ice"
        case .violet: return "Violet"
        case .crimson: return "Crimson"
        case .mono: return "Mono"
        }
    }
}

/// Tokens de diseño de OVERLOAD.
enum OL {
    enum Palette {
        static let background = Color.adaptive(dark: 0x0A0A0B, light: 0xF4F4F2)
        static let surface = Color.adaptive(dark: 0x151517, light: 0xFFFFFF)
        static let surfaceRaised = Color.adaptive(dark: 0x1E1E21, light: 0xEDEDEA)
        static let stroke = Color.adaptive(dark: 0x2A2A2E, light: 0xDCDCD8)
        static let textPrimary = Color.adaptive(dark: 0xF5F5F3, light: 0x0E0E10)
        static let textSecondary = Color.adaptive(dark: 0x9A9AA0, light: 0x5C5C62)
        static let textTertiary = Color.adaptive(dark: 0x5E5E64, light: 0x9A9AA0)
        static let positive = Color.adaptive(dark: 0x5BE38A, light: 0x1E9E4E)
        static let negative = Color.adaptive(dark: 0xFF5A5F, light: 0xD4283A)
        static let warning = Color.adaptive(dark: 0xFFB020, light: 0xB87400)
        /// Texto sobre el color de acento.
        static let onAccent = Color(hex: 0x0A0A0B)
    }

    enum Space {
        static let xs: CGFloat = 4
        static let s: CGFloat = 8
        static let m: CGFloat = 12
        static let l: CGFloat = 16
        static let xl: CGFloat = 24
        static let xxl: CGFloat = 32
    }

    enum Radius {
        static let chip: CGFloat = 10
        static let tile: CGFloat = 14
        static let card: CGFloat = 22
    }
}

// MARK: - Tipografía (SF Pro)

extension Font {
    /// Números grandes de estadísticas: SF Pro redondeada con dígitos monoespaciados.
    static func olNumber(_ size: CGFloat, weight: Font.Weight = .bold) -> Font {
        .system(size: size, weight: weight, design: .rounded).monospacedDigit()
    }

    /// Títulos de marca: SF Pro expandida y pesada.
    static func olDisplay(_ size: CGFloat) -> Font {
        .system(size: size, weight: .heavy).width(.expanded)
    }

    /// Etiquetas en mayúsculas con tracking.
    static var olLabel: Font {
        .system(size: 11, weight: .semibold).width(.expanded)
    }

    static var olBody: Font { .system(size: 15, weight: .regular) }
    static var olBodyStrong: Font { .system(size: 15, weight: .semibold) }
    static var olCaption: Font { .system(size: 12, weight: .medium) }
    static var olTitle: Font { .system(size: 20, weight: .bold) }
}

// MARK: - Entorno

private struct AccentKey: EnvironmentKey {
    static let defaultValue: Color = AccentTheme.volt.adaptiveColor
}

extension EnvironmentValues {
    /// Color de acento elegido por el usuario.
    var accent: Color {
        get { self[AccentKey.self] }
        set { self[AccentKey.self] = newValue }
    }
}

// MARK: - Hápticos

enum Haptics {
    private static var enabled: Bool { AppSettings.shared.hapticsEnabled }

    static func tap() {
        guard enabled else { return }
        UISelectionFeedbackGenerator().selectionChanged()
    }

    static func impact() {
        guard enabled else { return }
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }

    static func success() {
        guard enabled else { return }
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    static func warning() {
        guard enabled else { return }
        UINotificationFeedbackGenerator().notificationOccurred(.warning)
    }

    static func restFinished() {
        guard enabled else { return }
        let generator = UIImpactFeedbackGenerator(style: .heavy)
        generator.impactOccurred()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
            generator.impactOccurred()
        }
    }

    /// Patrón de celebración para récords y fin de entrenamiento.
    static func celebrate() {
        guard enabled else { return }
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            UIImpactFeedbackGenerator(style: .rigid).impactOccurred()
        }
    }
}
