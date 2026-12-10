import SwiftUI
import SwiftData
import Charts
import UIKit
import OverloadKit

struct ExerciseDetailChartPoint: Identifiable {
    let date: Date
    /// 1RM estimado en la unidad del usuario.
    let value: Double

    var id: Date { date }
}

/// Mejores marcas del ejercicio (en kilogramos).
struct ExerciseDetailBests {
    var maxWeight: Double = 0
    var bestOneRepMax: Double = 0
    var bestVolume: Double = 0
    var sessions: Int = 0
}

/// Ficha de un ejercicio: músculos, técnica, ajustes de progresión e historial.
struct ExerciseDetailView: View {
    let exercise: ExerciseDefinition

    @Environment(\.modelContext) private var context
    @Environment(AppSettings.self) private var settings
    @Environment(\.accent) private var accent

    @State private var history: [ExerciseSessionRecord] = []
    @State private var bests = ExerciseDetailBests()
    @State private var exerciseSettings: ExerciseSettings?
    @State private var customPhoto: UIImage?
    @State private var didLoad = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: OL.Space.l) {
                aboutBlock
                historyBlock
                settingsCard
                alternativesCard
            }
            .padding(OL.Space.l)
        }
        .scrollDismissesKeyboard(.interactively)
        .olScreenBackground()
        .navigationTitle(exercise.name.localized)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear(perform: load)
        .onDisappear {
            try? context.save()
        }
    }

    @ViewBuilder
    private var aboutBlock: some View {
        header
        photoCard
        musclesCard
        summaryCard
        stepsCard(title: String(localized: "Técnica"), items: exercise.technique, numbered: true)
        stepsCard(title: String(localized: "Errores comunes"), items: exercise.mistakes, numbered: false)
    }

    @ViewBuilder
    private var historyBlock: some View {
        bestsCard
        chartCard
        recentCard
    }

    // MARK: Cabecera

    private var header: some View {
        VStack(alignment: .leading, spacing: OL.Space.s) {
            Text(exercise.name.es)
                .font(.olDisplay(24))
                .foregroundStyle(OL.Palette.textPrimary)
            if exercise.name.en != exercise.name.es {
                Text(exercise.name.en)
                    .font(.olBody)
                    .foregroundStyle(OL.Palette.textSecondary)
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: OL.Space.s) {
                    Chip(text: exercise.equipment.name.localized)
                    Chip(text: exercise.pattern.name.localized)
                    Chip(text: exercise.difficulty.name.localized)
                    Chip(text: kindText)
                    if exercise.isCustom {
                        Chip(text: String(localized: "Propio"), isSelected: true)
                    }
                }
            }
        }
    }

    private var kindText: String {
        if exercise.isCompound {
            return String(localized: "Compuesto")
        }
        return String(localized: "Aislamiento")
    }

    @ViewBuilder
    private var photoCard: some View {
        if let customPhoto {
            Image(uiImage: customPhoto)
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity)
                .frame(height: 220)
                .clipShape(RoundedRectangle(cornerRadius: OL.Radius.card, style: .continuous))
        }
    }

    // MARK: Músculos

    private var muscleIntensity: [MuscleGroup: Double] {
        var result: [MuscleGroup: Double] = [:]
        for muscle in exercise.secondary {
            result[muscle] = 0.45
        }
        result[exercise.primary] = 1
        return result
    }

    private var musclesCard: some View {
        OLCard {
            VStack(alignment: .leading, spacing: OL.Space.m) {
                OLLabel(String(localized: "Músculos implicados"))
                MuscleMapPair(intensity: muscleIntensity)
                    .frame(height: 240)
                    .frame(maxWidth: .infinity)
                muscleLine(title: String(localized: "Principal"), text: exercise.primary.name.localized, strong: true)
                if !exercise.secondary.isEmpty {
                    muscleLine(
                        title: String(localized: "Secundarios"),
                        text: exercise.secondary.map { $0.name.localized }.joined(separator: ", "),
                        strong: false
                    )
                }
            }
        }
    }

    private func muscleLine(title: String, text: String, strong: Bool) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: OL.Space.s) {
            Circle()
                .fill(accent.opacity(strong ? 1 : 0.45))
                .frame(width: 8, height: 8)
            Text(title)
                .font(.olCaption)
                .foregroundStyle(OL.Palette.textSecondary)
            Text(text)
                .font(.olBodyStrong)
                .foregroundStyle(OL.Palette.textPrimary)
        }
    }

    // MARK: Texto

    @ViewBuilder
    private var summaryCard: some View {
        let text: String = exercise.summary.localized
        if !text.isEmpty {
            OLCard {
                VStack(alignment: .leading, spacing: OL.Space.s) {
                    OLLabel(String(localized: "Descripción"))
                    Text(text)
                        .font(.olBody)
                        .foregroundStyle(OL.Palette.textPrimary)
                }
            }
        }
    }

    @ViewBuilder
    private func stepsCard(title: String, items: [L10n], numbered: Bool) -> some View {
        if !items.isEmpty {
            OLCard {
                VStack(alignment: .leading, spacing: OL.Space.m) {
                    OLLabel(title)
                    ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                        ExerciseDetailStepRow(index: index + 1, text: item.localized, numbered: numbered)
                    }
                }
            }
        }
    }

    // MARK: Marcas e historial

    @ViewBuilder
    private var bestsCard: some View {
        if bests.sessions > 0 {
            OLCard {
                VStack(alignment: .leading, spacing: OL.Space.m) {
                    OLLabel(String(localized: "Tus mejores marcas"))
                    HStack(alignment: .top, spacing: OL.Space.m) {
                        StatTile(title: String(localized: "Peso máximo"), value: settings.weightText(bests.maxWeight), compact: true)
                        StatTile(title: String(localized: "1RM estimado"), value: oneRepMaxText, compact: true)
                    }
                    HStack(alignment: .top, spacing: OL.Space.m) {
                        StatTile(title: String(localized: "Mejor volumen"), value: settings.volumeText(bests.bestVolume), compact: true)
                        StatTile(title: String(localized: "Sesiones"), value: "\(bests.sessions)", compact: true)
                    }
                    Text("El 1RM es una estimación (fórmula de Epley) a partir de series de hasta 12 repeticiones, no una medición.")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(OL.Palette.textTertiary)
                }
            }
        }
    }

    private var oneRepMaxText: String {
        if bests.bestOneRepMax > 0 {
            return settings.weightText(bests.bestOneRepMax)
        }
        return "—"
    }

    private var chartPoints: [ExerciseDetailChartPoint] {
        var points: [ExerciseDetailChartPoint] = []
        for record in history {
            let best: Double = OneRepMax.best(in: record)
            if best > 0 {
                points.append(ExerciseDetailChartPoint(date: record.date, value: settings.unit.fromKilograms(best)))
            }
        }
        return points.sorted { $0.date < $1.date }
    }

    @ViewBuilder
    private var chartCard: some View {
        let points: [ExerciseDetailChartPoint] = chartPoints
        if points.count >= 2 {
            OLCard {
                VStack(alignment: .leading, spacing: OL.Space.m) {
                    OLLabel(String(localized: "1RM estimado por sesión (\(settings.unit.symbol))"))
                    ExerciseDetailChart(points: points)
                        .frame(height: 180)
                }
            }
        }
    }

    @ViewBuilder
    private var recentCard: some View {
        let recent: [ExerciseSessionRecord] = Array(history.filter { !$0.workSets.isEmpty }.prefix(6))
        OLCard {
            VStack(alignment: .leading, spacing: OL.Space.m) {
                OLLabel(String(localized: "Sesiones recientes"))
                if recent.isEmpty {
                    Text("Todavía no has registrado este ejercicio. Tu historial aparecerá aquí.")
                        .font(.olCaption)
                        .foregroundStyle(OL.Palette.textSecondary)
                } else {
                    ForEach(Array(recent.enumerated()), id: \.offset) { _, record in
                        recentRow(record)
                    }
                }
            }
        }
    }

    private func recentRow(_ record: ExerciseSessionRecord) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(record.date.formatted(date: .abbreviated, time: .omitted))
                .font(.olCaption)
                .foregroundStyle(OL.Palette.textSecondary)
            Text(TrainFormat.setsSummary(record.workSets, settings: settings))
                .font(.olNumber(15, weight: .semibold))
                .foregroundStyle(OL.Palette.textPrimary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Ajustes y alternativas

    @ViewBuilder
    private var settingsCard: some View {
        if let exerciseSettings {
            ExerciseDetailSettingsCard(model: exerciseSettings)
        }
    }

    private var alternatives: [ExerciseDefinition] {
        exercise.alternatives.compactMap { ExerciseLibrary.shared.exercise(id: $0) }
    }

    @ViewBuilder
    private var alternativesCard: some View {
        let items: [ExerciseDefinition] = alternatives
        if !items.isEmpty {
            OLCard {
                VStack(alignment: .leading, spacing: OL.Space.s) {
                    OLLabel(String(localized: "Alternativas"))
                    ForEach(items) { item in
                        NavigationLink {
                            ExerciseDetailView(exercise: item)
                        } label: {
                            alternativeRow(item)
                        }
                        .buttonStyle(PressScaleStyle())
                    }
                }
            }
        }
    }

    private func alternativeRow(_ item: ExerciseDefinition) -> some View {
        HStack(spacing: OL.Space.s) {
            VStack(alignment: .leading, spacing: 2) {
                Text(item.name.localized)
                    .font(.olBodyStrong)
                    .foregroundStyle(OL.Palette.textPrimary)
                    .multilineTextAlignment(.leading)
                Text(item.equipment.name.localized)
                    .font(.olCaption)
                    .foregroundStyle(OL.Palette.textSecondary)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(OL.Palette.textTertiary)
        }
        .frame(minHeight: 44)
        .contentShape(Rectangle())
    }

    // MARK: Carga

    private func load() {
        guard !didLoad else { return }
        didLoad = true
        let repository = WorkoutRepository(context: context)
        let records: [ExerciseSessionRecord] = repository.history(for: exercise.id)
        let bodyweight: Double? = repository.latestBodyweight()
        var result = ExerciseDetailBests()
        for record in records where !record.workSets.isEmpty {
            result.sessions += 1
            let top: Double = record.workSets.map { $0.weight }.max() ?? 0
            result.maxWeight = max(result.maxWeight, top)
            result.bestOneRepMax = max(result.bestOneRepMax, OneRepMax.best(in: record))
            let volume: Double = VolumeCalculator.volume(of: record, exercise: exercise, bodyweight: bodyweight)
            result.bestVolume = max(result.bestVolume, volume)
        }
        history = records
        bests = result
        exerciseSettings = repository.settings(for: exercise.id)
        if exercise.isCustom {
            customPhoto = loadCustomPhoto()
        }
    }

    private func loadCustomPhoto() -> UIImage? {
        let descriptor = FetchDescriptor<CustomExercise>()
        let items: [CustomExercise] = (try? context.fetch(descriptor)) ?? []
        guard let match = items.first(where: { $0.exerciseID == exercise.id }) else { return nil }
        guard let filename = match.mediaFilename else { return nil }
        return PhotoStore.shared.image(named: filename)
    }
}

struct ExerciseDetailStepRow: View {
    let index: Int
    let text: String
    let numbered: Bool

    @Environment(\.accent) private var accent

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: OL.Space.m) {
            marker
                .frame(width: 22, alignment: .leading)
            Text(text)
                .font(.olBody)
                .foregroundStyle(OL.Palette.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    @ViewBuilder
    private var marker: some View {
        if numbered {
            Text("\(index)")
                .font(.olNumber(15))
                .foregroundStyle(accent)
        } else {
            Image(systemName: "xmark")
                .font(.system(size: 11, weight: .heavy))
                .foregroundStyle(OL.Palette.negative)
        }
    }
}

/// Evolución del mejor 1RM estimado por sesión.
struct ExerciseDetailChart: View {
    let points: [ExerciseDetailChartPoint]

    @Environment(\.accent) private var accent

    var body: some View {
        Chart(points) { point in
            LineMark(
                x: .value("Fecha", point.date),
                y: .value("1RM", point.value)
            )
            .interpolationMethod(.monotone)
            .foregroundStyle(accent)
            .lineStyle(StrokeStyle(lineWidth: 2.5, lineCap: .round))
            PointMark(
                x: .value("Fecha", point.date),
                y: .value("1RM", point.value)
            )
            .symbolSize(28)
            .foregroundStyle(accent)
        }
        .chartYScale(domain: .automatic(includesZero: false))
        .chartXAxis {
            AxisMarks(values: .automatic(desiredCount: 4))
        }
    }
}

// MARK: - Ajustes de progresión

/// Ajustes por ejercicio que usa el motor de sobrecarga progresiva.
struct ExerciseDetailSettingsCard: View {
    @Bindable var model: ExerciseSettings

    @Environment(\.modelContext) private var context
    @Environment(AppSettings.self) private var settings
    @State private var customIncrement = ""
    @FocusState private var incrementFocused: Bool

    var body: some View {
        OLCard {
            VStack(alignment: .leading, spacing: OL.Space.l) {
                OLLabel(String(localized: "Ajustes de progresión"))
                incrementBlock
                Divider()
                rangeBlock
                Divider()
                restBlock
            }
        }
        .onChange(of: incrementFocused) { _, isFocused in
            if !isFocused {
                commitCustomIncrement()
            }
        }
    }

    // MARK: Incremento

    private var incrementInUnit: Double {
        settings.unit.fromKilograms(model.increment)
    }

    private var incrementBlock: some View {
        VStack(alignment: .leading, spacing: OL.Space.s) {
            HStack {
                Text("Incremento mínimo")
                    .font(.olBodyStrong)
                    .foregroundStyle(OL.Palette.textPrimary)
                Spacer()
                Text("\(TrainFormat.fieldText(incrementInUnit)) \(settings.unit.symbol)")
                    .font(.olNumber(17))
                    .foregroundStyle(OL.Palette.textPrimary)
            }
            HStack(spacing: OL.Space.s) {
                ForEach(settings.unit.commonIncrements, id: \.self) { value in
                    incrementChip(value)
                }
                customField
            }
            Text("El salto de carga más pequeño que puedes hacer con tu material.")
                .font(.olCaption)
                .foregroundStyle(OL.Palette.textSecondary)
        }
    }

    private func incrementChip(_ value: Double) -> some View {
        let isOn: Bool = abs(incrementInUnit - value) < 0.01
        return Button {
            setIncrement(value)
        } label: {
            Chip(text: TrainFormat.fieldText(value), isSelected: isOn)
        }
        .buttonStyle(PressScaleStyle())
    }

    private var customField: some View {
        TextField("Otro", text: $customIncrement)
            .keyboardType(.decimalPad)
            .multilineTextAlignment(.center)
            .font(.olNumber(14, weight: .semibold))
            .focused($incrementFocused)
            .onSubmit(commitCustomIncrement)
            .frame(width: 64, height: 32)
            .background(OL.Palette.surfaceRaised, in: Capsule())
    }

    private func setIncrement(_ valueInUnit: Double) {
        model.increment = settings.unit.toKilograms(valueInUnit)
        customIncrement = ""
        Haptics.tap()
        save()
    }

    private func commitCustomIncrement() {
        guard let value = TrainFormat.parseDecimal(customIncrement), value > 0 else {
            customIncrement = ""
            return
        }
        model.increment = settings.unit.toKilograms(value)
        customIncrement = ""
        save()
    }

    // MARK: Rango y RIR

    private var rangeBlock: some View {
        VStack(spacing: OL.Space.s) {
            Stepper(value: $model.repMin, in: 1...max(1, model.repMax)) {
                valueRow(String(localized: "Repeticiones mínimas"), value: "\(model.repMin)")
            }
            Stepper(value: $model.repMax, in: min(50, max(1, model.repMin))...50) {
                valueRow(String(localized: "Repeticiones máximas"), value: "\(model.repMax)")
            }
            Stepper(value: $model.targetRIR, in: 0...5, step: 0.5) {
                valueRow(String(localized: "RIR objetivo"), value: TrainFormat.decimal(model.targetRIR))
            }
        }
    }

    // MARK: Descanso

    private var restBlock: some View {
        VStack(alignment: .leading, spacing: OL.Space.s) {
            Stepper(value: $model.restSeconds, in: 0...600, step: 15) {
                valueRow(String(localized: "Descanso"), value: TrainFormat.rest(model.restSeconds))
            }
            HStack(spacing: OL.Space.s) {
                ForEach(TrainFormat.restPresets, id: \.self) { seconds in
                    restChip(seconds)
                }
            }
            Text("Se aplican la próxima vez que añadas este ejercicio a un entrenamiento.")
                .font(.olCaption)
                .foregroundStyle(OL.Palette.textSecondary)
        }
    }

    private func restChip(_ seconds: Int) -> some View {
        Button {
            model.restSeconds = seconds
            Haptics.tap()
            save()
        } label: {
            Chip(text: TrainFormat.rest(seconds), isSelected: model.restSeconds == seconds)
        }
        .buttonStyle(PressScaleStyle())
    }

    private func valueRow(_ title: String, value: String) -> some View {
        HStack {
            Text(title)
                .font(.olBody)
                .foregroundStyle(OL.Palette.textPrimary)
            Spacer()
            Text(value)
                .font(.olNumber(17))
                .foregroundStyle(OL.Palette.textPrimary)
        }
    }

    private func save() {
        try? context.save()
    }
}
