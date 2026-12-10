import SwiftUI
import SwiftData
import OverloadKit

/// Bienvenida a pantalla completa: marca, propuesta de valor, configuración y comienzo.
@MainActor
struct OnboardingView: View {
    @Environment(\.modelContext) private var context
    @Environment(AppSettings.self) private var settings

    @State private var page: Int = 0

    private let pageCount: Int = 4

    init() {}

    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $page) {
                OnboardingBrandPage().tag(0)
                OnboardingValuePage().tag(1)
                OnboardingSetupPage().tag(2)
                OnboardingStartPage(onStart: finish, onDemo: finishWithDemo).tag(3)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            footer
        }
        .olScreenBackground()
        .environment(\.accent, settings.accent.adaptiveColor)
        .tint(settings.accent.adaptiveColor)
        .interactiveDismissDisabled()
    }

    private var footer: some View {
        VStack(spacing: OL.Space.l) {
            OnboardingDots(count: pageCount, current: page)
            if page < pageCount - 1 {
                PrimaryButton(title: String(localized: "Siguiente"), systemImage: "arrow.right", action: next)
            }
        }
        .padding(.horizontal, OL.Space.xl)
        .padding(.bottom, OL.Space.xl)
        .frame(minHeight: 110, alignment: .top)
    }

    private func next() {
        Haptics.tap()
        withAnimation(.easeInOut(duration: 0.3)) {
            page = min(pageCount - 1, page + 1)
        }
    }

    private func finish() {
        Haptics.success()
        settings.hasCompletedOnboarding = true
    }

    private func finishWithDemo() {
        DemoDataSeeder.seed(context: context)
        Haptics.success()
        settings.hasCompletedOnboarding = true
    }
}

/// Indicador de página.
struct OnboardingDots: View {
    let count: Int
    let current: Int

    @Environment(\.accent) private var accent

    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<count, id: \.self) { index in
                Capsule()
                    .fill(index == current ? accent : OL.Palette.surfaceRaised)
                    .frame(width: index == current ? 22 : 7, height: 7)
            }
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: current)
    }
}

// MARK: - Página 1: marca

struct OnboardingBrandPage: View {
    @State private var appeared: Bool = false

    var body: some View {
        VStack(spacing: OL.Space.xl) {
            Spacer()
            OnboardingAnimatedMark(appeared: appeared)
            VStack(spacing: OL.Space.m) {
                Text(verbatim: "OVERLOAD")
                    .font(.olDisplay(38))
                    .tracking(4)
                    .foregroundStyle(OL.Palette.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                Text("Cada serie cuenta. Cada semana, un poco más.")
                    .font(.olBody)
                    .foregroundStyle(OL.Palette.textSecondary)
                    .multilineTextAlignment(.center)
            }
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 12)
            .animation(.easeOut(duration: 0.5).delay(0.55), value: appeared)
            Spacer()
            Spacer()
        }
        .padding(.horizontal, OL.Space.xl)
        .onAppear { appeared = true }
    }
}

/// Las tres barras del logotipo crecen una tras otra: sobrecarga progresiva.
struct OnboardingAnimatedMark: View {
    let appeared: Bool

    @Environment(\.accent) private var accent

    private let size: CGFloat = 96

    var body: some View {
        HStack(alignment: .bottom, spacing: size * 0.14) {
            bar(height: 0.45, delay: 0.05)
            bar(height: 0.72, delay: 0.2)
            bar(height: 1, delay: 0.35)
        }
        .frame(height: size, alignment: .bottom)
    }

    private func bar(height: CGFloat, delay: Double) -> some View {
        let target: CGFloat = size * height
        return RoundedRectangle(cornerRadius: size * 0.08, style: .continuous)
            .fill(accent)
            .frame(width: size * 0.22, height: appeared ? target : size * 0.06)
            .animation(.spring(response: 0.55, dampingFraction: 0.62).delay(delay), value: appeared)
    }
}

// MARK: - Página 2: propuesta de valor

struct OnboardingValuePage: View {
    var body: some View {
        VStack(alignment: .leading, spacing: OL.Space.xl) {
            Spacer(minLength: OL.Space.l)
            Text("Entrena con datos, no con suposiciones")
                .font(.olDisplay(26))
                .foregroundStyle(OL.Palette.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
            VStack(alignment: .leading, spacing: OL.Space.l) {
                OnboardingFeatureRow(
                    icon: "hand.tap.fill",
                    title: String(localized: "Registro en un toque"),
                    detail: String(localized: "Tus series anteriores ya vienen cargadas. Completa cada serie con un toque y el descanso empieza solo.")
                )
                OnboardingFeatureRow(
                    icon: "chart.line.uptrend.xyaxis",
                    title: String(localized: "Sobrecarga progresiva explicada"),
                    detail: String(localized: "Sugerencias opcionales de peso y repeticiones, siempre con el motivo. Tú decides si las aplicas.")
                )
                OnboardingFeatureRow(
                    icon: "figure.arms.open",
                    title: String(localized: "Mapa muscular"),
                    detail: String(localized: "Volumen por músculo y recuperación estimada de un vistazo.")
                )
                OnboardingFeatureRow(
                    icon: "square.and.arrow.up.fill",
                    title: String(localized: "Tarjetas para compartir"),
                    detail: String(localized: "Entrenamientos, récords y constancia en tarjetas listas para tus historias.")
                )
            }
            Spacer()
        }
        .padding(.horizontal, OL.Space.xl)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct OnboardingFeatureRow: View {
    let icon: String
    let title: String
    let detail: String

    @Environment(\.accent) private var accent

    var body: some View {
        HStack(alignment: .top, spacing: OL.Space.l) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(accent)
                .frame(width: 44, height: 44)
                .background(accent.opacity(0.14), in: RoundedRectangle(cornerRadius: OL.Radius.tile, style: .continuous))
            VStack(alignment: .leading, spacing: 3) {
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
}

// MARK: - Página 3: configuración

struct OnboardingSetupPage: View {
    @Environment(AppSettings.self) private var settings

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: OL.Space.xl) {
                Text("Hazla tuya")
                    .font(.olDisplay(26))
                    .foregroundStyle(OL.Palette.textPrimary)
                nameField
                unitField
                goalField
                accentField
                Text("Podrás cambiar todo esto más tarde en Perfil.")
                    .font(.olCaption)
                    .foregroundStyle(OL.Palette.textTertiary)
            }
            .padding(.horizontal, OL.Space.xl)
            .padding(.top, OL.Space.xxl)
            .padding(.bottom, OL.Space.l)
        }
        .scrollDismissesKeyboard(.interactively)
    }

    private var nameField: some View {
        VStack(alignment: .leading, spacing: OL.Space.s) {
            OLLabel(String(localized: "Nombre (opcional)"))
            TextField("Tu nombre", text: settings.hsBinding(\.displayName))
                .font(.olBodyStrong)
                .textInputAutocapitalization(.words)
                .autocorrectionDisabled()
                .submitLabel(.done)
                .padding(.horizontal, OL.Space.l)
                .frame(height: 50)
                .background(OL.Palette.surface, in: RoundedRectangle(cornerRadius: OL.Radius.tile, style: .continuous))
        }
    }

    private var unitField: some View {
        VStack(alignment: .leading, spacing: OL.Space.s) {
            OLLabel(String(localized: "Unidad"))
            Picker("Unidad", selection: settings.hsBinding(\.unit)) {
                Text(verbatim: "kg").tag(WeightUnit.kg)
                Text(verbatim: "lb").tag(WeightUnit.lb)
            }
            .pickerStyle(.segmented)
        }
    }

    private var goalField: some View {
        VStack(alignment: .leading, spacing: OL.Space.s) {
            OLLabel(String(localized: "Objetivo"))
            HStack(spacing: OL.Space.s) {
                ForEach(TrainingGoal.allCases) { goal in
                    goalChip(goal)
                }
            }
        }
    }

    private func goalChip(_ goal: TrainingGoal) -> some View {
        Button {
            Haptics.tap()
            settings.goal = goal
        } label: {
            Chip(text: goal.name.localized, isSelected: settings.goal == goal)
        }
        .buttonStyle(PressScaleStyle())
    }

    private var accentField: some View {
        VStack(alignment: .leading, spacing: OL.Space.s) {
            OLLabel(String(localized: "Color de acento"))
            ProfileAccentSwatches(selection: settings.hsBinding(\.accent))
        }
    }
}

// MARK: - Página 4: empezar

struct OnboardingStartPage: View {
    let onStart: () -> Void
    let onDemo: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: OL.Space.xl) {
            Spacer()
            OverloadMark(size: 44)
            VStack(alignment: .leading, spacing: OL.Space.m) {
                Text("Todo listo")
                    .font(.olDisplay(30))
                    .foregroundStyle(OL.Palette.textPrimary)
                Text("Elige una rutina en la pestaña Entrenar y registra tu primera sesión. Tus datos se guardan en este dispositivo.")
                    .font(.olBody)
                    .foregroundStyle(OL.Palette.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            VStack(spacing: OL.Space.m) {
                PrimaryButton(title: String(localized: "Empezar"), systemImage: "bolt.fill", action: onStart)
                SecondaryButton(title: String(localized: "Explorar con datos de demostración"), systemImage: "sparkles", action: onDemo)
                Text("Los datos de demostración son ficticios, se marcan como tales y se eliminan en Perfil → Datos.")
                    .font(.olCaption)
                    .foregroundStyle(OL.Palette.textTertiary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer()
        }
        .padding(.horizontal, OL.Space.xl)
    }
}
