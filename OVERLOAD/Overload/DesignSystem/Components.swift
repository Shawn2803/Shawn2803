import SwiftUI
import OverloadKit

/// Tarjeta base de OVERLOAD.
struct OLCard<Content: View>: View {
    var padding: CGFloat = OL.Space.l
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(OL.Palette.surface, in: RoundedRectangle(cornerRadius: OL.Radius.card, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: OL.Radius.card, style: .continuous)
                    .strokeBorder(OL.Palette.stroke.opacity(0.6), lineWidth: 1)
            )
    }
}

/// Etiqueta en mayúsculas para encabezar métricas.
struct OLLabel: View {
    let text: String

    init(_ text: String) {
        self.text = text
    }

    var body: some View {
        Text(text.uppercased())
            .font(.olLabel)
            .tracking(1.2)
            .foregroundStyle(OL.Palette.textSecondary)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
    }
}

/// Encabezado de sección con acción opcional.
struct SectionHeader: View {
    let title: String
    var actionTitle: String?
    var action: (() -> Void)?

    @Environment(\.accent) private var accent

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .font(.olTitle)
                .foregroundStyle(OL.Palette.textPrimary)
            Spacer()
            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .font(.olCaption)
                    .foregroundStyle(accent)
            }
        }
    }
}

/// Métrica con número grande, unidad y variación opcional.
struct StatTile: View {
    let title: String
    let value: String
    var unit: String?
    /// Variación relativa (0.1 = +10 %).
    var change: Double?
    var compact: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: OL.Space.xs) {
            OLLabel(title)
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(value)
                    .font(.olNumber(compact ? 22 : 30))
                    .foregroundStyle(OL.Palette.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                if let unit {
                    Text(unit)
                        .font(.olCaption)
                        .foregroundStyle(OL.Palette.textSecondary)
                }
            }
            if let change {
                ChangeBadge(change: change)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// "+12 %" en verde o "−5 %" en rojo.
struct ChangeBadge: View {
    let change: Double

    var body: some View {
        HStack(spacing: 2) {
            Image(systemName: change >= 0 ? "arrow.up.right" : "arrow.down.right")
                .font(.system(size: 9, weight: .bold))
            Text(OverloadFormat.percentChange(change))
                .font(.system(size: 11, weight: .semibold).monospacedDigit())
        }
        .foregroundStyle(change >= 0 ? OL.Palette.positive : OL.Palette.negative)
    }
}

/// Botón principal a todo el ancho con el color de acento.
struct PrimaryButton: View {
    let title: String
    var systemImage: String?
    let action: () -> Void

    @Environment(\.accent) private var accent

    var body: some View {
        Button(action: action) {
            HStack(spacing: OL.Space.s) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .font(.system(size: 16, weight: .bold))
                }
                Text(title)
                    .font(.system(size: 16, weight: .bold).width(.expanded))
            }
            .foregroundStyle(OL.Palette.onAccent)
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background(accent, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(PressScaleStyle())
    }
}

/// Botón secundario con borde.
struct SecondaryButton: View {
    let title: String
    var systemImage: String?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: OL.Space.s) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .font(.system(size: 14, weight: .semibold))
                }
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
            }
            .foregroundStyle(OL.Palette.textPrimary)
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .background(OL.Palette.surfaceRaised, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(PressScaleStyle())
    }
}

struct PressScaleStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .opacity(configuration.isPressed ? 0.85 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

/// Chip de filtro o etiqueta.
struct Chip: View {
    let text: String
    var isSelected: Bool = false

    @Environment(\.accent) private var accent

    var body: some View {
        Text(text)
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(isSelected ? OL.Palette.onAccent : OL.Palette.textPrimary)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(isSelected ? accent : OL.Palette.surfaceRaised, in: Capsule())
    }
}

/// Anillo de progreso.
struct ProgressRing: View {
    /// 0…1
    let progress: Double
    var lineWidth: CGFloat = 8

    @Environment(\.accent) private var accent

    var body: some View {
        ZStack {
            Circle()
                .stroke(OL.Palette.surfaceRaised, lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: CGFloat(min(1, max(0, progress))))
                .stroke(accent, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.spring(response: 0.6, dampingFraction: 0.8), value: progress)
        }
    }
}

/// Barra de progreso lineal.
struct ProgressBar: View {
    let progress: Double
    var height: CGFloat = 6

    @Environment(\.accent) private var accent

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(OL.Palette.surfaceRaised)
                Capsule()
                    .fill(accent)
                    .frame(width: proxy.size.width * CGFloat(min(1, max(0, progress))))
            }
        }
        .frame(height: height)
    }
}

/// Estado vacío con icono, texto y acción opcional.
struct EmptyStateView: View {
    let systemImage: String
    let title: String
    let message: String
    var actionTitle: String?
    var action: (() -> Void)?

    var body: some View {
        VStack(spacing: OL.Space.m) {
            Image(systemName: systemImage)
                .font(.system(size: 34, weight: .semibold))
                .foregroundStyle(OL.Palette.textTertiary)
            Text(title)
                .font(.olBodyStrong)
                .foregroundStyle(OL.Palette.textPrimary)
            Text(message)
                .font(.olCaption)
                .foregroundStyle(OL.Palette.textSecondary)
                .multilineTextAlignment(.center)
            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .font(.olBodyStrong)
                    .padding(.top, OL.Space.xs)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, OL.Space.xl)
    }
}

/// Logotipo de OVERLOAD: tres barras ascendentes (sobrecarga progresiva) y la palabra.
struct OverloadMark: View {
    var size: CGFloat = 22
    var color: Color?

    @Environment(\.accent) private var accent

    var body: some View {
        HStack(alignment: .bottom, spacing: size * 0.14) {
            bar(height: 0.45)
            bar(height: 0.72)
            bar(height: 1)
        }
        .frame(height: size)
    }

    private func bar(height: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: size * 0.08, style: .continuous)
            .fill(color ?? accent)
            .frame(width: size * 0.22, height: size * height)
    }
}

struct OverloadWordmark: View {
    var size: CGFloat = 16
    var color: Color = OL.Palette.textPrimary
    var markColor: Color?

    var body: some View {
        HStack(alignment: .center, spacing: size * 0.4) {
            OverloadMark(size: size, color: markColor)
            Text("OVERLOAD")
                .font(.system(size: size, weight: .heavy).width(.expanded))
                .tracking(size * 0.12)
                .foregroundStyle(color)
        }
    }
}

extension View {
    /// Fondo estándar de pantalla.
    func olScreenBackground() -> some View {
        background(OL.Palette.background.ignoresSafeArea())
    }
}
