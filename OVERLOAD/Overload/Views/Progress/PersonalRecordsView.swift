import SwiftUI
import SwiftData
import OverloadKit

/// Grupo de récords (globales o de un ejercicio).
struct RecordsGroup: Identifiable {
    let id: String
    let title: String
    let entries: [PersonalRecordEntry]
}

/// Récord que se va a compartir como tarjeta.
struct RecordsShareItem: Identifiable {
    let id: UUID
    let record: PersonalRecord
    let exerciseName: String
}

/// Formato de los valores de un récord según su tipo.
enum RecordsFormat {
    static func value(_ entry: PersonalRecordEntry, settings: AppSettings) -> String {
        switch entry.kind {
        case .maxWeight:
            return settings.weightText(entry.value)
        case .repsAtWeight:
            let reps: Int = Int(entry.value.rounded())
            let weight: String = settings.weightText(entry.weight ?? 0)
            return String(localized: "\(reps) reps con \(weight)")
        case .exerciseVolume, .sessionVolume:
            return settings.volumeText(entry.value)
        case .estimatedOneRepMax:
            return settings.weightText(entry.value)
        case .weeklyFrequency:
            let count: Int = Int(entry.value.rounded())
            return String(localized: "\(count) por semana")
        case .totalWorkouts:
            let count: Int = Int(entry.value.rounded())
            return String(localized: "\(count) entrenamientos")
        }
    }

    static func kindName(_ kind: PersonalRecordKind) -> String {
        if kind == .estimatedOneRepMax {
            return String(localized: "Mejor 1RM estimado")
        }
        return kind.name.localized
    }

    /// Mejora respecto al récord anterior, p. ej. "+2,5 kg".
    static func improvement(_ entry: PersonalRecordEntry, settings: AppSettings) -> String? {
        guard let previous = entry.previousValue, previous > 0 else { return nil }
        let delta: Double = entry.value - previous
        guard delta > 0 else { return nil }
        switch entry.kind {
        case .maxWeight, .estimatedOneRepMax:
            let shown: Double = settings.unit.fromKilograms(delta)
            return "\(ProgressFormat.signed(shown)) \(settings.unit.symbol)"
        case .exerciseVolume, .sessionVolume:
            let shown: Double = settings.unit.fromKilograms(delta).rounded()
            return "\(ProgressFormat.signed(shown, maxDecimals: 0)) \(settings.unit.symbol)"
        case .repsAtWeight:
            let reps: Int = Int(delta.rounded())
            return String(localized: "+\(reps) reps")
        case .weeklyFrequency, .totalWorkouts:
            return nil
        }
    }

    /// Detalle de la serie que generó el récord, si lo hay.
    static func setDetail(_ entry: PersonalRecordEntry, settings: AppSettings) -> String? {
        guard entry.kind == .maxWeight || entry.kind == .estimatedOneRepMax else { return nil }
        guard let weight = entry.weight, let reps = entry.reps else { return nil }
        return "\(settings.weightText(weight)) × \(reps)"
    }
}

/// Todos los récords personales.
struct PersonalRecordsView: View {
    @Environment(\.modelContext) private var context
    @Environment(AppSettings.self) private var settings
    @Query(sort: \PersonalRecordEntry.date, order: .reverse) private var entries: [PersonalRecordEntry]

    @State private var bestWeeklyFrequency: Int = 0
    @State private var totalWorkouts: Int = 0
    @State private var shareItem: RecordsShareItem?

    var body: some View {
        ScrollView {
            VStack(spacing: OL.Space.l) {
                allTimeCard
                groupsSection
            }
            .padding(OL.Space.l)
        }
        .olScreenBackground()
        .navigationTitle("Récords")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear(perform: loadTotals)
        .sheet(item: $shareItem) { (item: RecordsShareItem) in
            ShareCardComposerView(content: .record(item.record, exerciseName: item.exerciseName))
        }
    }

    private var allTimeCard: some View {
        OLCard {
            VStack(alignment: .leading, spacing: OL.Space.m) {
                SectionHeader(title: String(localized: "Históricos"))
                HStack(alignment: .top, spacing: OL.Space.m) {
                    StatTile(title: String(localized: "Mejor frecuencia semanal"), value: "\(bestWeeklyFrequency)",
                             unit: String(localized: "/sem"), change: nil, compact: false)
                    StatTile(title: String(localized: "Entrenamientos"), value: "\(totalWorkouts)",
                             unit: nil, change: nil, compact: false)
                }
            }
        }
    }

    @ViewBuilder
    private var groupsSection: some View {
        let groups: [RecordsGroup] = makeGroups()
        if groups.isEmpty {
            OLCard {
                EmptyStateView(
                    systemImage: "trophy",
                    title: String(localized: "Sin récords todavía"),
                    message: String(localized: "La primera sesión de cada ejercicio fija tu línea base. A partir de ahí, cada mejora aparecerá aquí.")
                )
            }
        } else {
            ForEach(groups) { (group: RecordsGroup) in
                RecordsGroupCard(group: group, onShare: share)
            }
        }
    }

    private func loadTotals() {
        let snapshot: TrainingSnapshot = StatsService.snapshot(context: context)
        let dates: [Date] = snapshot.sessions.map { $0.date }
        bestWeeklyFrequency = PersonalRecordDetector.bestWeeklyFrequency(dates: dates, calendar: snapshot.calendar)
        totalWorkouts = snapshot.totalWorkouts
    }

    private func share(_ entry: PersonalRecordEntry) {
        let name: String = entry.exerciseName ?? RecordsFormat.kindName(entry.kind)
        shareItem = RecordsShareItem(id: entry.id, record: entry.record, exerciseName: name)
    }

    private func makeGroups() -> [RecordsGroup] {
        var order: [String] = []
        var buckets: [String: [PersonalRecordEntry]] = [:]
        let globalKey: String = "__global__"
        for entry in entries {
            let key: String = entry.exerciseID ?? globalKey
            if buckets[key] == nil { order.append(key) }
            buckets[key, default: []].append(entry)
        }
        var groups: [RecordsGroup] = []
        for key in order {
            let items: [PersonalRecordEntry] = buckets[key] ?? []
            let title: String
            if key == globalKey {
                title = String(localized: "Globales")
            } else {
                title = ExerciseLibrary.shared.exercise(id: key)?.name.localized ?? key
            }
            groups.append(RecordsGroup(id: key, title: title, entries: items))
        }
        return groups
    }
}

struct RecordsGroupCard: View {
    let group: RecordsGroup
    let onShare: (PersonalRecordEntry) -> Void

    var body: some View {
        OLCard {
            VStack(alignment: .leading, spacing: OL.Space.m) {
                Text(group.title)
                    .font(.olTitle)
                    .foregroundStyle(OL.Palette.textPrimary)
                ForEach(group.entries) { (entry: PersonalRecordEntry) in
                    RecordsEntryRow(entry: entry, onShare: onShare)
                }
            }
        }
    }
}

struct RecordsEntryRow: View {
    let entry: PersonalRecordEntry
    let onShare: (PersonalRecordEntry) -> Void

    @Environment(AppSettings.self) private var settings
    @Environment(\.accent) private var accent

    var body: some View {
        HStack(alignment: .top, spacing: OL.Space.m) {
            VStack(alignment: .leading, spacing: 3) {
                OLLabel(RecordsFormat.kindName(entry.kind))
                Text(RecordsFormat.value(entry, settings: settings))
                    .font(.olNumber(20))
                    .foregroundStyle(OL.Palette.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Text(detailText)
                    .font(.olCaption)
                    .foregroundStyle(OL.Palette.textSecondary)
            }
            Spacer(minLength: OL.Space.s)
            VStack(alignment: .trailing, spacing: OL.Space.s) {
                improvementBadge
                shareButton
            }
        }
    }

    private var detailText: String {
        let date: String = ProgressFormat.day(entry.date)
        if let detail = RecordsFormat.setDetail(entry, settings: settings) {
            return "\(date) · \(detail)"
        }
        return date
    }

    @ViewBuilder
    private var improvementBadge: some View {
        if let text = RecordsFormat.improvement(entry, settings: settings) {
            Text(text)
                .font(.system(size: 11, weight: .semibold).monospacedDigit())
                .foregroundStyle(OL.Palette.positive)
        }
    }

    private var shareButton: some View {
        Button {
            Haptics.tap()
            onShare(entry)
        } label: {
            Image(systemName: "square.and.arrow.up")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(accent)
                .frame(width: 34, height: 34)
                .background(OL.Palette.surfaceRaised, in: Circle())
        }
        .accessibilityLabel(Text("Compartir récord"))
    }
}
