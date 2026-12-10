import SwiftUI
import SwiftData
import OverloadKit

/// Perfil: nombre y objetivo.
struct ProfileIdentitySection: View {
    @Environment(AppSettings.self) private var settings

    var body: some View {
        ProfileSection(title: String(localized: "Perfil")) {
            ProfileRow(title: String(localized: "Nombre")) {
                TextField("Tu nombre", text: settings.hsBinding(\.displayName))
                    .font(.olBodyStrong)
                    .multilineTextAlignment(.trailing)
                    .textInputAutocapitalization(.words)
                    .autocorrectionDisabled()
                    .submitLabel(.done)
            }
            ProfileDivider()
            ProfileRow(title: String(localized: "Objetivo")) {
                Picker("Objetivo", selection: settings.hsBinding(\.goal)) {
                    ForEach(TrainingGoal.allCases) { goal in
                        Text(goal.name.localized).tag(goal)
                    }
                }
                .pickerStyle(.menu)
            }
        }
    }
}

/// Unidades de peso.
struct ProfileUnitsSection: View {
    @Environment(AppSettings.self) private var settings

    var body: some View {
        ProfileSection(title: String(localized: "Unidades")) {
            Picker("Unidad de peso", selection: settings.hsBinding(\.unit)) {
                Text("Kilogramos (kg)").tag(WeightUnit.kg)
                Text("Libras (lb)").tag(WeightUnit.lb)
            }
            .pickerStyle(.segmented)
            ProfileNote(text: String(localized: "Los pesos se guardan siempre en kilogramos; cambiar la unidad solo cambia cómo se muestran."))
        }
    }
}

/// Apariencia: tema y color de acento.
struct ProfileAppearanceSection: View {
    @Environment(AppSettings.self) private var settings

    var body: some View {
        ProfileSection(title: String(localized: "Apariencia")) {
            Picker("Tema", selection: settings.hsBinding(\.appearance)) {
                ForEach(AppearanceMode.allCases) { mode in
                    Text(mode.name.localized).tag(mode)
                }
            }
            .pickerStyle(.segmented)
            ProfileDivider()
            Text("Color de acento")
                .font(.olBody)
                .foregroundStyle(OL.Palette.textPrimary)
            ProfileAccentSwatches(selection: settings.hsBinding(\.accent))
        }
    }
}

/// Entrenamiento: descanso y fórmula de 1RM.
struct ProfileTrainingSection: View {
    @Environment(AppSettings.self) private var settings

    var body: some View {
        ProfileSection(title: String(localized: "Entrenamiento")) {
            Stepper(value: settings.hsBinding(\.defaultRestSeconds), in: 30...600, step: 15) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Descanso por defecto")
                        .font(.olBody)
                        .foregroundStyle(OL.Palette.textPrimary)
                    Text(verbatim: OverloadFormat.timer(Double(settings.defaultRestSeconds)))
                        .font(.olNumber(17))
                        .foregroundStyle(OL.Palette.textSecondary)
                }
            }
            ProfileDivider()
            Toggle("Iniciar el descanso al completar una serie", isOn: settings.hsBinding(\.autoStartRest))
                .font(.olBody)
                .foregroundStyle(OL.Palette.textPrimary)
            ProfileDivider()
            ProfileRow(title: String(localized: "Fórmula de 1RM")) {
                Picker("Fórmula de 1RM", selection: settings.hsBinding(\.oneRepMaxFormula)) {
                    Text(verbatim: "Epley").tag(OneRepMax.Formula.epley)
                    Text(verbatim: "Brzycki").tag(OneRepMax.Formula.brzycki)
                }
                .pickerStyle(.menu)
            }
            ProfileNote(text: String(localized: "El 1RM es una estimación calculada a partir de tus series; pierde fiabilidad por encima de 12 repeticiones."))
        }
    }
}

/// Notificaciones de descanso y hápticos.
@MainActor
struct ProfileAlertsSection: View {
    @Environment(AppSettings.self) private var settings

    @State private var notificationsDenied: Bool = false

    var body: some View {
        ProfileSection(title: String(localized: "Notificaciones y hápticos")) {
            Toggle("Avisar al terminar el descanso", isOn: notificationsBinding)
                .font(.olBody)
                .foregroundStyle(OL.Palette.textPrimary)
            if notificationsDenied {
                ProfileNote(text: String(localized: "Las notificaciones están desactivadas para OVERLOAD. Actívalas en Ajustes de iOS → Notificaciones."))
            }
            ProfileDivider()
            Toggle("Vibración háptica", isOn: settings.hsBinding(\.hapticsEnabled))
                .font(.olBody)
                .foregroundStyle(OL.Palette.textPrimary)
        }
    }

    private var notificationsBinding: Binding<Bool> {
        Binding(
            get: { settings.restNotifications },
            set: { newValue in setNotifications(newValue) }
        )
    }

    private func setNotifications(_ isOn: Bool) {
        settings.restNotifications = isOn
        notificationsDenied = false
        guard isOn else { return }
        Task {
            let granted: Bool = await ServiceHub.shared.notifications.requestAuthorization()
            if !granted {
                settings.restNotifications = false
                notificationsDenied = true
            }
        }
    }
}

/// Apple Salud: qué se lee y qué se escribe.
@MainActor
struct ProfileHealthSection: View {
    @Environment(AppSettings.self) private var settings

    @State private var requestFailed: Bool = false

    var body: some View {
        let available: Bool = ServiceHub.shared.health.isAvailable
        ProfileSection(title: String(localized: "Apple Salud")) {
            Toggle("Conectar con Apple Salud", isOn: healthBinding)
                .font(.olBody)
                .foregroundStyle(OL.Palette.textPrimary)
                .disabled(!available)
            if !available {
                ProfileNote(text: String(localized: "Apple Salud no está disponible en este dispositivo."))
            }
            if requestFailed {
                ProfileNote(text: String(localized: "No se pudo obtener el permiso. Revísalo en Ajustes de iOS → Salud → Acceso a datos."))
            }
            ProfileDivider()
            healthLine(icon: "arrow.down.circle", title: String(localized: "Lee"),
                       detail: String(localized: "Frecuencia cardíaca, calorías activas, peso corporal y sueño."))
            healthLine(icon: "arrow.up.circle", title: String(localized: "Escribe"),
                       detail: String(localized: "Tus entrenamientos de fuerza y el peso corporal que registres en OVERLOAD."))
            ProfileNote(text: String(localized: "Los datos de Salud no salen de tu dispositivo y puedes revocar el acceso cuando quieras."))
        }
    }

    private func healthLine(icon: String, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: OL.Space.m) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(OL.Palette.textSecondary)
                .frame(width: 24)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.olBodyStrong)
                    .foregroundStyle(OL.Palette.textPrimary)
                Text(detail)
                    .font(.olCaption)
                    .foregroundStyle(OL.Palette.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var healthBinding: Binding<Bool> {
        Binding(
            get: { settings.healthKitEnabled },
            set: { newValue in setHealth(newValue) }
        )
    }

    private func setHealth(_ isOn: Bool) {
        settings.healthKitEnabled = isOn
        requestFailed = false
        guard isOn else { return }
        Task {
            let granted: Bool = await ServiceHub.shared.health.requestAuthorization()
            if !granted {
                settings.healthKitEnabled = false
                requestFailed = true
            }
        }
    }
}

/// Acerca de, privacidad y estimaciones.
struct ProfileAboutSection: View {
    var body: some View {
        ProfileSection(title: String(localized: "Acerca de")) {
            ProfileRow(title: String(localized: "Versión")) {
                Text(verbatim: versionText)
                    .font(.olNumber(15))
                    .foregroundStyle(OL.Palette.textSecondary)
            }
            ProfileDivider()
            block(title: String(localized: "Privacidad"),
                  text: String(localized: "Tus entrenamientos, mediciones y fotos de progreso se guardan localmente en este dispositivo. Las fotos y las mediciones corporales son privadas: nunca se comparten ni se publican automáticamente."))
            ProfileDivider()
            block(title: String(localized: "Estimaciones"),
                  text: String(localized: "El 1RM y la recuperación muscular son estimaciones basadas en tus registros, no mediciones fisiológicas. Úsalas como orientación, no como diagnóstico."))
            HStack {
                Spacer()
                OverloadWordmark(size: 12, color: OL.Palette.textTertiary)
                Spacer()
            }
            .padding(.top, OL.Space.s)
        }
    }

    private func block(title: String, text: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.olBodyStrong)
                .foregroundStyle(OL.Palette.textPrimary)
            ProfileNote(text: text)
        }
    }

    private var versionText: String {
        let info: [String: Any] = Bundle.main.infoDictionary ?? [:]
        let version: String = info["CFBundleShortVersionString"] as? String ?? "1.0"
        let build: String = info["CFBundleVersion"] as? String ?? "1"
        return "\(version) (\(build))"
    }
}
