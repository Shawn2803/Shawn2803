import SwiftUI
import SwiftData
import OverloadKit

/// Texto de un récord según su tipo.
enum HomeRecordText {
    static func value(for entry: PersonalRecordEntry, settings: AppSettings) -> String {
        switch entry.kind {
        case .maxWeight, .estimatedOneRepMax:
            return settings.weightText(entry.value)
        case .repsAtWeight:
            let reps: Int = Int(entry.value)
            if let weight = entry.weight {
                return "\(settings.weightText(weight)) × \(reps)"
            }
            return "\(reps) reps"
        case .exerciseVolume, .sessionVolume:
            return settings.volumeText(entry.value)
        case .weeklyFrequency, .totalWorkouts:
            return "\(Int(entry.value))"
        }
    }

    static func subtitle(for entry: PersonalRecordEntry) -> String {
        if let name = entry.exerciseName { return name }
        switch entry.kind {
        case .sessionVolume: return String(localized: "Sesión completa")
        case .weeklyFrequency: return String(localized: "Entrenamientos por semana")
        case .totalWorkouts: return String(localized: "Entrenamientos")
        case .maxWeight, .repsAtWeight, .exerciseVolume, .estimatedOneRepMax: return ""
        }
    }
}

/// Récords recientes en scroll horizontal.
struct HomeRecordsSection: View {
    let records: [PersonalRecordEntry]
    let onShowAll: () -> Void

    var body: some View {
        if !records.isEmpty {
            VStack(alignment: .leading, spacing: OL.Space.m) {
                SectionHeader(title: String(localized: "Récords recientes"),
                              actionTitle: String(localized: "Ver todos"), action: onShowAll)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: OL.Space.m) {
                        ForEach(records, id: \.id) { entry in
                            Button(action: onShowAll) {
                                HomeRecordCard(entry: entry)
                            }
                            .buttonStyle(PressScaleStyle())
                        }
                    }
                }
            }
        }
    }
}

struct HomeRecordCard: View {
    let entry: PersonalRecordEntry

    @Environment(AppSettings.self) private var settings
    @Environment(\.accent) private var accent

    var body: some View {
        VStack(alignment: .leading, spacing: OL.Space.s) {
            HStack(spacing: 6) {
                Image(systemName: "trophy.fill")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(accent)
                OLLabel(entry.kind.name.localized)
            }
            Text(HomeRecordText.value(for: entry, settings: settings))
                .font(.olNumber(22))
                .foregroundStyle(OL.Palette.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Text(HomeRecordText.subtitle(for: entry))
                .font(.olCaption)
                .foregroundStyle(OL.Palette.textSecondary)
                .lineLimit(1)
            Text(entry.date.formatted(.dateTime.day().month(.abbreviated)))
                .font(.olCaption)
                .foregroundStyle(OL.Palette.textTertiary)
        }
        .padding(OL.Space.l)
        .frame(width: 172, alignment: .leading)
        .background(OL.Palette.surface, in: RoundedRectangle(cornerRadius: OL.Radius.card, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: OL.Radius.card, style: .continuous)
                .strokeBorder(OL.Palette.stroke.opacity(0.6), lineWidth: 1)
        )
    }
}

/// Mapa muscular compacto teñido por fatiga estimada.
struct HomeRecoverySection: View {
    let recovery: [MuscleGroup: Double]
    let hasSessions: Bool
    let onOpen: () -> Void

    var body: some View {
        if hasSessions {
            VStack(alignment: .leading, spacing: OL.Space.m) {
                SectionHeader(title: String(localized: "Recuperación muscular"),
                              actionTitle: String(localized: "Mapa"), action: onOpen)
                Button(action: onOpen) {
                    OLCard {
                        HStack(alignment: .center, spacing: OL.Space.l) {
                            MuscleMapPair(intensity: fatigue)
                                .frame(height: 150)
                                .allowsHitTesting(false)
                            HomeRecoveryList(items: leastRecovered)
                        }
                    }
                }
                .buttonStyle(PressScaleStyle())
            }
        }
    }

    /// Fatiga estimada = 1 − recuperación.
    private var fatigue: [MuscleGroup: Double] {
        var result: [MuscleGroup: Double] = [:]
        for (muscle, value) in recovery {
            let tired: Double = 1 - value
            if tired > 0.02 { result[muscle] = tired }
        }
        return result
    }

    private var leastRecovered: [HomeRecoveryItem] {
        let sorted = recovery.sorted { lhs, rhs in
            if lhs.value != rhs.value { return lhs.value < rhs.value }
            return lhs.key.rawValue < rhs.key.rawValue
        }
        return sorted.prefix(3).map { HomeRecoveryItem(muscle: $0.key, recovery: $0.value) }
    }
}

struct HomeRecoveryItem: Identifiable {
    let muscle: MuscleGroup
    let recovery: Double

    var id: String { muscle.rawValue }
}

struct HomeRecoveryList: View {
    let items: [HomeRecoveryItem]

    var body: some View {
        VStack(alignment: .leading, spacing: OL.Space.m) {
            HStack {
                OLLabel(String(localized: "Menos recuperados"))
                Spacer(minLength: 0)
            }
            ForEach(items) { item in
                row(item)
            }
            Text("Estimación a partir de tus series y del tiempo transcurrido.")
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(OL.Palette.textTertiary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func row(_ item: HomeRecoveryItem) -> some View {
        let percent: Int = Int((item.recovery * 100).rounded())
        return VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(item.muscle.name.localized)
                    .font(.olCaption)
                    .foregroundStyle(OL.Palette.textPrimary)
                    .lineLimit(1)
                Spacer(minLength: 4)
                Text(verbatim: "\(percent) %")
                    .font(.olNumber(13))
                    .foregroundStyle(OL.Palette.textSecondary)
            }
            ProgressBar(progress: item.recovery, height: 4)
        }
    }
}

/// Próximo entrenamiento del programa.
struct HomeNextWorkoutCard: View {
    let snapshot: TrainingSnapshot

    @Environment(\.accent) private var accent

    var body: some View {
        if let day = snapshot.nextDay, let date = snapshot.nextDate {
            OLCard {
                HStack(spacing: OL.Space.l) {
                    VStack(alignment: .leading, spacing: OL.Space.xs) {
                        OLLabel(String(localized: "Próximo entrenamiento"))
                        Text(day.name)
                            .font(.olBodyStrong)
                            .foregroundStyle(OL.Palette.textPrimary)
                            .lineLimit(2)
                        Text(detail(day))
                            .font(.olCaption)
                            .foregroundStyle(OL.Palette.textSecondary)
                    }
                    Spacer()
                    Text(whenText(date))
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(accent)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(accent.opacity(0.14), in: Capsule())
                }
            }
        }
    }

    private func detail(_ day: RoutineDay) -> String {
        let exercises: Int = day.exercises.count
        let sets: Int = day.totalSets
        return String(localized: "\(exercises) ejercicios · \(sets) series")
    }

    private func whenText(_ date: Date) -> String {
        let calendar: Calendar = snapshot.calendar
        let today: Date = calendar.startOfDay(for: snapshot.now)
        let days: Int = calendar.dateComponents([.day], from: today, to: calendar.startOfDay(for: date)).day ?? 0
        if days == 1 { return String(localized: "Mañana") }
        let text: String = date.formatted(.dateTime.weekday(.wide))
        return text.prefix(1).uppercased() + text.dropFirst()
    }
}

/// Constancia del último año.
struct HomeConsistencySection: View {
    let days: [CalendarDay]
    let onOpen: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: OL.Space.m) {
            SectionHeader(title: String(localized: "Constancia anual"),
                          actionTitle: String(localized: "Calendario"), action: onOpen)
            Button(action: onOpen) {
                OLCard {
                    VStack(alignment: .leading, spacing: OL.Space.m) {
                        ConsistencyGridView(days: days, rows: 7, spacing: 2)
                            .allowsHitTesting(false)
                        HStack {
                            ConsistencyLegend()
                            Spacer(minLength: 0)
                        }
                    }
                }
            }
            .buttonStyle(PressScaleStyle())
        }
    }
}
