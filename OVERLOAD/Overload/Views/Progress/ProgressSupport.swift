import SwiftUI
import SwiftData
import Charts
import OverloadKit

/// Rango temporal de las estadísticas de progreso.
enum ProgressRange: String, CaseIterable, Identifiable {
    case d30, d60, d90, m6, y1, all

    var id: String { rawValue }

    /// Días del rango; `nil` = todo el historial.
    var days: Int? {
        switch self {
        case .d30: return 30
        case .d60: return 60
        case .d90: return 90
        case .m6: return 182
        case .y1: return 365
        case .all: return nil
        }
    }

    var title: String {
        switch self {
        case .d30: return String(localized: "30 d")
        case .d60: return String(localized: "60 d")
        case .d90: return String(localized: "90 d")
        case .m6: return String(localized: "6 m")
        case .y1: return String(localized: "1 año")
        case .all: return String(localized: "Todo")
        }
    }

    static var titles: [String] {
        ProgressRange.allCases.map { $0.title }
    }

    /// Sesiones del rango (de la más reciente a la más antigua).
    func sessions(in snapshot: TrainingSnapshot) -> [SessionRecord] {
        guard let days else { return snapshot.sessions }
        return snapshot.sessions(lastDays: days)
    }

    /// Fecha de corte del rango; `nil` = sin límite.
    func cutoff(now: Date) -> Date? {
        guard let days else { return nil }
        return now.addingTimeInterval(-Double(days) * 86400)
    }
}

enum ProgressFormat {
    static func day(_ date: Date) -> String {
        date.formatted(date: .abbreviated, time: .omitted)
    }

    static func dayTime(_ date: Date) -> String {
        date.formatted(date: .abbreviated, time: .shortened)
    }

    /// "85 %" a partir de una fracción 0–1.
    static func percent(_ fraction: Double) -> String {
        let value: Int = Int((fraction * 100).rounded())
        return "\(value) %"
    }

    /// Acepta "," y "." como separador decimal. Devuelve `nil` si el texto está vacío o no es un número.
    static func parseDecimal(_ text: String) -> Double? {
        let trimmed: String = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        let normalized: String = trimmed.replacingOccurrences(of: ",", with: ".")
        return Double(normalized)
    }

    /// "+2,5" / "−1,2" / "0".
    static func signed(_ value: Double, maxDecimals: Int = 1) -> String {
        let magnitude: String = OverloadFormat.number(abs(value), maxDecimals: maxDecimals)
        if value > 0.0001 { return "+\(magnitude)" }
        if value < -0.0001 { return "−\(magnitude)" }
        return "0"
    }

    static func daysBetween(_ from: Date, _ to: Date) -> Int {
        let calendar: Calendar = .current
        let start: Date = calendar.startOfDay(for: from)
        let end: Date = calendar.startOfDay(for: to)
        return calendar.dateComponents([.day], from: start, to: end).day ?? 0
    }
}

/// Fila de chips con selección única por índice.
struct ProgressChipRow: View {
    let titles: [String]
    @Binding var selection: Int

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: OL.Space.s) {
                ForEach(0..<titles.count, id: \.self) { index in
                    Button {
                        Haptics.tap()
                        selection = index
                    } label: {
                        Chip(text: titles[index], isSelected: index == selection)
                    }
                    .buttonStyle(PressScaleStyle())
                }
            }
        }
    }
}

/// Selector de rango de progreso.
struct ProgressRangePicker: View {
    @Binding var range: ProgressRange

    var body: some View {
        ProgressChipRow(titles: ProgressRange.titles, selection: indexBinding)
    }

    private var indexBinding: Binding<Int> {
        Binding<Int>(
            get: { ProgressRange.allCases.firstIndex(of: range) ?? 0 },
            set: { (index: Int) in
                let all: [ProgressRange] = ProgressRange.allCases
                if index >= 0 && index < all.count { range = all[index] }
            }
        )
    }
}

/// Texto de nota al pie.
struct ProgressFootnote: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.olCaption)
            .foregroundStyle(OL.Palette.textSecondary)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Fila de navegación con icono, título y subtítulo.
struct ProgressLinkRow: View {
    let systemImage: String
    let title: String
    let subtitle: String

    @Environment(\.accent) private var accent

    var body: some View {
        HStack(spacing: OL.Space.m) {
            Image(systemName: systemImage)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(accent)
                .frame(width: 38, height: 38)
                .background(OL.Palette.surfaceRaised, in: RoundedRectangle(cornerRadius: OL.Radius.chip, style: .continuous))
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.olBodyStrong)
                    .foregroundStyle(OL.Palette.textPrimary)
                Text(subtitle)
                    .font(.olCaption)
                    .foregroundStyle(OL.Palette.textSecondary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
            }
            Spacer(minLength: OL.Space.s)
            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(OL.Palette.textTertiary)
        }
        .contentShape(Rectangle())
    }
}

/// Fila de una sesión del historial.
struct ProgressSessionRow: View {
    let name: String
    let date: Date
    let durationSeconds: Double
    let volumeText: String
    let isPartial: Bool

    var body: some View {
        HStack(spacing: OL.Space.m) {
            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .font(.olBodyStrong)
                    .foregroundStyle(OL.Palette.textPrimary)
                    .lineLimit(1)
                Text(subtitle)
                    .font(.olCaption)
                    .foregroundStyle(OL.Palette.textSecondary)
                    .lineLimit(1)
            }
            Spacer(minLength: OL.Space.s)
            Text(volumeText)
                .font(.olNumber(15, weight: .semibold))
                .foregroundStyle(OL.Palette.textPrimary)
            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(OL.Palette.textTertiary)
        }
        .contentShape(Rectangle())
    }

    private var subtitle: String {
        let base: String = "\(ProgressFormat.day(date)) · \(OverloadFormat.duration(durationSeconds))"
        if isPartial {
            return base + " · " + String(localized: "Parcial")
        }
        return base
    }
}

// MARK: - Gráficas

/// Punto (fecha, valor) para las gráficas de progreso.
struct ProgressValuePoint: Identifiable {
    let id: UUID = UUID()
    let date: Date
    let value: Double
}

/// Gráfica de línea con puntos.
struct ProgressLineChart: View {
    let points: [ProgressValuePoint]
    let tint: Color
    var height: CGFloat = 180

    var body: some View {
        Chart(points) { (point: ProgressValuePoint) in
            LineMark(
                x: .value("Fecha", point.date),
                y: .value("Valor", point.value)
            )
            .interpolationMethod(.monotone)
            .foregroundStyle(tint)
            PointMark(
                x: .value("Fecha", point.date),
                y: .value("Valor", point.value)
            )
            .symbolSize(28)
            .foregroundStyle(tint)
        }
        .chartYScale(domain: .automatic(includesZero: false))
        .chartXAxis {
            AxisMarks(values: .automatic(desiredCount: 4)) { _ in
                AxisValueLabel(format: .dateTime.day().month(.abbreviated))
            }
        }
        .chartYAxis {
            AxisMarks(position: .leading, values: .automatic(desiredCount: 4)) { _ in
                AxisGridLine().foregroundStyle(OL.Palette.stroke.opacity(0.5))
                AxisValueLabel()
            }
        }
        .frame(height: height)
    }
}

/// Barras por fecha (una barra por semana).
struct ProgressWeekBarChart: View {
    let points: [ProgressValuePoint]
    let tint: Color
    var height: CGFloat = 160

    var body: some View {
        Chart(points) { (point: ProgressValuePoint) in
            BarMark(
                x: .value("Semana", point.date, unit: .weekOfYear),
                y: .value("Valor", point.value)
            )
            .cornerRadius(3)
            .foregroundStyle(tint)
        }
        .chartXAxis {
            AxisMarks(values: .stride(by: .month)) { _ in
                AxisValueLabel(format: .dateTime.month(.abbreviated))
            }
        }
        .chartYAxis {
            AxisMarks(position: .leading, values: .automatic(desiredCount: 3)) { _ in
                AxisGridLine().foregroundStyle(OL.Palette.stroke.opacity(0.5))
                AxisValueLabel()
            }
        }
        .frame(height: height)
    }
}

/// Utilidades de semanas para las gráficas.
enum ProgressWeeks {
    /// Intervalos de las últimas `count` semanas, en orden cronológico (la última es la actual).
    static func intervals(count: Int, now: Date, calendar: Calendar) -> [DateInterval] {
        let current: DateInterval = PeriodStats.weekInterval(containing: now, calendar: calendar)
        var result: [DateInterval] = []
        var offset: Int = count - 1
        while offset >= 0 {
            let start: Date = calendar.date(byAdding: .day, value: -7 * offset, to: current.start)
                ?? current.start.addingTimeInterval(-7 * 86400 * Double(offset))
            let end: Date = calendar.date(byAdding: .day, value: 7, to: start) ?? start.addingTimeInterval(7 * 86400)
            result.append(DateInterval(start: start, end: end))
            offset -= 1
        }
        return result
    }
}

/// Llamadas a los servicios de plataforma desde las pantallas de progreso.
/// Se ejecutan en el actor principal para no depender del aislamiento del llamador.
enum ProgressPlatform {
    static func refreshWidgets(context: ModelContext) {
        Task { @MainActor in
            await ServiceHub.shared.refreshWidgets(context: context)
        }
    }

    static func saveBodyMass(kg: Double, date: Date) {
        Task { @MainActor in
            let health = await ServiceHub.shared.health
            guard await health.isAvailable else { return }
            await health.saveBodyMass(kg: kg, date: date)
        }
    }
}
