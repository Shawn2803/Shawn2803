// GENERATED FILE — do not edit by hand.
// Source: Tools/musclemap/geometry.json  ·  Generator: Tools/musclemap/gen-swift.js
// Ilustración original del mapa muscular de OVERLOAD (frente y espalda).

import Foundation

public enum BodySide: String, CaseIterable, Codable, Sendable { case front, back }

public struct MuscleMapPoint: Hashable, Sendable {
    public let x: Double
    public let y: Double
    public init(_ x: Double, _ y: Double) { self.x = x; self.y = y }
}

public struct MuscleMapShape: Identifiable, Sendable {
    public let id: String
    /// nil = silueta del cuerpo (no es un músculo seleccionable)
    public let muscle: MuscleGroup?
    public let side: BodySide
    /// true = el renderizador dibuja también el reflejo (x → canvasWidth − x)
    public let mirrored: Bool
    /// Puntos de control de una spline Catmull-Rom cerrada, en el lienzo 200 × 440.
    public let points: [MuscleMapPoint]

    public init(id: String, muscle: MuscleGroup?, side: BodySide, mirrored: Bool, points: [MuscleMapPoint]) {
        self.id = id
        self.muscle = muscle
        self.side = side
        self.mirrored = mirrored
        self.points = points
    }
}

public enum MuscleMapGeometry {
    public static let canvasWidth: Double = 200
    public static let canvasHeight: Double = 440

    /// Orden de dibujo: silueta primero, músculos encima.
    public static let shapes: [MuscleMapShape] = frontSilhouette + frontMuscles + backSilhouette + backMuscles

    public static func shapes(for side: BodySide) -> [MuscleMapShape] {
        switch side {
        case .front: return frontSilhouette + frontMuscles
        case .back: return backSilhouette + backMuscles
        }
    }

    /// Segmentos Bézier cúbicos de la spline Catmull-Rom cerrada: (inicio, control1, control2, fin).
    /// Para p0,p1,p2,p3 consecutivos: c1 = p1 + (p2 − p0)/6, c2 = p2 − (p3 − p1)/6.
    public static func bezierSegments(for points: [MuscleMapPoint], mirrored: Bool = false) -> [(start: MuscleMapPoint, c1: MuscleMapPoint, c2: MuscleMapPoint, end: MuscleMapPoint)] {
        let pts: [MuscleMapPoint] = mirrored ? points.map { MuscleMapPoint(canvasWidth - $0.x, $0.y) } : points
        let n = pts.count
        var segments: [(start: MuscleMapPoint, c1: MuscleMapPoint, c2: MuscleMapPoint, end: MuscleMapPoint)] = []
        guard n >= 3 else { return segments }
        segments.reserveCapacity(n)
        for i in 0..<n {
            let p0 = pts[(i + n - 1) % n]
            let p1 = pts[i]
            let p2 = pts[(i + 1) % n]
            let p3 = pts[(i + 2) % n]
            let c1 = MuscleMapPoint(p1.x + (p2.x - p0.x) / 6.0, p1.y + (p2.y - p0.y) / 6.0)
            let c2 = MuscleMapPoint(p2.x - (p3.x - p1.x) / 6.0, p2.y - (p3.y - p1.y) / 6.0)
            segments.append((start: p1, c1: c1, c2: c2, end: p2))
        }
        return segments
    }
}

// MARK: - Frente

extension MuscleMapGeometry {
    static let frontSilhouette: [MuscleMapShape] = [
        MuscleMapShape(id: "front_silhouette_head", muscle: nil, side: .front, mirrored: false, points: [
            MuscleMapPoint(100, 9), MuscleMapPoint(111, 12), MuscleMapPoint(118, 25), MuscleMapPoint(117, 40),
            MuscleMapPoint(110, 52), MuscleMapPoint(100, 57), MuscleMapPoint(90, 52), MuscleMapPoint(83, 40),
            MuscleMapPoint(82, 25), MuscleMapPoint(89, 12)
        ]),
        MuscleMapShape(id: "front_silhouette_neck", muscle: nil, side: .front, mirrored: false, points: [
            MuscleMapPoint(91, 46), MuscleMapPoint(109, 46), MuscleMapPoint(110.5, 60), MuscleMapPoint(117, 72),
            MuscleMapPoint(100, 80), MuscleMapPoint(83, 72), MuscleMapPoint(89.5, 60)
        ]),
        MuscleMapShape(id: "front_silhouette_torso", muscle: nil, side: .front, mirrored: true, points: [
            MuscleMapPoint(102, 68), MuscleMapPoint(90, 69), MuscleMapPoint(76, 73), MuscleMapPoint(62, 77),
            MuscleMapPoint(52, 84), MuscleMapPoint(53, 100), MuscleMapPoint(59, 112), MuscleMapPoint(62, 135),
            MuscleMapPoint(66, 158), MuscleMapPoint(69, 178), MuscleMapPoint(66, 196), MuscleMapPoint(61, 212),
            MuscleMapPoint(60, 228), MuscleMapPoint(102, 238)
        ]),
        MuscleMapShape(id: "front_silhouette_arm", muscle: nil, side: .front, mirrored: true, points: [
            MuscleMapPoint(60, 77), MuscleMapPoint(49, 84), MuscleMapPoint(43, 100), MuscleMapPoint(40, 125),
            MuscleMapPoint(36, 148), MuscleMapPoint(32, 166), MuscleMapPoint(28, 185), MuscleMapPoint(25, 206),
            MuscleMapPoint(24, 226), MuscleMapPoint(35, 228), MuscleMapPoint(39, 208), MuscleMapPoint(44, 188),
            MuscleMapPoint(49, 170), MuscleMapPoint(53, 150), MuscleMapPoint(57, 128), MuscleMapPoint(60, 108)
        ]),
        MuscleMapShape(id: "front_silhouette_hand", muscle: nil, side: .front, mirrored: true, points: [
            MuscleMapPoint(23, 222), MuscleMapPoint(36, 224), MuscleMapPoint(38, 238), MuscleMapPoint(35, 254),
            MuscleMapPoint(28, 260), MuscleMapPoint(21, 248), MuscleMapPoint(19, 234)
        ]),
        MuscleMapShape(id: "front_silhouette_leg", muscle: nil, side: .front, mirrored: true, points: [
            MuscleMapPoint(84, 206), MuscleMapPoint(66, 206), MuscleMapPoint(60, 218), MuscleMapPoint(57, 236),
            MuscleMapPoint(56, 262), MuscleMapPoint(60, 292), MuscleMapPoint(65, 318), MuscleMapPoint(64, 330),
            MuscleMapPoint(61, 350), MuscleMapPoint(63, 375), MuscleMapPoint(70, 400), MuscleMapPoint(73, 412),
            MuscleMapPoint(86, 412), MuscleMapPoint(87, 395), MuscleMapPoint(90, 372), MuscleMapPoint(91, 350),
            MuscleMapPoint(89, 330), MuscleMapPoint(90, 316), MuscleMapPoint(94, 285), MuscleMapPoint(98, 250),
            MuscleMapPoint(99, 228)
        ]),
        MuscleMapShape(id: "front_silhouette_foot", muscle: nil, side: .front, mirrored: true, points: [
            MuscleMapPoint(72, 408), MuscleMapPoint(87, 408), MuscleMapPoint(89, 418), MuscleMapPoint(88, 428),
            MuscleMapPoint(80, 433), MuscleMapPoint(68, 432), MuscleMapPoint(63, 427), MuscleMapPoint(66, 418)
        ])
    ]

    static let frontMuscles: [MuscleMapShape] = [
        MuscleMapShape(id: "front_traps", muscle: .traps, side: .front, mirrored: true, points: [
            MuscleMapPoint(89, 61), MuscleMapPoint(89, 70), MuscleMapPoint(80, 72.5), MuscleMapPoint(70, 74.5),
            MuscleMapPoint(79, 69), MuscleMapPoint(85, 64)
        ]),
        MuscleMapShape(id: "front_frontDelts", muscle: .frontDelts, side: .front, mirrored: true, points: [
            MuscleMapPoint(69, 77.5), MuscleMapPoint(74, 83), MuscleMapPoint(72, 94), MuscleMapPoint(65, 103),
            MuscleMapPoint(57, 108), MuscleMapPoint(55, 98), MuscleMapPoint(58, 87), MuscleMapPoint(63, 80)
        ]),
        MuscleMapShape(id: "front_sideDelts", muscle: .sideDelts, side: .front, mirrored: true, points: [
            MuscleMapPoint(59, 78), MuscleMapPoint(55, 86), MuscleMapPoint(52, 96), MuscleMapPoint(51, 106),
            MuscleMapPoint(46, 105), MuscleMapPoint(44, 96), MuscleMapPoint(47, 86), MuscleMapPoint(53, 80)
        ]),
        MuscleMapShape(id: "front_chest", muscle: .chest, side: .front, mirrored: true, points: [
            MuscleMapPoint(97, 85), MuscleMapPoint(97.5, 100), MuscleMapPoint(97, 113), MuscleMapPoint(90, 119.5),
            MuscleMapPoint(78, 119), MuscleMapPoint(68, 112), MuscleMapPoint(70, 102), MuscleMapPoint(76, 93),
            MuscleMapPoint(78, 85), MuscleMapPoint(88, 82)
        ]),
        MuscleMapShape(id: "front_biceps", muscle: .biceps, side: .front, mirrored: true, points: [
            MuscleMapPoint(52, 110), MuscleMapPoint(56, 116), MuscleMapPoint(55.5, 130), MuscleMapPoint(53, 146),
            MuscleMapPoint(49, 158), MuscleMapPoint(44, 159), MuscleMapPoint(42, 148), MuscleMapPoint(42.5, 130),
            MuscleMapPoint(46, 116)
        ]),
        MuscleMapShape(id: "front_forearms", muscle: .forearms, side: .front, mirrored: true, points: [
            MuscleMapPoint(38, 166), MuscleMapPoint(45, 163), MuscleMapPoint(48.5, 171), MuscleMapPoint(45, 188),
            MuscleMapPoint(40, 207), MuscleMapPoint(35, 223), MuscleMapPoint(27, 222), MuscleMapPoint(27, 205),
            MuscleMapPoint(30, 186), MuscleMapPoint(33, 172)
        ]),
        MuscleMapShape(id: "front_abs_1", muscle: .abs, side: .front, mirrored: true, points: [
            MuscleMapPoint(88, 123), MuscleMapPoint(93, 122), MuscleMapPoint(97, 123), MuscleMapPoint(98, 130),
            MuscleMapPoint(97, 137), MuscleMapPoint(92, 138), MuscleMapPoint(88, 137), MuscleMapPoint(86, 130)
        ]),
        MuscleMapShape(id: "front_abs_2", muscle: .abs, side: .front, mirrored: true, points: [
            MuscleMapPoint(87, 141), MuscleMapPoint(92, 140), MuscleMapPoint(97, 141), MuscleMapPoint(98, 148),
            MuscleMapPoint(97, 155), MuscleMapPoint(92, 156), MuscleMapPoint(87, 155), MuscleMapPoint(85, 148)
        ]),
        MuscleMapShape(id: "front_abs_3", muscle: .abs, side: .front, mirrored: true, points: [
            MuscleMapPoint(87, 159), MuscleMapPoint(92, 158), MuscleMapPoint(97, 159), MuscleMapPoint(98, 166),
            MuscleMapPoint(97, 173), MuscleMapPoint(92, 174), MuscleMapPoint(87, 173), MuscleMapPoint(85, 166)
        ]),
        MuscleMapShape(id: "front_abs_4", muscle: .abs, side: .front, mirrored: true, points: [
            MuscleMapPoint(86, 178), MuscleMapPoint(92, 177), MuscleMapPoint(97, 178), MuscleMapPoint(98, 192),
            MuscleMapPoint(97.5, 206), MuscleMapPoint(94, 212), MuscleMapPoint(90, 202), MuscleMapPoint(87, 190)
        ]),
        MuscleMapShape(id: "front_obliques", muscle: .abs, side: .front, mirrored: true, points: [
            MuscleMapPoint(72, 122), MuscleMapPoint(80, 124), MuscleMapPoint(83, 140), MuscleMapPoint(83, 160),
            MuscleMapPoint(83, 180), MuscleMapPoint(86, 198), MuscleMapPoint(84, 206), MuscleMapPoint(76, 204),
            MuscleMapPoint(70, 196), MuscleMapPoint(72, 180), MuscleMapPoint(70, 160), MuscleMapPoint(67, 140)
        ]),
        MuscleMapShape(id: "front_quads_outer", muscle: .quads, side: .front, mirrored: true, points: [
            MuscleMapPoint(63, 224), MuscleMapPoint(70, 230), MuscleMapPoint(73, 255), MuscleMapPoint(73, 280),
            MuscleMapPoint(71, 302), MuscleMapPoint(67, 313), MuscleMapPoint(63.5, 298), MuscleMapPoint(60, 275),
            MuscleMapPoint(58.5, 250), MuscleMapPoint(59.5, 234)
        ]),
        MuscleMapShape(id: "front_quads_mid", muscle: .quads, side: .front, mirrored: true, points: [
            MuscleMapPoint(77, 228), MuscleMapPoint(84, 233), MuscleMapPoint(87, 254), MuscleMapPoint(85.5, 278),
            MuscleMapPoint(82, 299), MuscleMapPoint(78.5, 309), MuscleMapPoint(75.5, 299), MuscleMapPoint(75, 278),
            MuscleMapPoint(75, 254), MuscleMapPoint(75, 236)
        ]),
        MuscleMapShape(id: "front_quads_inner", muscle: .quads, side: .front, mirrored: true, points: [
            MuscleMapPoint(87, 282), MuscleMapPoint(90.5, 291), MuscleMapPoint(90.5, 303), MuscleMapPoint(87.5, 314),
            MuscleMapPoint(83, 316), MuscleMapPoint(82.5, 306), MuscleMapPoint(84, 295), MuscleMapPoint(85.5, 287)
        ]),
        MuscleMapShape(id: "front_adductors", muscle: .adductors, side: .front, mirrored: true, points: [
            MuscleMapPoint(89, 234), MuscleMapPoint(95.5, 231), MuscleMapPoint(96.5, 247), MuscleMapPoint(95, 264),
            MuscleMapPoint(91.5, 277), MuscleMapPoint(89.5, 264), MuscleMapPoint(89.5, 249)
        ]),
        MuscleMapShape(id: "front_calves_outer", muscle: .calves, side: .front, mirrored: true, points: [
            MuscleMapPoint(66, 334), MuscleMapPoint(72, 336), MuscleMapPoint(75.5, 352), MuscleMapPoint(75.5, 374),
            MuscleMapPoint(75, 394), MuscleMapPoint(72, 399), MuscleMapPoint(68, 386), MuscleMapPoint(64.5, 366),
            MuscleMapPoint(63.5, 348)
        ]),
        MuscleMapShape(id: "front_calves_inner", muscle: .calves, side: .front, mirrored: true, points: [
            MuscleMapPoint(81, 335), MuscleMapPoint(87, 337), MuscleMapPoint(89.5, 350), MuscleMapPoint(88.5, 366),
            MuscleMapPoint(85, 380), MuscleMapPoint(81, 384), MuscleMapPoint(79, 370), MuscleMapPoint(78.5, 352)
        ])
    ]
}

// MARK: - Espalda

extension MuscleMapGeometry {
    static let backSilhouette: [MuscleMapShape] = [
        MuscleMapShape(id: "back_silhouette_head", muscle: nil, side: .back, mirrored: false, points: [
            MuscleMapPoint(100, 9), MuscleMapPoint(111, 12), MuscleMapPoint(118, 25), MuscleMapPoint(117, 40),
            MuscleMapPoint(110, 52), MuscleMapPoint(100, 57), MuscleMapPoint(90, 52), MuscleMapPoint(83, 40),
            MuscleMapPoint(82, 25), MuscleMapPoint(89, 12)
        ]),
        MuscleMapShape(id: "back_silhouette_neck", muscle: nil, side: .back, mirrored: false, points: [
            MuscleMapPoint(91, 46), MuscleMapPoint(109, 46), MuscleMapPoint(110.5, 60), MuscleMapPoint(117, 72),
            MuscleMapPoint(100, 80), MuscleMapPoint(83, 72), MuscleMapPoint(89.5, 60)
        ]),
        MuscleMapShape(id: "back_silhouette_torso", muscle: nil, side: .back, mirrored: true, points: [
            MuscleMapPoint(102, 68), MuscleMapPoint(90, 69), MuscleMapPoint(76, 73), MuscleMapPoint(62, 77),
            MuscleMapPoint(52, 84), MuscleMapPoint(53, 100), MuscleMapPoint(59, 112), MuscleMapPoint(62, 135),
            MuscleMapPoint(66, 158), MuscleMapPoint(69, 178), MuscleMapPoint(66, 196), MuscleMapPoint(61, 212),
            MuscleMapPoint(60, 228), MuscleMapPoint(102, 238)
        ]),
        MuscleMapShape(id: "back_silhouette_arm", muscle: nil, side: .back, mirrored: true, points: [
            MuscleMapPoint(60, 77), MuscleMapPoint(49, 84), MuscleMapPoint(43, 100), MuscleMapPoint(40, 125),
            MuscleMapPoint(36, 148), MuscleMapPoint(32, 166), MuscleMapPoint(28, 185), MuscleMapPoint(25, 206),
            MuscleMapPoint(24, 226), MuscleMapPoint(35, 228), MuscleMapPoint(39, 208), MuscleMapPoint(44, 188),
            MuscleMapPoint(49, 170), MuscleMapPoint(53, 150), MuscleMapPoint(57, 128), MuscleMapPoint(60, 108)
        ]),
        MuscleMapShape(id: "back_silhouette_hand", muscle: nil, side: .back, mirrored: true, points: [
            MuscleMapPoint(23, 222), MuscleMapPoint(36, 224), MuscleMapPoint(38, 238), MuscleMapPoint(35, 254),
            MuscleMapPoint(28, 260), MuscleMapPoint(21, 248), MuscleMapPoint(19, 234)
        ]),
        MuscleMapShape(id: "back_silhouette_leg", muscle: nil, side: .back, mirrored: true, points: [
            MuscleMapPoint(84, 206), MuscleMapPoint(66, 206), MuscleMapPoint(60, 218), MuscleMapPoint(57, 236),
            MuscleMapPoint(56, 262), MuscleMapPoint(60, 292), MuscleMapPoint(65, 318), MuscleMapPoint(64, 330),
            MuscleMapPoint(61, 350), MuscleMapPoint(63, 375), MuscleMapPoint(70, 400), MuscleMapPoint(73, 412),
            MuscleMapPoint(86, 412), MuscleMapPoint(87, 395), MuscleMapPoint(90, 372), MuscleMapPoint(91, 350),
            MuscleMapPoint(89, 330), MuscleMapPoint(90, 316), MuscleMapPoint(94, 285), MuscleMapPoint(98, 250),
            MuscleMapPoint(99, 228)
        ]),
        MuscleMapShape(id: "back_silhouette_foot", muscle: nil, side: .back, mirrored: true, points: [
            MuscleMapPoint(72, 408), MuscleMapPoint(87, 408), MuscleMapPoint(89, 418), MuscleMapPoint(88, 428),
            MuscleMapPoint(80, 433), MuscleMapPoint(68, 432), MuscleMapPoint(63, 427), MuscleMapPoint(66, 418)
        ])
    ]

    static let backMuscles: [MuscleMapShape] = [
        MuscleMapShape(id: "back_traps", muscle: .traps, side: .back, mirrored: false, points: [
            MuscleMapPoint(100, 59), MuscleMapPoint(108, 65), MuscleMapPoint(118, 71), MuscleMapPoint(134, 76),
            MuscleMapPoint(123, 87), MuscleMapPoint(112, 103), MuscleMapPoint(105, 127), MuscleMapPoint(100, 150),
            MuscleMapPoint(95, 127), MuscleMapPoint(88, 103), MuscleMapPoint(77, 87), MuscleMapPoint(66, 76),
            MuscleMapPoint(82, 71), MuscleMapPoint(92, 65)
        ]),
        MuscleMapShape(id: "back_rearDelts", muscle: .rearDelts, side: .back, mirrored: true, points: [
            MuscleMapPoint(62, 80), MuscleMapPoint(69, 84), MuscleMapPoint(72, 92), MuscleMapPoint(68, 101),
            MuscleMapPoint(58, 108), MuscleMapPoint(55, 99), MuscleMapPoint(57, 88)
        ]),
        MuscleMapShape(id: "back_sideDelts", muscle: .sideDelts, side: .back, mirrored: true, points: [
            MuscleMapPoint(59, 78), MuscleMapPoint(55, 86), MuscleMapPoint(52, 96), MuscleMapPoint(51, 106),
            MuscleMapPoint(46, 105), MuscleMapPoint(44, 96), MuscleMapPoint(47, 86), MuscleMapPoint(53, 80)
        ]),
        MuscleMapShape(id: "back_lats", muscle: .lats, side: .back, mirrored: true, points: [
            MuscleMapPoint(75, 98), MuscleMapPoint(84, 105), MuscleMapPoint(90, 123), MuscleMapPoint(95.5, 145),
            MuscleMapPoint(94, 157), MuscleMapPoint(86, 170), MuscleMapPoint(77, 179), MuscleMapPoint(72, 172),
            MuscleMapPoint(69, 152), MuscleMapPoint(65.5, 132), MuscleMapPoint(63, 116), MuscleMapPoint(69, 106)
        ]),
        MuscleMapShape(id: "back_lowerBack", muscle: .lowerBack, side: .back, mirrored: true, points: [
            MuscleMapPoint(97.5, 166), MuscleMapPoint(98.5, 184), MuscleMapPoint(98.5, 204), MuscleMapPoint(94, 208.5),
            MuscleMapPoint(87, 206), MuscleMapPoint(83, 197), MuscleMapPoint(85, 185), MuscleMapPoint(90, 174)
        ]),
        MuscleMapShape(id: "back_triceps", muscle: .triceps, side: .back, mirrored: true, points: [
            MuscleMapPoint(52, 109), MuscleMapPoint(56.5, 116), MuscleMapPoint(56, 132), MuscleMapPoint(53, 148),
            MuscleMapPoint(49, 160), MuscleMapPoint(44, 160), MuscleMapPoint(41, 148), MuscleMapPoint(42, 130),
            MuscleMapPoint(45, 116)
        ]),
        MuscleMapShape(id: "back_forearms", muscle: .forearms, side: .back, mirrored: true, points: [
            MuscleMapPoint(38, 166), MuscleMapPoint(45, 163), MuscleMapPoint(48.5, 171), MuscleMapPoint(45, 188),
            MuscleMapPoint(40, 207), MuscleMapPoint(35, 223), MuscleMapPoint(27, 222), MuscleMapPoint(27, 205),
            MuscleMapPoint(30, 186), MuscleMapPoint(33, 172)
        ]),
        MuscleMapShape(id: "back_glutes", muscle: .glutes, side: .back, mirrored: true, points: [
            MuscleMapPoint(97, 214), MuscleMapPoint(98, 230), MuscleMapPoint(96, 243), MuscleMapPoint(87, 250),
            MuscleMapPoint(74, 248), MuscleMapPoint(65, 240), MuscleMapPoint(62, 226), MuscleMapPoint(66, 214),
            MuscleMapPoint(76, 209), MuscleMapPoint(89, 209)
        ]),
        MuscleMapShape(id: "back_hamstrings_outer", muscle: .hamstrings, side: .back, mirrored: true, points: [
            MuscleMapPoint(63, 257), MuscleMapPoint(72, 256), MuscleMapPoint(77, 270), MuscleMapPoint(77.5, 292),
            MuscleMapPoint(75, 312), MuscleMapPoint(69, 317), MuscleMapPoint(64.5, 302), MuscleMapPoint(60.5, 280),
            MuscleMapPoint(60, 266)
        ]),
        MuscleMapShape(id: "back_hamstrings_inner", muscle: .hamstrings, side: .back, mirrored: true, points: [
            MuscleMapPoint(81, 259), MuscleMapPoint(88, 257), MuscleMapPoint(90.5, 270), MuscleMapPoint(90, 292),
            MuscleMapPoint(87, 312), MuscleMapPoint(82, 317), MuscleMapPoint(80, 302), MuscleMapPoint(80, 278)
        ]),
        MuscleMapShape(id: "back_adductors", muscle: .adductors, side: .back, mirrored: true, points: [
            MuscleMapPoint(93.5, 255), MuscleMapPoint(96.5, 253), MuscleMapPoint(96.5, 268), MuscleMapPoint(94.5, 283),
            MuscleMapPoint(92.5, 292), MuscleMapPoint(93, 272)
        ]),
        MuscleMapShape(id: "back_calves_outer", muscle: .calves, side: .back, mirrored: true, points: [
            MuscleMapPoint(65, 338), MuscleMapPoint(71, 332), MuscleMapPoint(76, 340), MuscleMapPoint(76.5, 358),
            MuscleMapPoint(74, 374), MuscleMapPoint(69, 381), MuscleMapPoint(65, 368), MuscleMapPoint(63.5, 352)
        ]),
        MuscleMapShape(id: "back_calves_inner", muscle: .calves, side: .back, mirrored: true, points: [
            MuscleMapPoint(79, 340), MuscleMapPoint(84, 332), MuscleMapPoint(89, 338), MuscleMapPoint(89.5, 354),
            MuscleMapPoint(88, 369), MuscleMapPoint(84, 381), MuscleMapPoint(80, 374), MuscleMapPoint(78.5, 357)
        ])
    ]
}
