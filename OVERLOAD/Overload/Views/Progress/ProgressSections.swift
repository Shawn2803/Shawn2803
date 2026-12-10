import SwiftUI
import SwiftData
import Charts
import OverloadKit

// MARK: - Progreso por ejercicio

/// Series de datos de un ejercicio en el rango (en la unidad del usuario).
struct ProgressExerciseSeries {
    var oneRepMax: [ProgressValuePoint] = []
    var maxWeight: [ProgressValuePoint] = []
    var volume: [ProgressValuePoint] = []
    /// Peso promedio de las series de trabajo, en kilogramos.
    var averageWeightKg: Double?
    /// Intensidad media relativa (0–1).
    var intensity: Double?
    var sessionCount: Int = 0

    static func make(exerciseID: String, snapshot: TrainingSnapshot, range: ProgressRange,
                     formula: OneRepMax.Formula, unit: WeightUnit) -> ProgressExerciseSeries {
        var series = ProgressExerciseSeries()
        let cutoff: Date? = range.cutoff(now: snapshot.now)
        let all: [ExerciseSessionRecord] = snapshot.history(for: exerciseID)
        let filtered: [ExerciseSessionRecord] = all.filter { (record: ExerciseSessionRecord) -> Bool in
            guard let cutoff else { return true }
            return record.date >= cutoff
        }
        let chronological: [ExerciseSessionRecord] = Array(filtered.reversed())
        let definition: ExerciseDefinition? = ExerciseLibrary.resolve(exerciseID)
        var weightSum: Double = 0
        var weightCount: Int = 0
        for record in chronological {
            let workSets: [SetRecord] = record.workSets
            let reliable: [SetRecord] = workSets.filter { OneRepMax.isReliable(reps: $0.reps) && $0.weight > 0 }
            let estimates: [Double] = reliable.map { OneRepMax.estimate(weight: $0.weight, reps: $0.reps, formula: formula) }
            if let best = estimates.max(), best > 0 {
                series.oneRepMax.append(ProgressValuePoint(date: record.date, value: unit.fromKilograms(best)))
            }
            let top: Double = workSets.map { $0.weight }.max() ?? 0
            if top > 0 {
                series.maxWeight.append(ProgressValuePoint(date: record.date, value: unit.fromKilograms(top)))
            }
            let volumeKg: Double = sessionVolume(record: record, definition: definition, bodyweight: snapshot.bodyweight)
            series.volume.append(ProgressValuePoint(date: record.date, value: unit.fromKilograms(volumeKg)))
            for set in workSets where set.weight > 0 {
                weightSum += set.weight
                weightCount += 1
            }
        }
        series.sessionCount = chronological.count
        series.averageWeightKg = weightCount > 0 ? weightSum / Double(weightCount) : nil
        series.intensity = PeriodStats.averageRelativeIntensity(of: chronological)
        return series
    }

    private static func sessionVolume(record: ExerciseSessionRecord, definition: ExerciseDefinition?,
                                      bodyweight: Double?) -> Double {
        if let definition {
            return VolumeCalculator.volume(of: record, exercise: definition, bodyweight: bodyweight)
        }
        return record.workSets.reduce(0.0) { (total: Double, set: SetRecord) -> Double in
            total + set.weight * Double(set.reps)
        }
    }
}

struct ProgressExerciseCard: View {
    let snapshot: TrainingSnapshot
    let range: ProgressRange

    @Environment(AppSettings.self) private var settings
    @Environment(\.accent) private var accent
    @State private var selectedID: String?
    @State private var metricIndex: Int = 0

    init(snapshot: TrainingSnapshot, range: ProgressRange) {
        self.snapshot = snapshot
        self.range = range
    }

    var body: some View {
        let ids: [String] = snapshot.trainedExerciseIDs
        let current: String? = currentID(in: ids)
        return OLCard {
            VStack(alignment: .leading, spacing: OL.Space.m) {
                SectionHeader(title: String(localized: "Progreso por ejercicio"))
                if let current {
                    exerciseMenu(ids: ids, current: current)
                    ProgressChipRow(titles: metricTitles, selection: $metricIndex)
                    ProgressExerciseDetail(series: makeSeries(current), metricIndex: metricIndex)
                } else {
                    ProgressFootnote(text: String(localized: "Todavía no hay ejercicios con series de trabajo registradas."))
                }
            }
        }
    }

    private var metricTitles: [String] {
        [String(localized: "1RM estimado"), String(localized: "Peso máximo"), String(localized: "Volumen")]
    }

    private func currentID(in ids: [String]) -> String? {
        if let selectedID, ids.contains(selectedID) { return selectedID }
        return ids.first
    }

    private func makeSeries(_ exerciseID: String) -> ProgressExerciseSeries {
        ProgressExerciseSeries.make(exerciseID: exerciseID, snapshot: snapshot, range: range,
                                    formula: settings.oneRepMaxFormula, unit: settings.unit)
    }

    private func exerciseName(_ id: String) -> String {
        ExerciseLibrary.shared.exercise(id: id)?.name.localized ?? id
    }

    private func exerciseMenu(ids: [String], current: String) -> some View {
        Menu {
            ForEach(ids, id: \.self) { (id: String) in
                Button(exerciseName(id)) {
                    selectedID = id
                }
            }
        } label: {
            HStack(spacing: OL.Space.s) {
                Text(exerciseName(current))
                    .font(.olBodyStrong)
                    .foregroundStyle(OL.Palette.textPrimary)
                    .lineLimit(1)
                Spacer(minLength: OL.Space.s)
                Image(systemName: "chevron.up.chevron.down")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(accent)
            }
            .padding(OL.Space.m)
            .background(OL.Palette.surfaceRaised, in: RoundedRectangle(cornerRadius: OL.Radius.tile, style: .continuous))
        }
    }
}

struct ProgressExerciseDetail: View {
    let series: ProgressExerciseSeries
    let metricIndex: Int

    @Environment(AppSettings.self) private var settings
    @Environment(\.accent) private var accent

    var body: some View {
        VStack(alignment: .leading, spacing: OL.Space.m) {
            OLLabel(chartLabel)
            chart
            HStack(alignment: .top, spacing: OL.Space.m) {
                StatTile(title: String(localized: "Peso promedio"), value: averageWeightText,
                         unit: averageWeightUnit, change: nil, compact: true)
                StatTile(title: String(localized: "Intensidad media"), value: intensityText,
                         unit: nil, change: nil, compact: true)
                StatTile(title: String(localized: "Sesiones"), value: "\(series.sessionCount)",
                         unit: nil, change: nil, compact: true)
            }
            ProgressFootnote(text: footnote)
        }
    }

    private var points: [ProgressValuePoint] {
        switch metricIndex {
        case 0: return series.oneRepMax
        case 1: return series.maxWeight
        default: return series.volume
        }
    }

    private var chartLabel: String {
        let unit: String = settings.unit.symbol
        switch metricIndex {
        case 0: return String(localized: "1RM estimado por sesión") + " (\(unit))"
        case 1: return String(localized: "Peso máximo por sesión") + " (\(unit))"
        default: return String(localized: "Volumen por sesión") + " (\(unit))"
        }
    }

    @ViewBuilder
    private var chart: some View {
        let data: [ProgressValuePoint] = points
        if data.isEmpty {
            ProgressFootnote(text: String(localized: "Sin datos de este ejercicio en el rango seleccionado."))
        } else {
            ProgressLineChart(points: data, tint: accent, height: 180)
        }
    }

    private var averageWeightText: String {
        guard let kg = series.averageWeightKg else { return "—" }
        return settings.weightValueText(kg)
    }

    private var averageWeightUnit: String? {
        series.averageWeightKg == nil ? nil : settings.unit.symbol
    }

    private var intensityText: String {
        guard let intensity = series.intensity else { return "—" }
        return ProgressFormat.percent(intensity)
    }

    private var footnote: String {
        let formula: String = settings.oneRepMaxFormula == .epley ? "Epley" : "Brzycki"
        return String(localized: "El 1RM es una estimación (\(formula)) a partir de series de hasta 12 repeticiones, no una medición. La intensidad media compara el peso de cada serie con el 1RM estimado de su propia sesión.")
    }
}

// MARK: - Accesos

struct ProgressEntriesCard: View {
    let snapshot: TrainingSnapshot

    var body: some View {
        OLCard {
            VStack(alignment: .leading, spacing: OL.Space.l) {
                SectionHeader(title: String(localized: "Explorar"))
                trainingLinks
                bodyLinks
            }
        }
    }

    @ViewBuilder
    private var trainingLinks: some View {
        NavigationLink {
            PersonalRecordsView()
        } label: {
            ProgressLinkRow(systemImage: "trophy.fill", title: String(localized: "Récords personales"),
                            subtitle: String(localized: "Tus mejores marcas por ejercicio"))
        }
        .buttonStyle(PressScaleStyle())
        NavigationLink {
            MuscleMapScreen()
        } label: {
            ProgressLinkRow(systemImage: "figure.arms.open", title: String(localized: "Mapa muscular"),
                            subtitle: String(localized: "Volumen, frecuencia, recuperación y equilibrio"))
        }
        .buttonStyle(PressScaleStyle())
        NavigationLink {
            ConsistencyCalendarScreen()
        } label: {
            ProgressLinkRow(systemImage: "square.grid.3x3.fill", title: String(localized: "Calendario de constancia"),
                            subtitle: streakText)
        }
        .buttonStyle(PressScaleStyle())
        NavigationLink {
            ChallengesView()
        } label: {
            ProgressLinkRow(systemImage: "flag.checkered", title: String(localized: "Desafíos"),
                            subtitle: String(localized: "Objetivos de constancia, fuerza y volumen"))
        }
        .buttonStyle(PressScaleStyle())
    }

    @ViewBuilder
    private var bodyLinks: some View {
        NavigationLink {
            BodyTrackingView()
        } label: {
            ProgressLinkRow(systemImage: "scalemass.fill", title: String(localized: "Seguimiento corporal"),
                            subtitle: String(localized: "Peso, composición y perímetros. Privado."))
        }
        .buttonStyle(PressScaleStyle())
        NavigationLink {
            ProgressPhotosView()
        } label: {
            ProgressLinkRow(systemImage: "camera.fill", title: String(localized: "Fotos de progreso"),
                            subtitle: String(localized: "Compara tu físico. Nunca se comparten solas."))
        }
        .buttonStyle(PressScaleStyle())
    }

    private var streakText: String {
        String(localized: "Racha actual: \(snapshot.streak)")
    }
}

// MARK: - Historial

struct ProgressHistoryCard: View {
    let snapshot: TrainingSnapshot

    @Environment(AppSettings.self) private var settings
    @Environment(\.accent) private var accent

    var body: some View {
        let recent: [SessionRecord] = Array(snapshot.sessions.prefix(6))
        return OLCard {
            VStack(alignment: .leading, spacing: OL.Space.l) {
                SectionHeader(title: String(localized: "Historial"))
                ForEach(recent) { (session: SessionRecord) in
                    NavigationLink {
                        SessionDetailView(sessionID: session.id)
                    } label: {
                        row(session)
                    }
                    .buttonStyle(PressScaleStyle())
                }
                if snapshot.sessions.count > recent.count {
                    NavigationLink {
                        ProgressHistoryListView()
                    } label: {
                        Text("Ver todo el historial (\(snapshot.sessions.count))")
                            .font(.olBodyStrong)
                            .foregroundStyle(accent)
                    }
                }
            }
        }
    }

    private func row(_ session: SessionRecord) -> ProgressSessionRow {
        ProgressSessionRow(name: session.name, date: session.date, durationSeconds: session.durationSeconds,
                           volumeText: settings.volumeText(snapshot.volume(of: session)), isPartial: session.isPartial)
    }
}

/// Historial completo de sesiones.
struct ProgressHistoryListView: View {
    @Environment(\.modelContext) private var context
    @Environment(AppSettings.self) private var settings
    @State private var snapshot: TrainingSnapshot?

    var body: some View {
        ScrollView {
            LazyVStack(spacing: OL.Space.m) {
                if let snapshot {
                    rows(snapshot)
                }
            }
            .padding(OL.Space.l)
        }
        .olScreenBackground()
        .navigationTitle("Historial")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            snapshot = StatsService.snapshot(context: context)
        }
    }

    private func rows(_ snapshot: TrainingSnapshot) -> some View {
        ForEach(snapshot.sessions) { (session: SessionRecord) in
            NavigationLink {
                SessionDetailView(sessionID: session.id)
            } label: {
                OLCard(padding: OL.Space.m) {
                    ProgressSessionRow(name: session.name, date: session.date,
                                       durationSeconds: session.durationSeconds,
                                       volumeText: settings.volumeText(snapshot.volume(of: session)),
                                       isPartial: session.isPartial)
                }
            }
            .buttonStyle(PressScaleStyle())
        }
    }
}
