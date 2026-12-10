import SwiftUI
import SwiftData
import Charts
import OverloadKit

/// Series efectivas de un músculo en el rango (directas e indirectas).
struct ProgressMuscleRow: Identifiable {
    let muscle: MuscleGroup
    let direct: Int
    let indirect: Int
    /// Volumen externo (kg) de los ejercicios cuyo músculo principal es este.
    let externalVolume: Double

    var id: String { muscle.rawValue }
    var weighted: Double { Double(direct) + Double(indirect) * VolumeCalculator.indirectSetWeight }
}

/// Comparación de un periodo con el anterior.
struct ProgressComparisonRow: Identifiable {
    let id: String
    let title: String
    let current: PeriodSummary
    let previous: PeriodSummary
}

/// Datos derivados del rango seleccionado.
struct ProgressOverviewData {
    var current: PeriodSummary = PeriodSummary()
    var previous: PeriodSummary?
    var weeklyFrequency: Double = 0
    var previousWeeklyFrequency: Double?
    var averageRIR: Double?
    var muscleRows: [ProgressMuscleRow] = []

    static func make(snapshot: TrainingSnapshot, range: ProgressRange) -> ProgressOverviewData {
        var data = ProgressOverviewData()
        let now: Date = snapshot.now
        let sessions: [SessionRecord] = range.sessions(in: snapshot)
        let resolve: (String) -> ExerciseDefinition? = ExerciseLibrary.resolve
        if let days = range.days {
            let span: Double = Double(days) * 86400
            let start: Date = now.addingTimeInterval(-span)
            let currentInterval = DateInterval(start: start, end: now.addingTimeInterval(1))
            let previousInterval = DateInterval(start: start.addingTimeInterval(-span), end: start)
            data.current = PeriodStats.summary(of: snapshot.sessions, in: currentInterval,
                                               bodyweight: snapshot.bodyweight, resolve: resolve)
            let previous: PeriodSummary = PeriodStats.summary(of: snapshot.sessions, in: previousInterval,
                                                              bodyweight: snapshot.bodyweight, resolve: resolve)
            data.previous = previous
            let weeks: Double = Double(days) / 7
            data.weeklyFrequency = Double(data.current.workouts) / weeks
            data.previousWeeklyFrequency = Double(previous.workouts) / weeks
        } else {
            let oldest: Date = snapshot.sessions.last?.date ?? now
            let currentInterval = DateInterval(start: oldest.addingTimeInterval(-1), end: now.addingTimeInterval(1))
            data.current = PeriodStats.summary(of: snapshot.sessions, in: currentInterval,
                                               bodyweight: snapshot.bodyweight, resolve: resolve)
            let elapsedDays: Double = max(7, now.timeIntervalSince(oldest) / 86400)
            data.weeklyFrequency = Double(data.current.workouts) / (elapsedDays / 7)
        }
        data.averageRIR = PeriodStats.averageRIR(of: sessions)
        data.muscleRows = muscleRows(sessions: sessions, bodyweight: snapshot.bodyweight)
        return data
    }

    private static func muscleRows(sessions: [SessionRecord], bodyweight: Double?) -> [ProgressMuscleRow] {
        let counts: [MuscleGroup: MuscleSetCount] = VolumeCalculator.muscleSets(in: sessions, resolve: ExerciseLibrary.resolve)
        let volumes: [MuscleGroup: Double] = VolumeCalculator.muscleVolume(in: sessions, bodyweight: bodyweight,
                                                                           resolve: ExerciseLibrary.resolve)
        var rows: [ProgressMuscleRow] = []
        for muscle in MuscleGroup.allCases {
            let count: MuscleSetCount = counts[muscle] ?? MuscleSetCount()
            if count.direct == 0 && count.indirect == 0 { continue }
            rows.append(ProgressMuscleRow(muscle: muscle, direct: count.direct, indirect: count.indirect,
                                          externalVolume: volumes[muscle] ?? 0))
        }
        // Se ordena por series efectivas ponderadas, nunca por tonelaje.
        return rows.sorted { (lhs: ProgressMuscleRow, rhs: ProgressMuscleRow) -> Bool in
            if lhs.weighted != rhs.weighted { return lhs.weighted > rhs.weighted }
            return lhs.muscle.rawValue < rhs.muscle.rawValue
        }
    }
}

/// Pestaña "Progreso".
struct ProgressTabView: View {
    @Environment(\.modelContext) private var context
    @Environment(AppSettings.self) private var settings
    @Environment(\.accent) private var accent

    @State private var snapshot: TrainingSnapshot?
    @State private var range: ProgressRange = .d30
    @State private var overview: ProgressOverviewData = ProgressOverviewData()
    @State private var volumeWeeks: [ProgressValuePoint] = []
    @State private var workoutWeeks: [ProgressValuePoint] = []
    @State private var comparisons: [ProgressComparisonRow] = []

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: OL.Space.l) {
                    content
                }
                .padding(OL.Space.l)
            }
            .olScreenBackground()
            .navigationTitle("Progreso")
            .onAppear(perform: reload)
            .onChange(of: range) { _, _ in
                recomputeOverview()
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        if let snapshot {
            if snapshot.sessions.isEmpty {
                OLCard {
                    EmptyStateView(
                        systemImage: "chart.line.uptrend.xyaxis",
                        title: String(localized: "Aún no hay datos"),
                        message: String(localized: "Completa tu primer entrenamiento para ver aquí tu volumen, tus series efectivas y tu progreso.")
                    )
                }
            } else {
                trainingSections(snapshot)
            }
            ProgressEntriesCard(snapshot: snapshot)
            if !snapshot.sessions.isEmpty {
                ProgressHistoryCard(snapshot: snapshot)
                ProgressComparisonCard(rows: comparisons)
            }
        }
    }

    @ViewBuilder
    private func trainingSections(_ snapshot: TrainingSnapshot) -> some View {
        ProgressRangePicker(range: $range)
        ProgressOverviewCard(data: overview, range: range)
        ProgressWeeklyCard(volumeWeeks: volumeWeeks, workoutWeeks: workoutWeeks)
        ProgressMuscleCard(rows: overview.muscleRows)
        ProgressExerciseCard(snapshot: snapshot, range: range)
    }

    private func reload() {
        let fresh: TrainingSnapshot = StatsService.snapshot(context: context)
        snapshot = fresh
        overview = ProgressOverviewData.make(snapshot: fresh, range: range)
        computeWeeks(fresh)
        computeComparisons(fresh)
    }

    private func recomputeOverview() {
        guard let snapshot else { return }
        overview = ProgressOverviewData.make(snapshot: snapshot, range: range)
    }

    private func computeWeeks(_ snapshot: TrainingSnapshot) {
        let intervals: [DateInterval] = ProgressWeeks.intervals(count: 12, now: snapshot.now, calendar: snapshot.calendar)
        var volumes: [ProgressValuePoint] = []
        var workouts: [ProgressValuePoint] = []
        for interval in intervals {
            let summary: PeriodSummary = PeriodStats.summary(of: snapshot.sessions, in: interval,
                                                             bodyweight: snapshot.bodyweight,
                                                             resolve: ExerciseLibrary.resolve)
            let shown: Double = settings.unit.fromKilograms(summary.volume)
            volumes.append(ProgressValuePoint(date: interval.start, value: shown))
            workouts.append(ProgressValuePoint(date: interval.start, value: Double(summary.workouts)))
        }
        volumeWeeks = volumes
        workoutWeeks = workouts
    }

    private func computeComparisons(_ snapshot: TrainingSnapshot) {
        var rows: [ProgressComparisonRow] = []
        rows.append(ProgressComparisonRow(id: "week", title: String(localized: "Esta semana vs. la anterior"),
                                          current: snapshot.thisWeek, previous: snapshot.lastWeek))
        if let row = calendarComparison(snapshot, component: .month, id: "month",
                                        title: String(localized: "Este mes vs. el anterior")) {
            rows.append(row)
        }
        if let row = calendarComparison(snapshot, component: .year, id: "year",
                                        title: String(localized: "Este año vs. el anterior")) {
            rows.append(row)
        }
        comparisons = rows
    }

    private func calendarComparison(_ snapshot: TrainingSnapshot, component: Calendar.Component,
                                    id: String, title: String) -> ProgressComparisonRow? {
        let calendar: Calendar = snapshot.calendar
        guard let currentInterval = calendar.dateInterval(of: component, for: snapshot.now) else { return nil }
        guard let previousDate = calendar.date(byAdding: component, value: -1, to: currentInterval.start) else { return nil }
        guard let previousInterval = calendar.dateInterval(of: component, for: previousDate) else { return nil }
        let current: PeriodSummary = PeriodStats.summary(of: snapshot.sessions, in: currentInterval,
                                                         bodyweight: snapshot.bodyweight, resolve: ExerciseLibrary.resolve)
        let previous: PeriodSummary = PeriodStats.summary(of: snapshot.sessions, in: previousInterval,
                                                          bodyweight: snapshot.bodyweight, resolve: ExerciseLibrary.resolve)
        return ProgressComparisonRow(id: id, title: title, current: current, previous: previous)
    }
}

// MARK: - Resumen del rango

struct ProgressOverviewCard: View {
    let data: ProgressOverviewData
    let range: ProgressRange

    @Environment(AppSettings.self) private var settings

    private let columns: [GridItem] = [
        GridItem(.flexible(), spacing: OL.Space.m),
        GridItem(.flexible(), spacing: OL.Space.m)
    ]

    var body: some View {
        OLCard {
            VStack(alignment: .leading, spacing: OL.Space.l) {
                SectionHeader(title: String(localized: "Resumen"))
                LazyVGrid(columns: columns, alignment: .leading, spacing: OL.Space.l) {
                    volumeTile
                    setsTile
                    repsTile
                    workoutsTile
                    durationTile
                    frequencyTile
                    rirTile
                }
                ProgressFootnote(text: footnote)
            }
        }
    }

    private var footnote: String {
        if range == .all {
            return String(localized: "Todo tu historial. Las series efectivas excluyen calentamiento y aproximación.")
        }
        return String(localized: "Variación respecto al periodo anterior de igual duración. Las series efectivas excluyen calentamiento y aproximación.")
    }

    private var volumeTile: some View {
        let shown: Double = settings.unit.fromKilograms(data.current.volume).rounded()
        let change: Double? = data.previous.flatMap { PeriodStats.change(current: data.current.volume, previous: $0.volume) }
        return StatTile(title: String(localized: "Volumen total"),
                        value: OverloadFormat.number(shown, maxDecimals: 0),
                        unit: settings.unit.symbol, change: change, compact: true)
    }

    private var setsTile: some View {
        let change: Double? = data.previous.flatMap {
            PeriodStats.change(current: Double(data.current.effectiveSets), previous: Double($0.effectiveSets))
        }
        return StatTile(title: String(localized: "Series efectivas"), value: "\(data.current.effectiveSets)",
                        unit: nil, change: change, compact: true)
    }

    private var repsTile: some View {
        let change: Double? = data.previous.flatMap {
            PeriodStats.change(current: Double(data.current.totalReps), previous: Double($0.totalReps))
        }
        return StatTile(title: String(localized: "Repeticiones"), value: "\(data.current.totalReps)",
                        unit: nil, change: change, compact: true)
    }

    private var workoutsTile: some View {
        let change: Double? = data.previous.flatMap {
            PeriodStats.change(current: Double(data.current.workouts), previous: Double($0.workouts))
        }
        return StatTile(title: String(localized: "Entrenamientos"), value: "\(data.current.workouts)",
                        unit: nil, change: change, compact: true)
    }

    private var durationTile: some View {
        let change: Double? = data.previous.flatMap {
            PeriodStats.change(current: data.current.averageDuration, previous: $0.averageDuration)
        }
        return StatTile(title: String(localized: "Duración media"),
                        value: OverloadFormat.duration(data.current.averageDuration),
                        unit: nil, change: change, compact: true)
    }

    private var frequencyTile: some View {
        let change: Double? = data.previousWeeklyFrequency.flatMap {
            PeriodStats.change(current: data.weeklyFrequency, previous: $0)
        }
        return StatTile(title: String(localized: "Frecuencia semanal"),
                        value: OverloadFormat.number(data.weeklyFrequency, maxDecimals: 1),
                        unit: String(localized: "/sem"), change: change, compact: true)
    }

    private var rirTile: some View {
        let value: String = data.averageRIR.map { OverloadFormat.number($0, maxDecimals: 1) } ?? "—"
        return StatTile(title: String(localized: "RIR medio"), value: value, unit: nil, change: nil, compact: true)
    }
}

// MARK: - Semanas

struct ProgressWeeklyCard: View {
    let volumeWeeks: [ProgressValuePoint]
    let workoutWeeks: [ProgressValuePoint]

    @Environment(AppSettings.self) private var settings
    @Environment(\.accent) private var accent

    var body: some View {
        OLCard {
            VStack(alignment: .leading, spacing: OL.Space.m) {
                SectionHeader(title: String(localized: "Últimas 12 semanas"))
                OLLabel(String(localized: "Volumen semanal") + " (\(settings.unit.symbol))")
                ProgressWeekBarChart(points: volumeWeeks, tint: accent, height: 160)
                OLLabel(String(localized: "Entrenamientos por semana"))
                ProgressWeekBarChart(points: workoutWeeks, tint: accent.opacity(0.6), height: 110)
            }
        }
    }
}

// MARK: - Músculos

struct ProgressMuscleCard: View {
    let rows: [ProgressMuscleRow]

    @Environment(AppSettings.self) private var settings
    @State private var showsExternalVolume: Bool = false

    var body: some View {
        OLCard {
            VStack(alignment: .leading, spacing: OL.Space.m) {
                SectionHeader(title: String(localized: "Series por grupo muscular"))
                legend
                if rows.isEmpty {
                    ProgressFootnote(text: String(localized: "Sin series efectivas en este rango."))
                } else {
                    barList
                }
                ProgressFootnote(text: String(localized: "Series efectivas del rango. Las series indirectas (músculo secundario) cuentan la mitad para no sobreestimar el volumen."))
                Toggle(isOn: $showsExternalVolume) {
                    Text("Mostrar volumen externo (kg)")
                        .font(.olCaption)
                        .foregroundStyle(OL.Palette.textSecondary)
                }
                if showsExternalVolume {
                    ProgressFootnote(text: String(localized: "El volumen externo es el peso movido en los ejercicios cuyo músculo principal es ese. No es comparable entre ejercicios ni entre músculos: no lo uses para ordenar tu trabajo."))
                }
            }
        }
    }

    private var maxWeighted: Double {
        let values: [Double] = rows.map { $0.weighted }
        return max(1, values.max() ?? 1)
    }

    private var barList: some View {
        let top: Double = maxWeighted
        return VStack(spacing: OL.Space.m) {
            ForEach(rows) { (row: ProgressMuscleRow) in
                ProgressMuscleBar(
                    row: row,
                    maxWeighted: top,
                    volumeText: showsExternalVolume ? settings.volumeText(row.externalVolume) : nil
                )
            }
        }
    }

    private var legend: some View {
        HStack(spacing: OL.Space.l) {
            ProgressLegendDot(text: String(localized: "Directas"), opacity: 1)
            ProgressLegendDot(text: String(localized: "Indirectas (×0,5)"), opacity: 0.35)
        }
    }
}

struct ProgressLegendDot: View {
    let text: String
    let opacity: Double

    @Environment(\.accent) private var accent

    var body: some View {
        HStack(spacing: 5) {
            RoundedRectangle(cornerRadius: 3, style: .continuous)
                .fill(accent.opacity(opacity))
                .frame(width: 10, height: 10)
            Text(text)
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(OL.Palette.textSecondary)
        }
    }
}

/// Barra horizontal apilada: directas (sólido) + indirectas ponderadas (translúcido).
struct ProgressMuscleBar: View {
    let row: ProgressMuscleRow
    let maxWeighted: Double
    let volumeText: String?

    @Environment(\.accent) private var accent

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(alignment: .firstTextBaseline) {
                Text(row.muscle.name.localized)
                    .font(.olCaption)
                    .foregroundStyle(OL.Palette.textPrimary)
                Spacer(minLength: OL.Space.s)
                Text(countText)
                    .font(.olCaption.monospacedDigit())
                    .foregroundStyle(OL.Palette.textSecondary)
            }
            bar
            if let volumeText {
                Text("Volumen externo: \(volumeText)")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(OL.Palette.textTertiary)
            }
        }
    }

    private var countText: String {
        let weighted: String = OverloadFormat.number(row.weighted, maxDecimals: 1)
        return String(localized: "\(row.direct) dir. + \(row.indirect) ind. = \(weighted)")
    }

    private var bar: some View {
        let directFraction: CGFloat = CGFloat(Double(row.direct) / maxWeighted)
        let indirectWeighted: Double = Double(row.indirect) * VolumeCalculator.indirectSetWeight
        let indirectFraction: CGFloat = CGFloat(indirectWeighted / maxWeighted)
        return GeometryReader { (proxy: GeometryProxy) in
            HStack(spacing: 0) {
                Rectangle()
                    .fill(accent)
                    .frame(width: proxy.size.width * directFraction)
                Rectangle()
                    .fill(accent.opacity(0.35))
                    .frame(width: proxy.size.width * indirectFraction)
                Spacer(minLength: 0)
            }
            .background(OL.Palette.surfaceRaised)
            .clipShape(Capsule())
        }
        .frame(height: 8)
    }
}

// MARK: - Comparación

struct ProgressComparisonCard: View {
    let rows: [ProgressComparisonRow]

    var body: some View {
        OLCard {
            VStack(alignment: .leading, spacing: OL.Space.l) {
                SectionHeader(title: String(localized: "Comparación"))
                ForEach(rows) { (row: ProgressComparisonRow) in
                    ProgressComparisonBlock(row: row)
                }
            }
        }
    }
}

struct ProgressComparisonBlock: View {
    let row: ProgressComparisonRow

    @Environment(AppSettings.self) private var settings

    var body: some View {
        VStack(alignment: .leading, spacing: OL.Space.s) {
            Text(row.title)
                .font(.olBodyStrong)
                .foregroundStyle(OL.Palette.textPrimary)
            HStack(alignment: .top, spacing: OL.Space.m) {
                workoutsTile
                volumeTile
                durationTile
            }
            Text(previousText)
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(OL.Palette.textTertiary)
        }
    }

    private var previousText: String {
        let volume: String = settings.volumeText(row.previous.volume)
        let duration: String = OverloadFormat.duration(row.previous.durationSeconds)
        return String(localized: "Antes: \(row.previous.workouts) entrenamientos · \(volume) · \(duration)")
    }

    private var workoutsTile: some View {
        let change: Double? = PeriodStats.change(current: Double(row.current.workouts), previous: Double(row.previous.workouts))
        return StatTile(title: String(localized: "Entrenos"), value: "\(row.current.workouts)",
                        unit: nil, change: change, compact: true)
    }

    private var volumeTile: some View {
        let shown: Double = settings.unit.fromKilograms(row.current.volume).rounded()
        let change: Double? = PeriodStats.change(current: row.current.volume, previous: row.previous.volume)
        return StatTile(title: String(localized: "Volumen"), value: OverloadFormat.number(shown, maxDecimals: 0),
                        unit: settings.unit.symbol, change: change, compact: true)
    }

    private var durationTile: some View {
        let change: Double? = PeriodStats.change(current: row.current.durationSeconds, previous: row.previous.durationSeconds)
        return StatTile(title: String(localized: "Duración"), value: OverloadFormat.duration(row.current.durationSeconds),
                        unit: nil, change: change, compact: true)
    }
}
