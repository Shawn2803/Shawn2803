import SwiftUI
import SwiftData
import OverloadKit

extension AppSettings {
    /// `Binding` hacia una preferencia (evita depender de `@Bindable` en cada subvista).
    func hsBinding<Value>(_ keyPath: ReferenceWritableKeyPath<AppSettings, Value>) -> Binding<Value> {
        Binding(
            get: { self[keyPath: keyPath] },
            set: { newValue in self[keyPath: keyPath] = newValue }
        )
    }
}

/// Perfil y ajustes.
@MainActor
struct ProfileView: View {
    @Environment(\.modelContext) private var context
    @Environment(AppSettings.self) private var settings
    @Environment(WorkoutManager.self) private var workout

    @State private var snapshot: TrainingSnapshot?
    @State private var totalVolume: Double = 0

    init() {}

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: OL.Space.l) {
                    ProfileHeaderCard(snapshot: snapshot, totalVolume: totalVolume)
                    ProfileIdentitySection()
                    ProfileUnitsSection()
                    ProfileAppearanceSection()
                    ProfileTrainingSection()
                    ProfileAlertsSection()
                    ProfileHealthSection()
                    ProfileDataSection(onDataChanged: refresh)
                    ProfileAboutSection()
                }
                .padding(OL.Space.l)
            }
            .scrollDismissesKeyboard(.interactively)
            .olScreenBackground()
            .navigationTitle("Perfil")
        }
        .onAppear(perform: refresh)
        .onChange(of: workout.lastSummary) { _, _ in refresh() }
        .onChange(of: workout.isActive) { _, _ in refresh() }
    }

    private func refresh() {
        let current: TrainingSnapshot = StatsService.snapshot(context: context)
        var volume: Double = 0
        for session in current.sessions {
            volume += current.volume(of: session)
        }
        snapshot = current
        totalVolume = volume
    }
}

/// Avatar con iniciales, nombre y estadísticas de por vida.
struct ProfileHeaderCard: View {
    let snapshot: TrainingSnapshot?
    let totalVolume: Double

    @Environment(AppSettings.self) private var settings
    @Environment(\.accent) private var accent

    var body: some View {
        OLCard(padding: OL.Space.xl) {
            VStack(alignment: .leading, spacing: OL.Space.l) {
                identity
                stats
            }
        }
    }

    private var identity: some View {
        HStack(spacing: OL.Space.l) {
            Text(verbatim: initials)
                .font(.system(size: 24, weight: .heavy).width(.expanded))
                .foregroundStyle(OL.Palette.onAccent)
                .frame(width: 68, height: 68)
                .background(accent, in: Circle())
            VStack(alignment: .leading, spacing: 4) {
                Text(displayName)
                    .font(.olDisplay(22))
                    .foregroundStyle(OL.Palette.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Text(settings.goal.name.localized)
                    .font(.olCaption)
                    .foregroundStyle(OL.Palette.textSecondary)
            }
            Spacer(minLength: 0)
        }
    }

    private var stats: some View {
        let volume: String = OverloadFormat.number(settings.unit.fromKilograms(totalVolume).rounded(), maxDecimals: 0)
        return HStack(alignment: .top, spacing: OL.Space.m) {
            StatTile(title: String(localized: "Entrenamientos"), value: "\(snapshot?.totalWorkouts ?? 0)", compact: true)
            StatTile(title: String(localized: "Volumen total"), value: volume, unit: settings.unit.symbol, compact: true)
            StatTile(title: String(localized: "Racha"), value: "\(snapshot?.streak ?? 0)", compact: true)
        }
    }

    private var displayName: String {
        let name: String = settings.displayName.trimmingCharacters(in: .whitespacesAndNewlines)
        return name.isEmpty ? String(localized: "Atleta") : name
    }

    private var initials: String {
        let name: String = settings.displayName.trimmingCharacters(in: .whitespacesAndNewlines)
        let parts: [Substring] = name.split(separator: " ").prefix(2).map { $0 }
        let letters: String = parts.compactMap { $0.first }.map { String($0) }.joined()
        return letters.isEmpty ? "OL" : letters.uppercased()
    }
}

// MARK: - Piezas de ajustes

/// Sección de ajustes: título + tarjeta.
struct ProfileSection<Content: View>: View {
    let title: String
    @ViewBuilder var content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: OL.Space.s) {
            OLLabel(title)
                .padding(.leading, OL.Space.xs)
            OLCard {
                VStack(alignment: .leading, spacing: OL.Space.m) {
                    content()
                }
            }
        }
    }
}

/// Fila con título a la izquierda y control a la derecha.
struct ProfileRow<Trailing: View>: View {
    let title: String
    @ViewBuilder var trailing: () -> Trailing

    var body: some View {
        HStack(spacing: OL.Space.m) {
            Text(title)
                .font(.olBody)
                .foregroundStyle(OL.Palette.textPrimary)
            Spacer(minLength: OL.Space.s)
            trailing()
        }
        .frame(minHeight: 32)
    }
}

struct ProfileNote: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.olCaption)
            .foregroundStyle(OL.Palette.textSecondary)
            .fixedSize(horizontal: false, vertical: true)
    }
}

struct ProfileDivider: View {
    var body: some View {
        Divider().overlay(OL.Palette.stroke)
    }
}

/// Muestras de color de acento.
struct ProfileAccentSwatches: View {
    @Binding var selection: AccentTheme

    var body: some View {
        HStack(spacing: OL.Space.m) {
            ForEach(AccentTheme.allCases) { theme in
                swatch(theme)
            }
            Spacer(minLength: 0)
        }
    }

    private func swatch(_ theme: AccentTheme) -> some View {
        let isSelected: Bool = theme == selection
        return Button {
            Haptics.tap()
            selection = theme
        } label: {
            Circle()
                .fill(theme.adaptiveColor)
                .frame(width: 30, height: 30)
                .padding(4)
                .overlay(
                    Circle().strokeBorder(isSelected ? OL.Palette.textPrimary : Color.clear, lineWidth: 2)
                )
        }
        .buttonStyle(PressScaleStyle())
        .accessibilityLabel(Text(verbatim: theme.name))
    }
}
