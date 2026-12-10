import Foundation
import SwiftUI
import Observation
import OverloadKit

enum AppearanceMode: String, CaseIterable, Identifiable {
    case dark, light, system

    var id: String { rawValue }

    var colorScheme: ColorScheme? {
        switch self {
        case .dark: return .dark
        case .light: return .light
        case .system: return nil
        }
    }

    var name: L10n {
        switch self {
        case .dark: return L10n("Oscuro", "Dark")
        case .light: return L10n("Claro", "Light")
        case .system: return L10n("Sistema", "System")
        }
    }
}

/// Preferencias del usuario, persistidas en UserDefaults.
@Observable
final class AppSettings {
    static let shared = AppSettings()

    @ObservationIgnored private let defaults: UserDefaults

    var unit: WeightUnit { didSet { defaults.set(unit.rawValue, forKey: Keys.unit) } }
    var accent: AccentTheme { didSet { defaults.set(accent.rawValue, forKey: Keys.accent) } }
    var appearance: AppearanceMode { didSet { defaults.set(appearance.rawValue, forKey: Keys.appearance) } }
    var goal: TrainingGoal { didSet { defaults.set(goal.rawValue, forKey: Keys.goal) } }
    var displayName: String { didSet { defaults.set(displayName, forKey: Keys.displayName) } }
    var defaultRestSeconds: Int { didSet { defaults.set(defaultRestSeconds, forKey: Keys.defaultRest) } }
    var autoStartRest: Bool { didSet { defaults.set(autoStartRest, forKey: Keys.autoStartRest) } }
    var restNotifications: Bool { didSet { defaults.set(restNotifications, forKey: Keys.restNotifications) } }
    var hapticsEnabled: Bool { didSet { defaults.set(hapticsEnabled, forKey: Keys.haptics) } }
    var healthKitEnabled: Bool { didSet { defaults.set(healthKitEnabled, forKey: Keys.healthKit) } }
    var hasCompletedOnboarding: Bool { didSet { defaults.set(hasCompletedOnboarding, forKey: Keys.onboarding) } }
    var oneRepMaxFormula: OneRepMax.Formula { didSet { defaults.set(oneRepMaxFormula.rawValue, forKey: Keys.formula) } }
    /// Primer día de seguimiento para el calendario de constancia.
    var trackingStart: Date? {
        didSet {
            if let trackingStart {
                defaults.set(trackingStart.timeIntervalSince1970, forKey: Keys.trackingStart)
            } else {
                defaults.removeObject(forKey: Keys.trackingStart)
            }
        }
    }

    private enum Keys {
        static let unit = "settings.unit"
        static let accent = "settings.accent"
        static let appearance = "settings.appearance"
        static let goal = "settings.goal"
        static let displayName = "settings.displayName"
        static let defaultRest = "settings.defaultRest"
        static let autoStartRest = "settings.autoStartRest"
        static let restNotifications = "settings.restNotifications"
        static let haptics = "settings.haptics"
        static let healthKit = "settings.healthKit"
        static let onboarding = "settings.onboarding"
        static let formula = "settings.formula"
        static let trackingStart = "settings.trackingStart"
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        self.unit = WeightUnit(rawValue: defaults.string(forKey: Keys.unit) ?? "") ?? .kg
        self.accent = AccentTheme(rawValue: defaults.string(forKey: Keys.accent) ?? "") ?? .volt
        self.appearance = AppearanceMode(rawValue: defaults.string(forKey: Keys.appearance) ?? "") ?? .dark
        self.goal = TrainingGoal(rawValue: defaults.string(forKey: Keys.goal) ?? "") ?? .bulk
        self.displayName = defaults.string(forKey: Keys.displayName) ?? ""
        let rest = defaults.integer(forKey: Keys.defaultRest)
        self.defaultRestSeconds = rest > 0 ? rest : 120
        self.autoStartRest = defaults.object(forKey: Keys.autoStartRest) as? Bool ?? true
        self.restNotifications = defaults.object(forKey: Keys.restNotifications) as? Bool ?? true
        self.hapticsEnabled = defaults.object(forKey: Keys.haptics) as? Bool ?? true
        self.healthKitEnabled = defaults.bool(forKey: Keys.healthKit)
        self.hasCompletedOnboarding = defaults.bool(forKey: Keys.onboarding)
        self.oneRepMaxFormula = OneRepMax.Formula(rawValue: defaults.string(forKey: Keys.formula) ?? "") ?? .epley
        let start = defaults.double(forKey: Keys.trackingStart)
        self.trackingStart = start > 0 ? Date(timeIntervalSince1970: start) : nil
    }

    // MARK: Formato dependiente de la unidad

    func weightText(_ kilograms: Double) -> String {
        OverloadFormat.weight(kilograms, unit: unit)
    }

    func volumeText(_ kilograms: Double) -> String {
        OverloadFormat.volume(kilograms, unit: unit)
    }

    /// Valor numérico en la unidad del usuario, sin símbolo.
    func weightValueText(_ kilograms: Double) -> String {
        OverloadFormat.number(unit.fromKilograms(kilograms), maxDecimals: 1)
    }
}
