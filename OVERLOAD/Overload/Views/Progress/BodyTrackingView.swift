import SwiftUI
import SwiftData
import Charts
import OverloadKit

/// Métricas corporales comparables.
enum BodyMetric: String, CaseIterable, Identifiable {
    case weight, muscleMass, bodyFat, arm, chest, waist, leg, shoulders

    var id: String { rawValue }

    var title: String {
        switch self {
        case .weight: return String(localized: "Peso")
        case .muscleMass: return String(localized: "Masa muscular")
        case .bodyFat: return String(localized: "Grasa corporal")
        case .arm: return String(localized: "Brazos")
        case .chest: return String(localized: "Pecho")
        case .waist: return String(localized: "Cintura")
        case .leg: return String(localized: "Piernas")
        case .shoulders: return String(localized: "Hombros")
        }
    }

    /// Valor almacenado (kg, % o cm).
    func storedValue(of measurement: BodyMeasurement) -> Double? {
        switch self {
        case .weight: return measurement.weight
        case .muscleMass: return measurement.muscleMass
        case .bodyFat: return measurement.bodyFat
        case .arm: return measurement.arm
        case .chest: return measurement.chest
        case .waist: return measurement.waist
        case .leg: return measurement.leg
        case .shoulders: return measurement.shoulders
        }
    }

    var isMass: Bool { self == .weight || self == .muscleMass }

    func unitSymbol(unit: WeightUnit) -> String {
        if isMass { return unit.symbol }
        if self == .bodyFat { return "%" }
        return "cm"
    }

    /// Valor en la unidad que ve el usuario.
    func displayValue(_ stored: Double, unit: WeightUnit) -> Double {
        isMass ? unit.fromKilograms(stored) : stored
    }

    func text(_ stored: Double, unit: WeightUnit) -> String {
        "\(OverloadFormat.number(displayValue(stored, unit: unit), maxDecimals: 1)) \(unitSymbol(unit: unit))"
    }

    /// +1 = el cambio va a favor del objetivo, −1 = en contra, 0 = neutro.
    func tone(delta: Double, goal: TrainingGoal) -> Int {
        if abs(delta) < 0.0001 { return 0 }
        let up: Bool = delta > 0
        switch self {
        case .weight:
            switch goal {
            case .cut: return up ? -1 : 1
            case .bulk: return up ? 1 : -1
            case .maintain: return 0
            }
        case .muscleMass:
            return up ? 1 : -1
        case .bodyFat, .waist:
            if up { return goal == .bulk ? 0 : -1 }
            return 1
        case .arm, .chest, .leg, .shoulders:
            if goal == .bulk { return up ? 1 : -1 }
            return 0
        }
    }
}

enum BodySource {
    static let all: [String] = ["manual", "inbody", "scale"]

    static func name(_ raw: String) -> String {
        switch raw {
        case "inbody": return "InBody"
        case "scale": return String(localized: "Báscula")
        case "health": return String(localized: "Apple Salud")
        default: return String(localized: "Manual")
        }
    }
}

/// Medición que se edita (o `nil` para crear una nueva).
struct BodyFormTarget: Identifiable {
    let id: UUID = UUID()
    let measurement: BodyMeasurement?
}

/// Seguimiento corporal: peso, composición y perímetros. Todo es privado.
struct BodyTrackingView: View {
    @Environment(\.modelContext) private var context
    @Environment(AppSettings.self) private var settings
    @Environment(\.accent) private var accent
    @Query(sort: \BodyMeasurement.date, order: .reverse) private var measurements: [BodyMeasurement]

    @State private var formTarget: BodyFormTarget?
    @State private var isImporting: Bool = false
    @State private var importMessage: String?

    var body: some View {
        ScrollView {
            VStack(spacing: OL.Space.l) {
                BodyGoalCard()
                actionsCard
                chartsSection
                comparisonSection
                listSection
                privacyNote
            }
            .padding(OL.Space.l)
        }
        .olScreenBackground()
        .navigationTitle("Seguimiento corporal")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $formTarget) { (target: BodyFormTarget) in
            BodyMeasurementFormView(measurement: target.measurement)
        }
    }

    private var actionsCard: some View {
        OLCard {
            VStack(alignment: .leading, spacing: OL.Space.m) {
                PrimaryButton(title: String(localized: "Añadir medición"), systemImage: "plus") {
                    formTarget = BodyFormTarget(measurement: nil)
                }
                SecondaryButton(title: importTitle, systemImage: "heart.fill") {
                    importFromHealth()
                }
                .disabled(isImporting)
                if let importMessage {
                    ProgressFootnote(text: importMessage)
                }
            }
        }
    }

    private var importTitle: String {
        isImporting ? String(localized: "Importando…") : String(localized: "Importar peso de Apple Salud")
    }

    @ViewBuilder
    private var chartsSection: some View {
        let weights: [ProgressValuePoint] = points(for: .weight)
        let fats: [ProgressValuePoint] = points(for: .bodyFat)
        if weights.count >= 2 {
            BodyChartCard(title: String(localized: "Peso") + " (\(settings.unit.symbol))", points: weights)
        }
        if fats.count >= 2 {
            BodyChartCard(title: String(localized: "Grasa corporal") + " (%)", points: fats)
        }
    }

    @ViewBuilder
    private var comparisonSection: some View {
        if measurements.count >= 2 {
            BodyCompareCard(measurements: measurements)
        }
    }

    @ViewBuilder
    private var listSection: some View {
        if measurements.isEmpty {
            OLCard {
                EmptyStateView(
                    systemImage: "scalemass",
                    title: String(localized: "Sin mediciones"),
                    message: String(localized: "Registra tu peso, tu composición corporal o tus perímetros para ver tu evolución.")
                )
            }
        } else {
            OLCard {
                VStack(alignment: .leading, spacing: OL.Space.m) {
                    SectionHeader(title: String(localized: "Mediciones"))
                    ForEach(measurements) { (measurement: BodyMeasurement) in
                        Button {
                            formTarget = BodyFormTarget(measurement: measurement)
                        } label: {
                            BodyMeasurementRow(measurement: measurement)
                        }
                        .buttonStyle(PressScaleStyle())
                    }
                }
            }
        }
    }

    private var privacyNote: some View {
        HStack(alignment: .top, spacing: OL.Space.s) {
            Image(systemName: "lock.fill")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(OL.Palette.textTertiary)
            ProgressFootnote(text: String(localized: "Tus mediciones y fotos son privadas y no salen del dispositivo. Solo se escribe tu peso en Apple Salud si has activado esa integración."))
        }
    }

    private func points(for metric: BodyMetric) -> [ProgressValuePoint] {
        var result: [ProgressValuePoint] = []
        for measurement in measurements.reversed() {
            guard let stored = metric.storedValue(of: measurement) else { continue }
            let shown: Double = metric.displayValue(stored, unit: settings.unit)
            result.append(ProgressValuePoint(date: measurement.date, value: shown))
        }
        return result
    }

    private func importFromHealth() {
        isImporting = true
        importMessage = nil
        Task { @MainActor in
            let message: String = await performImport()
            importMessage = message
            isImporting = false
        }
    }

    @MainActor
    private func performImport() async -> String {
        let health: HealthKitService = ServiceHub.shared.health
        guard health.isAvailable else {
            return String(localized: "Apple Salud no está disponible en este dispositivo.")
        }
        let granted: Bool = await health.requestAuthorization()
        let sample: (kg: Double, date: Date)? = await health.latestBodyMass()
        guard let sample else {
            if granted {
                return String(localized: "No se encontró ningún peso en Apple Salud, o la app no tiene permiso de lectura.")
            }
            return String(localized: "No se pudo acceder a Apple Salud. Revisa los permisos en Ajustes.")
        }
        let duplicate: Bool = measurements.contains { (item: BodyMeasurement) -> Bool in
            guard let weight = item.weight else { return false }
            return abs(item.date.timeIntervalSince(sample.date)) < 60 && abs(weight - sample.kg) < 0.05
        }
        if duplicate {
            return String(localized: "El último peso de Apple Salud ya estaba registrado.")
        }
        let measurement = BodyMeasurement(date: sample.date)
        measurement.weight = sample.kg
        measurement.source = "health"
        context.insert(measurement)
        try? context.save()
        ProgressPlatform.refreshWidgets(context: context)
        Haptics.success()
        let text: String = settings.weightText(sample.kg)
        return String(localized: "Importado: \(text) (\(ProgressFormat.day(sample.date))).")
    }
}

// MARK: - Objetivo

struct BodyGoalCard: View {
    @Environment(AppSettings.self) private var settings

    var body: some View {
        OLCard {
            VStack(alignment: .leading, spacing: OL.Space.m) {
                OLLabel(String(localized: "Objetivo"))
                HStack(spacing: OL.Space.s) {
                    ForEach(TrainingGoal.allCases) { (goal: TrainingGoal) in
                        Button {
                            Haptics.tap()
                            settings.goal = goal
                        } label: {
                            Chip(text: goal.name.localized, isSelected: settings.goal == goal)
                        }
                        .buttonStyle(PressScaleStyle())
                    }
                }
                ProgressFootnote(text: String(localized: "El objetivo decide qué cambios se muestran en verde o en rojo al comparar mediciones."))
            }
        }
    }
}

// MARK: - Gráfica

struct BodyChartCard: View {
    let title: String
    let points: [ProgressValuePoint]

    @Environment(\.accent) private var accent

    var body: some View {
        OLCard {
            VStack(alignment: .leading, spacing: OL.Space.m) {
                OLLabel(title)
                ProgressLineChart(points: points, tint: accent, height: 170)
            }
        }
    }
}

// MARK: - Fila

struct BodyMeasurementRow: View {
    let measurement: BodyMeasurement

    @Environment(AppSettings.self) private var settings

    var body: some View {
        HStack(spacing: OL.Space.m) {
            VStack(alignment: .leading, spacing: 2) {
                Text(ProgressFormat.day(measurement.date))
                    .font(.olBodyStrong)
                    .foregroundStyle(OL.Palette.textPrimary)
                Text(detailText)
                    .font(.olCaption)
                    .foregroundStyle(OL.Palette.textSecondary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
            }
            Spacer(minLength: OL.Space.s)
            Text(weightText)
                .font(.olNumber(16, weight: .semibold))
                .foregroundStyle(OL.Palette.textPrimary)
            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(OL.Palette.textTertiary)
        }
        .contentShape(Rectangle())
    }

    private var weightText: String {
        guard let weight = measurement.weight else { return "—" }
        return settings.weightText(weight)
    }

    private var detailText: String {
        var parts: [String] = [BodySource.name(measurement.source)]
        if let fat = measurement.bodyFat {
            parts.append(String(localized: "Grasa") + " " + BodyMetric.bodyFat.text(fat, unit: settings.unit))
        }
        if let muscle = measurement.muscleMass {
            parts.append(String(localized: "Músculo") + " " + BodyMetric.muscleMass.text(muscle, unit: settings.unit))
        }
        if let waist = measurement.waist {
            parts.append(String(localized: "Cintura") + " " + BodyMetric.waist.text(waist, unit: settings.unit))
        }
        return parts.joined(separator: " · ")
    }
}

// MARK: - Comparación

struct BodyCompareRowData: Identifiable {
    let metric: BodyMetric
    let fromText: String
    let toText: String
    let deltaText: String
    let tone: Int

    var id: String { metric.rawValue }
}

struct BodyCompareCard: View {
    /// De la más reciente a la más antigua.
    let measurements: [BodyMeasurement]

    @Environment(AppSettings.self) private var settings
    @State private var fromID: UUID?
    @State private var toID: UUID?

    var body: some View {
        let from: BodyMeasurement? = resolvedFrom
        let to: BodyMeasurement? = resolvedTo
        return OLCard {
            VStack(alignment: .leading, spacing: OL.Space.m) {
                SectionHeader(title: String(localized: "Comparar mediciones"))
                HStack(spacing: OL.Space.m) {
                    picker(title: String(localized: "Desde"), current: from) { (id: UUID) in fromID = id }
                    picker(title: String(localized: "Hasta"), current: to) { (id: UUID) in toID = id }
                }
                if let from, let to {
                    BodyCompareTable(rows: rows(from: from, to: to), elapsedText: elapsedText(from: from, to: to))
                }
            }
        }
    }

    private var resolvedFrom: BodyMeasurement? {
        if let fromID, let match = measurements.first(where: { $0.id == fromID }) { return match }
        return measurements.last
    }

    private var resolvedTo: BodyMeasurement? {
        if let toID, let match = measurements.first(where: { $0.id == toID }) { return match }
        return measurements.first
    }

    private func picker(title: String, current: BodyMeasurement?, onPick: @escaping (UUID) -> Void) -> some View {
        let currentText: String = current.map { ProgressFormat.day($0.date) } ?? "—"
        return VStack(alignment: .leading, spacing: OL.Space.xs) {
            OLLabel(title)
            Menu {
                ForEach(measurements) { (item: BodyMeasurement) in
                    Button(ProgressFormat.day(item.date)) {
                        onPick(item.id)
                    }
                }
            } label: {
                BodyMenuLabel(text: currentText)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func elapsedText(from: BodyMeasurement, to: BodyMeasurement) -> String {
        let days: Int = ProgressFormat.daysBetween(from.date, to.date)
        return String(localized: "Tiempo transcurrido: \(days) días")
    }

    private func rows(from: BodyMeasurement, to: BodyMeasurement) -> [BodyCompareRowData] {
        var result: [BodyCompareRowData] = []
        let unit: WeightUnit = settings.unit
        for metric in BodyMetric.allCases {
            let first: Double? = metric.storedValue(of: from)
            let second: Double? = metric.storedValue(of: to)
            if first == nil && second == nil { continue }
            let fromText: String = first.map { metric.text($0, unit: unit) } ?? "—"
            let toText: String = second.map { metric.text($0, unit: unit) } ?? "—"
            var deltaText: String = "—"
            var tone: Int = 0
            if let first, let second {
                let delta: Double = second - first
                let shown: Double = metric.displayValue(second, unit: unit) - metric.displayValue(first, unit: unit)
                deltaText = "\(ProgressFormat.signed(shown)) \(metric.unitSymbol(unit: unit))"
                tone = metric.tone(delta: delta, goal: settings.goal)
            }
            result.append(BodyCompareRowData(metric: metric, fromText: fromText, toText: toText,
                                             deltaText: deltaText, tone: tone))
        }
        return result
    }
}

struct BodyMenuLabel: View {
    let text: String

    @Environment(\.accent) private var accent

    var body: some View {
        HStack(spacing: OL.Space.s) {
            Text(text)
                .font(.olBodyStrong)
                .foregroundStyle(OL.Palette.textPrimary)
                .lineLimit(1)
            Spacer(minLength: 0)
            Image(systemName: "chevron.up.chevron.down")
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(accent)
        }
        .padding(OL.Space.m)
        .background(OL.Palette.surfaceRaised, in: RoundedRectangle(cornerRadius: OL.Radius.tile, style: .continuous))
    }
}

struct BodyCompareTable: View {
    let rows: [BodyCompareRowData]
    let elapsedText: String

    var body: some View {
        VStack(alignment: .leading, spacing: OL.Space.m) {
            if rows.isEmpty {
                ProgressFootnote(text: String(localized: "Estas dos mediciones no tienen datos en común."))
            } else {
                ForEach(rows) { (row: BodyCompareRowData) in
                    BodyCompareRow(row: row)
                }
            }
            ProgressFootnote(text: elapsedText)
        }
    }
}

struct BodyCompareRow: View {
    let row: BodyCompareRowData

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: OL.Space.s) {
            VStack(alignment: .leading, spacing: 2) {
                Text(row.metric.title)
                    .font(.olBodyStrong)
                    .foregroundStyle(OL.Palette.textPrimary)
                Text("\(row.fromText) → \(row.toText)")
                    .font(.olCaption.monospacedDigit())
                    .foregroundStyle(OL.Palette.textSecondary)
            }
            Spacer(minLength: OL.Space.s)
            Text(row.deltaText)
                .font(.olNumber(16, weight: .semibold))
                .foregroundStyle(toneColor)
        }
    }

    private var toneColor: Color {
        if row.tone > 0 { return OL.Palette.positive }
        if row.tone < 0 { return OL.Palette.negative }
        return OL.Palette.textPrimary
    }
}
