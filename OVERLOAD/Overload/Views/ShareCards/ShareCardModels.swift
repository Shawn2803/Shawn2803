import SwiftUI
import UIKit
import OverloadKit

/// Qué se comparte en la tarjeta.
enum ShareCardContent {
    case workout(WorkoutSummary)
    case record(PersonalRecord, exerciseName: String)
    case consistency(days: [CalendarDay], current: Int, target: Int, title: String)
}

extension ShareCardContent: Identifiable {
    var id: String {
        switch self {
        case .workout(let summary):
            return "workout-\(summary.id.uuidString)"
        case .record(let record, _):
            return "record-\(record.id.uuidString)"
        case .consistency(_, let current, let target, let title):
            return "consistency-\(title)-\(current)-\(target)"
        }
    }
}

/// Formato de exportación. El diseño se compone a 360 pt de ancho y se renderiza a escala 3 (1080 px).
enum ShareCardFormat: String, CaseIterable, Identifiable {
    /// 1080 × 1920
    case story
    /// 1080 × 1080
    case square

    var id: String { rawValue }

    /// Escala de renderizado: 360 pt × 3 = 1080 px.
    static let renderScale: CGFloat = 3

    /// Tamaño de diseño en puntos.
    var designSize: CGSize {
        switch self {
        case .story: return CGSize(width: 360, height: 640)
        case .square: return CGSize(width: 360, height: 360)
        }
    }

    var pixelSize: CGSize {
        CGSize(width: designSize.width * ShareCardFormat.renderScale, height: designSize.height * ShareCardFormat.renderScale)
    }

    var name: String {
        switch self {
        case .story: return String(localized: "Historia 9:16")
        case .square: return String(localized: "Cuadrado 1:1")
        }
    }
}

enum ShareCardBackground {
    case solidDark
    /// Sin fondo: para superponer la tarjeta sobre una historia o una foto propia.
    case transparent
    case photo(UIImage)

    var isTransparent: Bool {
        if case .transparent = self { return true }
        return false
    }

    var isPhoto: Bool {
        if case .photo = self { return true }
        return false
    }

    var isSolid: Bool {
        if case .solidDark = self { return true }
        return false
    }
}

enum ShareCardTemplate: String, CaseIterable, Identifiable {
    /// Números enormes apilados.
    case bold
    /// Bloque pequeño en una esquina, pensado para fotos.
    case minimal
    /// Cuadrícula: estadísticas en mosaico o "DAY 24/60" con la cuadrícula de constancia.
    case grid

    var id: String { rawValue }

    var name: String {
        switch self {
        case .bold: return "Bold"
        case .minimal: return "Minimal"
        case .grid: return "Grid"
        }
    }
}

struct ShareCardStyle {
    var accent: Color = AccentTheme.volt.color
    var background: ShareCardBackground = .solidDark
    var showLogo: Bool = true
    var showDuration: Bool = true
    var showVolume: Bool = true
    var showSets: Bool = true
    var showRecords: Bool = true
    var showMuscleMap: Bool = true
    var showDate: Bool = true
    var template: ShareCardTemplate = .bold
}

/// Colores fijos de la tarjeta (tema oscuro de OVERLOAD), independientes del modo claro u oscuro del sistema:
/// una imagen exportada debe verse igual en cualquier dispositivo.
enum ShareCardPalette {
    static let ink = Color(hex: 0x0A0A0B)
    static let surface = Color(hex: 0x151517)
    static let text = Color(hex: 0xF5F5F3)
    static let textDim = Color(hex: 0xF5F5F3, opacity: 0.62)
    static let textFaint = Color(hex: 0xF5F5F3, opacity: 0.38)
}

/// Una línea de la tarjeta: valor grande + etiqueta ("24" + "SETS").
struct ShareCardLine: Identifiable {
    let id: String
    let value: String
    let label: String
    /// La etiqueta va delante del valor ("DAY 24/60").
    var labelFirst: Bool = false
}

/// Contenido ya resuelto en textos fijos de marca (en mayúsculas, estilo inglés).
struct ShareCardData {
    var eyebrow: String?
    var title: String
    var lines: [ShareCardLine]
    var dateText: String?
    var muscles: [MuscleGroup: Double]?
    var days: [CalendarDay]?

    static func make(content: ShareCardContent, style: ShareCardStyle, unit: WeightUnit) -> ShareCardData {
        switch content {
        case .workout(let summary):
            return workout(summary, style: style, unit: unit)
        case .record(let record, let exerciseName):
            return recordData(record, exerciseName: exerciseName, style: style, unit: unit)
        case .consistency(let days, let current, let target, let title):
            return consistency(days: days, current: current, target: target, title: title, style: style)
        }
    }

    // MARK: Formato

    static func dateText(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "dd MMM yyyy"
        return formatter.string(from: date).uppercased()
    }

    static func unitLabel(_ unit: WeightUnit) -> String {
        unit.symbol.uppercased()
    }

    static func wholeNumber(_ kilograms: Double, unit: WeightUnit) -> String {
        OverloadFormat.number(unit.fromKilograms(kilograms).rounded(), maxDecimals: 0)
    }

    static func weightNumber(_ kilograms: Double, unit: WeightUnit) -> String {
        OverloadFormat.number(unit.fromKilograms(kilograms), maxDecimals: 1)
    }

    // MARK: Entrenamiento

    private static func workout(_ summary: WorkoutSummary, style: ShareCardStyle, unit: WeightUnit) -> ShareCardData {
        var lines: [ShareCardLine] = []
        if style.showDuration {
            lines.append(ShareCardLine(id: "duration", value: OverloadFormat.clock(summary.durationSeconds), label: ""))
        }
        if style.showVolume {
            lines.append(ShareCardLine(id: "volume", value: wholeNumber(summary.volumeKg, unit: unit),
                                       label: "\(unitLabel(unit)) LIFTED"))
        }
        if style.showSets {
            lines.append(ShareCardLine(id: "sets", value: "\(summary.effectiveSets)",
                                       label: summary.effectiveSets == 1 ? "SET" : "SETS"))
        }
        if style.showRecords && !summary.records.isEmpty {
            let count: Int = summary.records.count
            lines.append(ShareCardLine(id: "records", value: "\(count)",
                                       label: count == 1 ? "PERSONAL RECORD" : "PERSONAL RECORDS"))
        }
        var muscles: [MuscleGroup: Double]?
        if style.showMuscleMap && !summary.muscles.isEmpty {
            var map: [MuscleGroup: Double] = [:]
            let total: Int = summary.muscles.count
            var index: Int = 0
            for muscle in summary.muscles {
                // Los músculos llegan ordenados por series directas: el primero es el más trabajado.
                let weight: Double = 1 - 0.6 * Double(index) / Double(max(1, total))
                map[muscle] = weight
                index += 1
            }
            muscles = map
        }
        return ShareCardData(
            eyebrow: summary.isPartial ? "PARTIAL WORKOUT" : "WORKOUT COMPLETE",
            title: summary.name.uppercased(),
            lines: lines,
            dateText: style.showDate ? dateText(summary.date) : nil,
            muscles: muscles,
            days: nil
        )
    }

    // MARK: Récord

    private static func recordData(_ record: PersonalRecord, exerciseName: String, style: ShareCardStyle,
                                   unit: WeightUnit) -> ShareCardData {
        let symbol: String = unitLabel(unit)
        var lines: [ShareCardLine] = []
        switch record.kind {
        case .maxWeight:
            lines.append(ShareCardLine(id: "main", value: weightNumber(record.value, unit: unit), label: symbol))
            if let reps = record.reps {
                lines.append(ShareCardLine(id: "reps", value: "× \(reps)", label: reps == 1 ? "REP" : "REPS"))
            }
        case .repsAtWeight:
            if let weight = record.weight {
                lines.append(ShareCardLine(id: "main", value: weightNumber(weight, unit: unit), label: symbol))
            }
            let reps: Int = Int(record.value)
            lines.append(ShareCardLine(id: "reps", value: "× \(reps)", label: reps == 1 ? "REP" : "REPS"))
        case .estimatedOneRepMax:
            lines.append(ShareCardLine(id: "main", value: weightNumber(record.value, unit: unit),
                                       label: "\(symbol) EST. 1RM"))
            if let weight = record.weight, let reps = record.reps {
                let detail: String = "\(weightNumber(weight, unit: unit)) \(symbol) × \(reps)"
                lines.append(ShareCardLine(id: "detail", value: detail, label: reps == 1 ? "REP" : "REPS"))
            }
        case .exerciseVolume:
            lines.append(ShareCardLine(id: "main", value: wholeNumber(record.value, unit: unit),
                                       label: "\(symbol) VOLUME"))
        case .sessionVolume:
            lines.append(ShareCardLine(id: "main", value: wholeNumber(record.value, unit: unit),
                                       label: "\(symbol) IN ONE SESSION"))
        case .weeklyFrequency:
            lines.append(ShareCardLine(id: "main", value: "\(Int(record.value))", label: "WORKOUTS IN A WEEK"))
        case .totalWorkouts:
            lines.append(ShareCardLine(id: "main", value: "\(Int(record.value))", label: "WORKOUTS LOGGED"))
        }
        if style.showRecords, let delta = deltaLine(record, unit: unit) {
            lines.append(delta)
        }
        let trimmedName: String = exerciseName.trimmingCharacters(in: .whitespacesAndNewlines)
        return ShareCardData(
            eyebrow: "NEW PERSONAL RECORD",
            title: trimmedName.isEmpty ? "OVERLOAD" : trimmedName.uppercased(),
            lines: lines,
            dateText: style.showDate ? dateText(record.date) : nil,
            muscles: nil,
            days: nil
        )
    }

    /// "+5 KG" / "+2 REPS" respecto al récord anterior.
    private static func deltaLine(_ record: PersonalRecord, unit: WeightUnit) -> ShareCardLine? {
        guard let improvement = record.improvement, improvement > 0 else { return nil }
        switch record.kind {
        case .maxWeight, .estimatedOneRepMax:
            return ShareCardLine(id: "delta", value: "+\(weightNumber(improvement, unit: unit))", label: unitLabel(unit))
        case .exerciseVolume, .sessionVolume:
            return ShareCardLine(id: "delta", value: "+\(wholeNumber(improvement, unit: unit))", label: unitLabel(unit))
        case .repsAtWeight:
            let reps: Int = Int(improvement)
            return ShareCardLine(id: "delta", value: "+\(reps)", label: reps == 1 ? "REP" : "REPS")
        case .weeklyFrequency, .totalWorkouts:
            return nil
        }
    }

    // MARK: Constancia

    private static func consistency(days: [CalendarDay], current: Int, target: Int, title: String,
                                    style: ShareCardStyle) -> ShareCardData {
        let done: Int = days.filter { $0.status == .completed || $0.status == .partial }.count
        var lines: [ShareCardLine] = []
        lines.append(ShareCardLine(id: "day", value: "\(current)/\(target)", label: "DAY", labelFirst: true))
        if style.showSets {
            lines.append(ShareCardLine(id: "workouts", value: "\(done)", label: done == 1 ? "WORKOUT" : "WORKOUTS"))
        }
        let trimmed: String = title.trimmingCharacters(in: .whitespacesAndNewlines)
        return ShareCardData(
            eyebrow: "CONSISTENCY",
            title: trimmed.isEmpty ? "CONSISTENCY" : trimmed.uppercased(),
            lines: lines,
            dateText: style.showDate ? dateText(Date()) : nil,
            muscles: nil,
            days: days
        )
    }
}

/// Renderiza la tarjeta a PNG (1080 px de ancho).
@MainActor
enum ShareCardRenderer {
    static func image(content: ShareCardContent, style: ShareCardStyle, format: ShareCardFormat) -> UIImage? {
        let view = ShareCardView(content: content, style: style, format: format)
        let renderer = ImageRenderer(content: view)
        renderer.scale = ShareCardFormat.renderScale
        renderer.isOpaque = false
        renderer.proposedSize = ProposedViewSize(format.designSize)
        return renderer.uiImage
    }

    static func png(content: ShareCardContent, style: ShareCardStyle, format: ShareCardFormat) -> Data? {
        image(content: content, style: style, format: format)?.pngData()
    }

    /// Escribe el PNG en la carpeta temporal y devuelve su URL (para la hoja de compartir del sistema).
    static func temporaryFile(content: ShareCardContent, style: ShareCardStyle, format: ShareCardFormat) -> URL? {
        guard let data = png(content: content, style: style, format: format) else { return nil }
        let stamp: Int = Int(Date().timeIntervalSince1970)
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("overload-\(format.rawValue)-\(stamp).png")
        do {
            try data.write(to: url, options: .atomic)
            return url
        } catch {
            return nil
        }
    }
}
