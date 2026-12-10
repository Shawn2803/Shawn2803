#!/usr/bin/env node
// Emits MuscleMapGeometry.swift from geometry.json (single source of truth shared with preview.html).
// Usage: node gen-swift.js [out.swift]
const fs = require('fs'), path = require('path');
const MUSCLES = ['chest','lats','traps','frontDelts','sideDelts','rearDelts','biceps','triceps','forearms','abs','lowerBack','quads','hamstrings','glutes','adductors','calves'];
const out = process.argv[2] || path.resolve(__dirname, '../../Packages/OverloadKit/Sources/OverloadKit/Shared/MuscleMapGeometry.swift');
const geo = JSON.parse(fs.readFileSync(path.join(__dirname, 'geometry.json'), 'utf8'));

const num = (v) => { if (!Number.isFinite(v)) throw new Error('bad number ' + v); return String(+v.toFixed(3)); };
const seen = new Set();
function shape(side, s, muscle) {
  const id = `${side}_${muscle ? '' : 'silhouette_'}${s.id}`;
  if (!/^[A-Za-z0-9_]+$/.test(id) || seen.has(id)) throw new Error('bad/duplicate id ' + id);
  seen.add(id);
  if (muscle && !MUSCLES.includes(muscle)) throw new Error('unknown muscle ' + muscle);
  if (!Array.isArray(s.points) || s.points.length < 3) throw new Error('too few points in ' + id);
  const pts = s.points.map(([x, y]) => `MuscleMapPoint(${num(x)}, ${num(y)})`);
  const lines = [];
  for (let i = 0; i < pts.length; i += 4) lines.push('            ' + pts.slice(i, i + 4).join(', '));
  return `        MuscleMapShape(id: "${id}", muscle: ${muscle ? '.' + muscle : 'nil'}, side: .${side}, mirrored: ${s.mirrored ? 'true' : 'false'}, points: [\n${lines.join(',\n')}\n        ])`;
}
function array(name, side, list, isMuscle) {
  const body = list.map((s) => shape(side, s, isMuscle ? s.muscle : null)).join(',\n');
  return `    static let ${name}: [MuscleMapShape] = [\n${body}\n    ]`;
}

const swift = `// GENERATED FILE — do not edit by hand.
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
    /// Puntos de control de una spline Catmull-Rom cerrada, en el lienzo ${geo.canvas.width} × ${geo.canvas.height}.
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
    public static let canvasWidth: Double = ${num(geo.canvas.width)}
    public static let canvasHeight: Double = ${num(geo.canvas.height)}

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
${array('frontSilhouette', 'front', geo.silhouette, false)}

${array('frontMuscles', 'front', geo.front, true)}
}

// MARK: - Espalda

extension MuscleMapGeometry {
${array('backSilhouette', 'back', geo.silhouette, false)}

${array('backMuscles', 'back', geo.back, true)}
}
`;

// --- sanity checks ---------------------------------------------------------
const bal = (o, c) => (swift.split(o).length - 1) === (swift.split(c).length - 1);
if (!bal('(', ')') || !bal('[', ']') || !bal('{', '}')) throw new Error('unbalanced delimiters');
const cover = { front: ['chest','frontDelts','sideDelts','biceps','forearms','abs','quads','adductors','calves','traps'],
                back: ['traps','rearDelts','sideDelts','lats','lowerBack','triceps','forearms','glutes','hamstrings','calves'] };
for (const side of ['front', 'back']) for (const m of cover[side]) if (!geo[side].some((s) => s.muscle === m)) throw new Error(`${side} lacks ${m}`);
for (const m of MUSCLES) if (![...geo.front, ...geo.back].some((s) => s.muscle === m)) throw new Error('no shape for ' + m);
for (const side of ['front', 'back']) for (const s of [...geo.silhouette, ...geo[side]]) for (const [x, y] of s.points) {
  if (x < 0 || x > geo.canvas.width || y < 0 || y > geo.canvas.height) throw new Error('point off canvas in ' + s.id);
  if (s.mirrored && x > geo.canvas.width / 2 + 2.5) throw new Error('mirrored shape crosses midline: ' + s.id);
}
fs.mkdirSync(path.dirname(out), { recursive: true });
fs.writeFileSync(out, swift);
const count = (side) => geo[side].reduce((a, s) => (a[s.muscle] = (a[s.muscle] || 0) + 1, a), {});
console.log('wrote', out);
console.log('front', JSON.stringify(count('front')), 'silhouette', geo.silhouette.length);
console.log('back ', JSON.stringify(count('back')), 'silhouette', geo.silhouette.length);
