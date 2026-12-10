import SwiftUI
import OverloadKit

/// Cuadrícula de constancia: cada cuadro es un día. Se rellena por columnas (semanas) como un mapa de actividad,
/// o por filas cuando `columns` está fijado (estilo "DAY 24/60").
struct ConsistencyGridView: View {
    let days: [CalendarDay]
    /// Número de filas cuando se dibuja por semanas (7 = una columna por semana).
    var rows: Int = 7
    var spacing: CGFloat = 3
    var cornerRatio: CGFloat = 0.28
    var onSelect: ((CalendarDay) -> Void)?

    @Environment(\.accent) private var accent

    var body: some View {
        GeometryReader { proxy in
            let columnCount = max(1, Int(ceil(Double(days.count) / Double(rows))))
            let side = cellSide(width: proxy.size.width, height: proxy.size.height, columns: columnCount)
            HStack(alignment: .top, spacing: spacing) {
                ForEach(0..<columnCount, id: \.self) { column in
                    VStack(spacing: spacing) {
                        ForEach(0..<rows, id: \.self) { row in
                            cell(at: column * rows + row, side: side)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .trailing)
        }
        .aspectRatio(aspect, contentMode: .fit)
    }

    private var aspect: CGFloat {
        let columnCount = max(1, Int(ceil(Double(days.count) / Double(rows))))
        return CGFloat(columnCount) / CGFloat(rows)
    }

    private func cellSide(width: CGFloat, height: CGFloat, columns: Int) -> CGFloat {
        let byWidth = (width - spacing * CGFloat(columns - 1)) / CGFloat(columns)
        let byHeight = (height - spacing * CGFloat(rows - 1)) / CGFloat(rows)
        return max(1, min(byWidth, byHeight))
    }

    @ViewBuilder
    private func cell(at index: Int, side: CGFloat) -> some View {
        if index < days.count {
            let day = days[index]
            RoundedRectangle(cornerRadius: side * cornerRatio, style: .continuous)
                .fill(DayStatusStyle.fill(for: day.status, accent: accent))
                .overlay(
                    RoundedRectangle(cornerRadius: side * cornerRatio, style: .continuous)
                        .strokeBorder(DayStatusStyle.stroke(for: day.status), lineWidth: day.status == .missed ? 1 : 0)
                )
                .frame(width: side, height: side)
                .contentShape(Rectangle())
                .onTapGesture {
                    guard let onSelect else { return }
                    Haptics.tap()
                    onSelect(day)
                }
        } else {
            Color.clear.frame(width: side, height: side)
        }
    }
}

enum DayStatusStyle {
    static func fill(for status: DayStatus, accent: Color) -> Color {
        switch status {
        case .completed: return accent
        case .partial: return accent.opacity(0.45)
        case .rest: return OL.Palette.surfaceRaised
        case .missed: return OL.Palette.negative.opacity(0.14)
        case .future, .untracked: return OL.Palette.surfaceRaised.opacity(0.45)
        }
    }

    static func stroke(for status: DayStatus) -> Color {
        status == .missed ? OL.Palette.negative.opacity(0.55) : .clear
    }

    static func name(for status: DayStatus) -> String {
        switch status {
        case .completed: return String(localized: "Completado")
        case .partial: return String(localized: "Parcial")
        case .rest: return String(localized: "Descanso")
        case .missed: return String(localized: "Omitido")
        case .future: return String(localized: "Pendiente")
        case .untracked: return String(localized: "Sin seguimiento")
        }
    }
}

/// Leyenda de la cuadrícula.
struct ConsistencyLegend: View {
    @Environment(\.accent) private var accent

    var body: some View {
        HStack(spacing: OL.Space.m) {
            item(.completed)
            item(.partial)
            item(.rest)
            item(.missed)
        }
    }

    private func item(_ status: DayStatus) -> some View {
        HStack(spacing: 5) {
            RoundedRectangle(cornerRadius: 3, style: .continuous)
                .fill(DayStatusStyle.fill(for: status, accent: accent))
                .overlay(
                    RoundedRectangle(cornerRadius: 3, style: .continuous)
                        .strokeBorder(DayStatusStyle.stroke(for: status), lineWidth: 1)
                )
                .frame(width: 10, height: 10)
            Text(DayStatusStyle.name(for: status))
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(OL.Palette.textSecondary)
        }
    }
}
