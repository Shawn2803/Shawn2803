import SwiftUI
import UIKit
import OverloadKit

/// Tarjeta para compartir. Vista pura con tamaño de diseño fijo (360 × 640 o 360 × 360) que se renderiza a escala 3.
/// No depende de objetos de entorno: `ImageRenderer` no los hereda.
struct ShareCardView: View {
    let content: ShareCardContent
    let style: ShareCardStyle
    let format: ShareCardFormat

    init(content: ShareCardContent, style: ShareCardStyle, format: ShareCardFormat) {
        self.content = content
        self.style = style
        self.format = format
    }

    var body: some View {
        let size: CGSize = format.designSize
        let data: ShareCardData = ShareCardData.make(content: content, style: style, unit: AppSettings.shared.unit)
        ZStack {
            ShareCardBackdrop(background: style.background, size: size)
            layout(data)
                .shadow(color: ShareCardPalette.ink.opacity(style.background.isSolid ? 0 : 0.45), radius: 8, x: 0, y: 2)
        }
        .frame(width: size.width, height: size.height)
        .clipped()
        .environment(\.accent, style.accent)
        .environment(\.colorScheme, .dark)
    }

    @ViewBuilder
    private func layout(_ data: ShareCardData) -> some View {
        switch style.template {
        case .bold:
            ShareCardBoldLayout(data: data, style: style, format: format)
        case .minimal:
            ShareCardMinimalLayout(data: data, style: style, format: format)
        case .grid:
            ShareCardGridLayout(data: data, style: style, format: format)
        }
    }
}

// MARK: - Fondo

struct ShareCardBackdrop: View {
    let background: ShareCardBackground
    let size: CGSize

    var body: some View {
        switch background {
        case .solidDark:
            solid
        case .transparent:
            Color.clear
        case .photo(let image):
            photo(image)
        }
    }

    private var solid: some View {
        ZStack {
            ShareCardPalette.ink
            LinearGradient(
                colors: [ShareCardPalette.surface, ShareCardPalette.ink],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
        }
    }

    private func photo(_ image: UIImage) -> some View {
        ZStack {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: size.width, height: size.height)
                .clipped()
            LinearGradient(
                colors: [
                    ShareCardPalette.ink.opacity(0.45),
                    ShareCardPalette.ink.opacity(0.10),
                    ShareCardPalette.ink.opacity(0.82)
                ],
                startPoint: .top, endPoint: .bottom
            )
        }
    }
}

// MARK: - Piezas comunes

struct ShareCardTopBar: View {
    let dateText: String?
    let style: ShareCardStyle

    var body: some View {
        HStack(alignment: .center) {
            if style.showLogo {
                OverloadWordmark(size: 11, color: ShareCardPalette.text, markColor: style.accent)
            }
            Spacer(minLength: 8)
            if let dateText {
                Text(verbatim: dateText)
                    .font(.system(size: 9, weight: .semibold).width(.expanded))
                    .tracking(1.2)
                    .foregroundStyle(ShareCardPalette.textDim)
            }
        }
        .frame(height: 16)
    }
}

struct ShareCardEyebrow: View {
    let text: String?
    let accent: Color
    var size: CGFloat = 10

    var body: some View {
        if let text {
            Text(verbatim: text)
                .font(.system(size: size, weight: .bold).width(.expanded))
                .tracking(size * 0.18)
                .foregroundStyle(accent)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
    }
}

/// Valor grande + etiqueta en acento: "8.450 KG LIFTED".
struct ShareCardLineView: View {
    let line: ShareCardLine
    let valueSize: CGFloat
    let accent: Color

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: valueSize * 0.24) {
            if line.labelFirst { labelText }
            Text(verbatim: line.value)
                .font(.olDisplay(valueSize))
                .foregroundStyle(ShareCardPalette.text)
            if !line.labelFirst { labelText }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.45)
    }

    @ViewBuilder
    private var labelText: some View {
        if !line.label.isEmpty {
            Text(verbatim: line.label)
                .font(.olDisplay(valueSize * 0.42))
                .tracking(valueSize * 0.03)
                .foregroundStyle(accent)
        }
    }
}

/// Mapa muscular (entrenamientos) o cuadrícula de días (constancia).
struct ShareCardExtras: View {
    let data: ShareCardData
    let accent: Color

    var body: some View {
        if let muscles = data.muscles {
            MuscleMapPair(intensity: muscles, tint: accent)
        } else if let days = data.days {
            ShareCardDayGrid(days: days)
        }
    }
}

/// Cuadrícula de días. Periodos cortos: por filas (día 1 arriba a la izquierda). Periodos largos: por semanas.
struct ShareCardDayGrid: View {
    let days: [CalendarDay]

    @Environment(\.accent) private var accent

    private let spacing: CGFloat = 4

    var body: some View {
        if days.count > 120 {
            ConsistencyGridView(days: days, rows: 7, spacing: 2)
        } else {
            GeometryReader { proxy in
                rowsView(side: cellSide(in: proxy.size))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
            }
        }
    }

    private var columnCount: Int {
        days.count <= 30 ? 6 : 10
    }

    private var rowCount: Int {
        max(1, Int(ceil(Double(days.count) / Double(columnCount))))
    }

    private func cellSide(in size: CGSize) -> CGFloat {
        let columns: CGFloat = CGFloat(columnCount)
        let rows: CGFloat = CGFloat(rowCount)
        let byWidth: CGFloat = (size.width - spacing * (columns - 1)) / columns
        let byHeight: CGFloat = (size.height - spacing * (rows - 1)) / rows
        return max(1, min(byWidth, byHeight))
    }

    private func rowsView(side: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: spacing) {
            ForEach(0..<rowCount, id: \.self) { row in
                HStack(spacing: spacing) {
                    ForEach(0..<columnCount, id: \.self) { column in
                        cell(index: row * columnCount + column, side: side)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func cell(index: Int, side: CGFloat) -> some View {
        if index < days.count {
            let status: DayStatus = days[index].status
            RoundedRectangle(cornerRadius: side * 0.26, style: .continuous)
                .fill(DayStatusStyle.fill(for: status, accent: accent))
                .overlay(
                    RoundedRectangle(cornerRadius: side * 0.26, style: .continuous)
                        .strokeBorder(DayStatusStyle.stroke(for: status), lineWidth: status == .missed ? 1 : 0)
                )
                .frame(width: side, height: side)
        } else {
            Color.clear.frame(width: side, height: side)
        }
    }
}

// MARK: - Plantilla BOLD

/// Números enormes apilados: "PUSH DAY / 01:24:35 / 8.450 KG LIFTED / 24 SETS / 3 PERSONAL RECORDS".
struct ShareCardBoldLayout: View {
    let data: ShareCardData
    let style: ShareCardStyle
    let format: ShareCardFormat

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ShareCardTopBar(dateText: data.dateText, style: style)
            Spacer(minLength: 10)
            extras
            textBlock
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }

    private var isStory: Bool { format == .story }

    private var hasExtras: Bool {
        data.muscles != nil || data.days != nil
    }

    private var extrasHeight: CGFloat {
        guard hasExtras else { return 0 }
        if isStory { return data.days != nil ? 250 : 210 }
        return data.lines.count <= 2 ? 120 : 0
    }

    @ViewBuilder
    private var extras: some View {
        if extrasHeight > 0 {
            ShareCardExtras(data: data, accent: style.accent)
                .frame(maxWidth: .infinity)
                .frame(height: extrasHeight)
            Spacer(minLength: 10)
        }
    }

    private var textBlock: some View {
        let titleSize: CGFloat = isStory ? 38 : 28
        let valueSize: CGFloat = isStory ? 34 : 26
        return VStack(alignment: .leading, spacing: isStory ? 6 : 3) {
            ShareCardEyebrow(text: data.eyebrow, accent: style.accent)
            Text(verbatim: data.title)
                .font(.olDisplay(titleSize))
                .foregroundStyle(ShareCardPalette.text)
                .lineLimit(2)
                .minimumScaleFactor(0.45)
                .padding(.bottom, isStory ? 8 : 4)
            ForEach(data.lines) { line in
                ShareCardLineView(line: line, valueSize: valueSize, accent: style.accent)
            }
        }
    }
}

// MARK: - Plantilla MINIMAL

/// Bloque pequeño en la esquina inferior, para dejar que la foto respire.
struct ShareCardMinimalLayout: View {
    let data: ShareCardData
    let style: ShareCardStyle
    let format: ShareCardFormat

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Spacer(minLength: 0)
            block
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
    }

    private var block: some View {
        VStack(alignment: .leading, spacing: 4) {
            ShareCardEyebrow(text: data.eyebrow, accent: style.accent, size: 8)
            Text(verbatim: data.title)
                .font(.olDisplay(18))
                .foregroundStyle(ShareCardPalette.text)
                .lineLimit(2)
                .minimumScaleFactor(0.6)
            ForEach(data.lines) { line in
                ShareCardLineView(line: line, valueSize: 15, accent: style.accent)
            }
            footer
        }
        .frame(maxWidth: 230, alignment: .leading)
    }

    private var footer: some View {
        HStack(spacing: 10) {
            if style.showLogo {
                OverloadWordmark(size: 8, color: ShareCardPalette.textDim, markColor: style.accent)
            }
            if let dateText = data.dateText {
                Text(verbatim: dateText)
                    .font(.system(size: 8, weight: .semibold).width(.expanded))
                    .tracking(1)
                    .foregroundStyle(ShareCardPalette.textFaint)
            }
        }
        .padding(.top, 6)
    }
}

// MARK: - Plantilla GRID

/// Título arriba, mapa o cuadrícula en el centro y estadísticas en mosaico.
struct ShareCardGridLayout: View {
    let data: ShareCardData
    let style: ShareCardStyle
    let format: ShareCardFormat

    var body: some View {
        VStack(alignment: .leading, spacing: isStory ? 16 : 10) {
            ShareCardTopBar(dateText: data.dateText, style: style)
            header
            centerpiece
            ShareCardMosaic(lines: data.lines, accent: style.accent, compact: !isStory)
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    private var isStory: Bool { format == .story }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            ShareCardEyebrow(text: data.eyebrow, accent: style.accent)
            Text(verbatim: data.title)
                .font(.olDisplay(isStory ? 30 : 22))
                .foregroundStyle(ShareCardPalette.text)
                .lineLimit(isStory ? 2 : 1)
                .minimumScaleFactor(0.45)
        }
    }

    @ViewBuilder
    private var centerpiece: some View {
        if data.muscles != nil || data.days != nil {
            ShareCardExtras(data: data, accent: style.accent)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            Spacer(minLength: 0)
        }
    }
}

/// Estadísticas en mosaico de dos columnas (sin contenedores perezosos: se renderiza fuera de pantalla).
struct ShareCardMosaic: View {
    let lines: [ShareCardLine]
    let accent: Color
    let compact: Bool

    var body: some View {
        VStack(spacing: 8) {
            ForEach(0..<rowCount, id: \.self) { row in
                HStack(spacing: 8) {
                    tile(at: row * 2)
                    tile(at: row * 2 + 1)
                }
            }
        }
    }

    private var rowCount: Int {
        (lines.count + 1) / 2
    }

    @ViewBuilder
    private func tile(at index: Int) -> some View {
        if index < lines.count {
            let line: ShareCardLine = lines[index]
            VStack(alignment: .leading, spacing: 2) {
                Text(verbatim: line.value)
                    .font(.olDisplay(compact ? 17 : 21))
                    .foregroundStyle(ShareCardPalette.text)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                Text(verbatim: line.label.isEmpty ? "TIME" : line.label)
                    .font(.system(size: 8, weight: .bold).width(.expanded))
                    .tracking(1)
                    .foregroundStyle(accent)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, compact ? 7 : 10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(ShareCardPalette.text.opacity(0.08), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        } else {
            Color.clear
                .frame(maxWidth: .infinity)
                .frame(height: 1)
        }
    }
}
