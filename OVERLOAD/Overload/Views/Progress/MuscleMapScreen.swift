import SwiftUI
import SwiftData
import Charts
import OverloadKit

enum MuscleMapMode: Int, CaseIterable, Identifiable {
    case volume, frequency, recovery, balance

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .volume: return String(localized: "Volumen semanal")
        case .frequency: return String(localized: "Frecuencia")
        case .recovery: return String(localized: "Recuperación")
        case .balance: return String(localized: "Equilibrio")
        }
    }

    var explanation: String {
        switch self {
        case .volume:
            return String(localized: "Series efectivas ponderadas de los últimos 7 días (las indirectas cuentan la mitad). El color máximo equivale a unas 20 series semanales.")
        case .frequency:
            return String(localized: "Sesiones de los últimos 14 días que trabajaron el músculo de forma directa. El color máximo equivale a 4 sesiones.")
        case .recovery:
            return String(localized: "Cuanto más intenso el color, más fatiga estimada. Estimación basada en tus registros, no una medición fisiológica.")
        case .balance:
            return String(localized: "Series ponderadas de cada músculo en los últimos 28 días respecto al músculo que más has trabajado.")
        }
    }
}

/// Ejercicio realizado recientemente para un músculo.
struct MuscleMapExerciseCount: Identifiable {
    let id: String
    let name: String
    let sessions: Int
    let isDirect: Bool
}

/// Detalle del músculo seleccionado.
struct MuscleMapDetail {
    let muscle: MuscleGroup
    let direct: Int
    let indirect: Int
    let sessions14: Int
    let recovery: Double
    let exercises: [MuscleMapExerciseCount]
    let weeks: [ProgressValuePoint]
}

/// Valores por músculo para todos los modos del mapa.
struct MuscleMapData {
    var weekSets: [MuscleGroup: MuscleSetCount] = [:]
    var frequency: [MuscleGroup: Int] = [:]
    var recovery: [MuscleGroup: Double] = [:]
    var balanceSets: [MuscleGroup: MuscleSetCount] = [:]

    static let weeklyReferenceSets: Double = 20
    static let frequencyReference: Double = 4

    static func make(snapshot: TrainingSnapshot) -> MuscleMapData {
        var data = MuscleMapData()
        data.weekSets = snapshot.weekMuscleSets
        data.recovery = snapshot.recovery
        let resolve: (String) -> ExerciseDefinition? = ExerciseLibrary.resolve
        data.balanceSets = VolumeCalculator.muscleSets(in: snapshot.sessions(lastDays: 28), resolve: resolve)
        var frequency: [MuscleGroup: Int] = [:]
        for session in snapshot.sessions(lastDays: 14) {
            let counts: [MuscleGroup: MuscleSetCount] = VolumeCalculator.muscleSets(in: [session], resolve: resolve)
            for (muscle, count) in counts where count.direct > 0 {
                frequency[muscle, default: 0] += 1
            }
        }
        data.frequency = frequency
        return data
    }

    private var balanceMax: Double {
        let values: [Double] = balanceSets.values.map { $0.weighted }
        return values.max() ?? 0
    }

    func value(for muscle: MuscleGroup, mode: MuscleMapMode) -> Double {
        switch mode {
        case .volume:
            let weighted: Double = weekSets[muscle]?.weighted ?? 0
            return min(1, weighted / MuscleMapData.weeklyReferenceSets)
        case .frequency:
            let count: Double = Double(frequency[muscle] ?? 0)
            return min(1, count / MuscleMapData.frequencyReference)
        case .recovery:
            let recovered: Double = recovery[muscle] ?? 1
            return min(1, max(0, 1 - recovered))
        case .balance:
            let top: Double = balanceMax
            guard top > 0 else { return 0 }
            let weighted: Double = balanceSets[muscle]?.weighted ?? 0
            return min(1, weighted / top)
        }
    }

    func intensity(mode: MuscleMapMode) -> [MuscleGroup: Double] {
        var result: [MuscleGroup: Double] = [:]
        for muscle in MuscleGroup.allCases {
            result[muscle] = value(for: muscle, mode: mode)
        }
        return result
    }

    func valueText(for muscle: MuscleGroup, mode: MuscleMapMode) -> String {
        switch mode {
        case .volume:
            let weighted: String = OverloadFormat.number(weekSets[muscle]?.weighted ?? 0, maxDecimals: 1)
            return String(localized: "\(weighted) series")
        case .frequency:
            let count: Int = frequency[muscle] ?? 0
            return String(localized: "\(count) sesiones")
        case .recovery:
            let recovered: String = ProgressFormat.percent(recovery[muscle] ?? 1)
            return String(localized: "\(recovered) recuperado")
        case .balance:
            return ProgressFormat.percent(value(for: muscle, mode: .balance))
        }
    }

    func detail(for muscle: MuscleGroup, snapshot: TrainingSnapshot) -> MuscleMapDetail {
        let week: MuscleSetCount = weekSets[muscle] ?? MuscleSetCount()
        return MuscleMapDetail(
            muscle: muscle,
            direct: week.direct,
            indirect: week.indirect,
            sessions14: frequency[muscle] ?? 0,
            recovery: recovery[muscle] ?? 1,
            exercises: MuscleMapData.exercises(for: muscle, snapshot: snapshot),
            weeks: MuscleMapData.weeklySets(for: muscle, snapshot: snapshot)
        )
    }

    private static func exercises(for muscle: MuscleGroup, snapshot: TrainingSnapshot) -> [MuscleMapExerciseCount] {
        var counts: [String: Int] = [:]
        var definitions: [String: ExerciseDefinition] = [:]
        for session in snapshot.sessions(lastDays: 28) {
            for record in session.exercises {
                guard VolumeCalculator.effectiveSets(in: record) > 0 else { continue }
                guard let definition = ExerciseLibrary.resolve(record.exerciseID) else { continue }
                let involved: Bool = definition.primary == muscle || definition.secondary.contains(muscle)
                guard involved else { continue }
                counts[definition.id, default: 0] += 1
                definitions[definition.id] = definition
            }
        }
        var result: [MuscleMapExerciseCount] = []
        for (id, count) in counts {
            guard let definition = definitions[id] else { continue }
            result.append(MuscleMapExerciseCount(id: id, name: definition.name.localized, sessions: count,
                                                 isDirect: definition.primary == muscle))
        }
        return result.sorted { (lhs: MuscleMapExerciseCount, rhs: MuscleMapExerciseCount) -> Bool in
            if lhs.isDirect != rhs.isDirect { return lhs.isDirect }
            if lhs.sessions != rhs.sessions { return lhs.sessions > rhs.sessions }
            return lhs.name < rhs.name
        }
    }

    private static func weeklySets(for muscle: MuscleGroup, snapshot: TrainingSnapshot) -> [ProgressValuePoint] {
        let intervals: [DateInterval] = ProgressWeeks.intervals(count: 8, now: snapshot.now, calendar: snapshot.calendar)
        var points: [ProgressValuePoint] = []
        for interval in intervals {
            let sessions: [SessionRecord] = snapshot.sessions(in: interval)
            let counts: [MuscleGroup: MuscleSetCount] = VolumeCalculator.muscleSets(in: sessions, resolve: ExerciseLibrary.resolve)
            let weighted: Double = counts[muscle]?.weighted ?? 0
            points.append(ProgressValuePoint(date: interval.start, value: weighted))
        }
        return points
    }
}

/// Mapa muscular interactivo con varios modos.
struct MuscleMapScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(\.accent) private var accent

    @State private var snapshot: TrainingSnapshot?
    @State private var data: MuscleMapData = MuscleMapData()
    @State private var modeIndex: Int = 0
    @State private var selected: MuscleGroup?
    @State private var detail: MuscleMapDetail?

    var body: some View {
        ScrollView {
            VStack(spacing: OL.Space.l) {
                ProgressChipRow(titles: MuscleMapMode.allCases.map { $0.title }, selection: $modeIndex)
                mapCard
                detailSection
                MuscleMapListCard(data: data, mode: mode, selected: selected, onSelect: select)
            }
            .padding(OL.Space.l)
        }
        .olScreenBackground()
        .navigationTitle("Mapa muscular")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear(perform: reload)
    }

    private var mode: MuscleMapMode {
        MuscleMapMode(rawValue: modeIndex) ?? .volume
    }

    private var mapTint: Color {
        mode == .recovery ? OL.Palette.warning : accent
    }

    private var mapCard: some View {
        let intensity: [MuscleGroup: Double] = data.intensity(mode: mode)
        return OLCard {
            VStack(alignment: .leading, spacing: OL.Space.m) {
                MuscleMapPair(intensity: intensity, selected: selected, tint: mapTint, onSelect: select)
                    .frame(maxHeight: 360)
                    .frame(maxWidth: .infinity)
                ProgressFootnote(text: mode.explanation)
            }
        }
    }

    @ViewBuilder
    private var detailSection: some View {
        if let detail {
            MuscleMapDetailCard(detail: detail)
        } else {
            OLCard {
                ProgressFootnote(text: String(localized: "Toca un músculo en el mapa o en la lista para ver su detalle."))
            }
        }
    }

    private func reload() {
        let fresh: TrainingSnapshot = StatsService.snapshot(context: context)
        let freshData: MuscleMapData = MuscleMapData.make(snapshot: fresh)
        snapshot = fresh
        data = freshData
        if let selected {
            detail = freshData.detail(for: selected, snapshot: fresh)
        }
    }

    private func select(_ muscle: MuscleGroup) {
        guard let snapshot else { return }
        if selected == muscle {
            selected = nil
            detail = nil
            return
        }
        selected = muscle
        detail = data.detail(for: muscle, snapshot: snapshot)
    }
}

struct MuscleMapDetailCard: View {
    let detail: MuscleMapDetail

    @Environment(\.accent) private var accent

    var body: some View {
        OLCard {
            VStack(alignment: .leading, spacing: OL.Space.m) {
                Text(detail.muscle.name.localized)
                    .font(.olTitle)
                    .foregroundStyle(OL.Palette.textPrimary)
                stats
                OLLabel(String(localized: "Series ponderadas por semana (8 semanas)"))
                ProgressWeekBarChart(points: detail.weeks, tint: accent, height: 110)
                OLLabel(String(localized: "Ejercicios recientes (28 días)"))
                exerciseList
                ProgressFootnote(text: String(localized: "La recuperación es una estimación basada en tus registros, no una medición fisiológica."))
            }
        }
    }

    private var stats: some View {
        HStack(alignment: .top, spacing: OL.Space.m) {
            StatTile(title: String(localized: "Directas 7 d"), value: "\(detail.direct)", unit: nil, change: nil, compact: true)
            StatTile(title: String(localized: "Indirectas 7 d"), value: "\(detail.indirect)", unit: nil, change: nil, compact: true)
            StatTile(title: String(localized: "Sesiones 14 d"), value: "\(detail.sessions14)", unit: nil, change: nil, compact: true)
            StatTile(title: String(localized: "Recup. est."), value: ProgressFormat.percent(detail.recovery),
                     unit: nil, change: nil, compact: true)
        }
    }

    @ViewBuilder
    private var exerciseList: some View {
        if detail.exercises.isEmpty {
            ProgressFootnote(text: String(localized: "Ningún ejercicio reciente ha trabajado este músculo."))
        } else {
            VStack(spacing: OL.Space.s) {
                ForEach(detail.exercises) { (item: MuscleMapExerciseCount) in
                    MuscleMapExerciseRow(item: item)
                }
            }
        }
    }
}

struct MuscleMapExerciseRow: View {
    let item: MuscleMapExerciseCount

    var body: some View {
        HStack(spacing: OL.Space.s) {
            Text(item.name)
                .font(.olBody)
                .foregroundStyle(OL.Palette.textPrimary)
                .lineLimit(1)
            if !item.isDirect {
                Text("indirecto")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(OL.Palette.textSecondary)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(OL.Palette.surfaceRaised, in: Capsule())
            }
            Spacer(minLength: OL.Space.s)
            Text("\(item.sessions) ses.")
                .font(.olCaption.monospacedDigit())
                .foregroundStyle(OL.Palette.textSecondary)
        }
    }
}

/// Lista de todos los músculos con su valor en el modo actual.
struct MuscleMapListCard: View {
    let data: MuscleMapData
    let mode: MuscleMapMode
    let selected: MuscleGroup?
    let onSelect: (MuscleGroup) -> Void

    var body: some View {
        OLCard {
            VStack(alignment: .leading, spacing: OL.Space.m) {
                SectionHeader(title: String(localized: "Todos los músculos"))
                ForEach(MuscleGroup.allCases) { (muscle: MuscleGroup) in
                    Button {
                        Haptics.tap()
                        onSelect(muscle)
                    } label: {
                        MuscleMapListRow(
                            name: muscle.name.localized,
                            valueText: data.valueText(for: muscle, mode: mode),
                            fraction: data.value(for: muscle, mode: mode),
                            isSelected: selected == muscle,
                            isWarm: mode == .recovery
                        )
                    }
                    .buttonStyle(PressScaleStyle())
                }
            }
        }
    }
}

struct MuscleMapListRow: View {
    let name: String
    let valueText: String
    let fraction: Double
    let isSelected: Bool
    let isWarm: Bool

    @Environment(\.accent) private var accent

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(alignment: .firstTextBaseline) {
                Text(name)
                    .font(isSelected ? .olBodyStrong : .olBody)
                    .foregroundStyle(OL.Palette.textPrimary)
                Spacer(minLength: OL.Space.s)
                Text(valueText)
                    .font(.olCaption.monospacedDigit())
                    .foregroundStyle(OL.Palette.textSecondary)
            }
            bar
        }
        .contentShape(Rectangle())
    }

    private var bar: some View {
        let tint: Color = isWarm ? OL.Palette.warning : accent
        let clamped: CGFloat = CGFloat(min(1, max(0, fraction)))
        return GeometryReader { (proxy: GeometryProxy) in
            ZStack(alignment: .leading) {
                Capsule().fill(OL.Palette.surfaceRaised)
                Capsule().fill(tint).frame(width: proxy.size.width * clamped)
            }
        }
        .frame(height: 6)
    }
}
