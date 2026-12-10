import SwiftUI
import OverloadKit

/// Trazado SwiftUI de una forma del mapa muscular, escalado al rectángulo disponible.
struct MuscleShapePath: Shape {
    let points: [MuscleMapPoint]
    let mirrored: Bool

    func path(in rect: CGRect) -> Path {
        let scale = min(rect.width / CGFloat(MuscleMapGeometry.canvasWidth),
                        rect.height / CGFloat(MuscleMapGeometry.canvasHeight))
        let offsetX = rect.minX + (rect.width - CGFloat(MuscleMapGeometry.canvasWidth) * scale) / 2
        let offsetY = rect.minY + (rect.height - CGFloat(MuscleMapGeometry.canvasHeight) * scale) / 2

        func convert(_ point: MuscleMapPoint) -> CGPoint {
            CGPoint(x: offsetX + CGFloat(point.x) * scale, y: offsetY + CGFloat(point.y) * scale)
        }

        var path = Path()
        let segments = MuscleMapGeometry.bezierSegments(for: points, mirrored: mirrored)
        guard let first = segments.first else { return path }
        path.move(to: convert(first.start))
        for segment in segments {
            path.addCurve(to: convert(segment.end), control1: convert(segment.c1), control2: convert(segment.c2))
        }
        path.closeSubpath()
        return path
    }
}

/// Mapa muscular interactivo (vista frontal o posterior).
/// `intensity` va de 0 a 1 por músculo; los músculos sin valor se dibujan en neutro.
struct MuscleMapView: View {
    let side: BodySide
    let intensity: [MuscleGroup: Double]
    var selected: MuscleGroup?
    /// Color opcional para la escala (por defecto, el acento).
    var tint: Color?
    var onSelect: ((MuscleGroup) -> Void)?

    @Environment(\.accent) private var accent

    var body: some View {
        let shapes = MuscleMapGeometry.shapes(for: side)
        ZStack {
            ForEach(shapes.filter { $0.muscle == nil }) { shape in
                shapeView(shape, fill: OL.Palette.surfaceRaised)
            }
            ForEach(shapes.filter { $0.muscle != nil }) { shape in
                muscleView(shape)
            }
        }
        .aspectRatio(CGFloat(MuscleMapGeometry.canvasWidth / MuscleMapGeometry.canvasHeight), contentMode: .fit)
    }

    @ViewBuilder
    private func shapeView(_ shape: MuscleMapShape, fill: Color) -> some View {
        MuscleShapePath(points: shape.points, mirrored: false).fill(fill)
        if shape.mirrored {
            MuscleShapePath(points: shape.points, mirrored: true).fill(fill)
        }
    }

    @ViewBuilder
    private func muscleView(_ shape: MuscleMapShape) -> some View {
        if let muscle = shape.muscle {
            let fill = color(for: muscle)
            let isSelected = selected == muscle
            Group {
                MuscleShapePath(points: shape.points, mirrored: false)
                    .fill(fill)
                    .overlay(
                        MuscleShapePath(points: shape.points, mirrored: false)
                            .stroke(OL.Palette.textPrimary, lineWidth: isSelected ? 1.5 : 0)
                    )
                    .contentShape(MuscleShapePath(points: shape.points, mirrored: false))
                    .onTapGesture { select(muscle) }
                if shape.mirrored {
                    MuscleShapePath(points: shape.points, mirrored: true)
                        .fill(fill)
                        .overlay(
                            MuscleShapePath(points: shape.points, mirrored: true)
                                .stroke(OL.Palette.textPrimary, lineWidth: isSelected ? 1.5 : 0)
                        )
                        .contentShape(MuscleShapePath(points: shape.points, mirrored: true))
                        .onTapGesture { select(muscle) }
                }
            }
            .animation(.easeInOut(duration: 0.25), value: fill)
        }
    }

    private func select(_ muscle: MuscleGroup) {
        guard let onSelect else { return }
        Haptics.tap()
        onSelect(muscle)
    }

    private func color(for muscle: MuscleGroup) -> Color {
        let base = tint ?? accent
        guard let value = intensity[muscle], value > 0 else {
            return OL.Palette.stroke
        }
        return base.opacity(0.18 + 0.82 * min(1, max(0, value)))
    }
}

/// Vista frontal y posterior, una junto a la otra.
struct MuscleMapPair: View {
    let intensity: [MuscleGroup: Double]
    var selected: MuscleGroup?
    var tint: Color?
    var onSelect: ((MuscleGroup) -> Void)?

    var body: some View {
        HStack(spacing: OL.Space.l) {
            MuscleMapView(side: .front, intensity: intensity, selected: selected, tint: tint, onSelect: onSelect)
            MuscleMapView(side: .back, intensity: intensity, selected: selected, tint: tint, onSelect: onSelect)
        }
    }
}
