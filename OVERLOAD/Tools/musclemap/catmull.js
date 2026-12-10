// Closed uniform Catmull-Rom spline (tension 0.5) -> cubic Béziers.
// Segment p1→p2 with neighbours p0,p3:  c1 = p1 + (p2 − p0)/6,  c2 = p2 − (p3 − p1)/6.
// Identical maths to MuscleMapGeometry.bezierSegments(for:mirrored:) in Swift.
(function (root) {
  function bezierSegments(points, mirrored, canvasWidth) {
    const pts = mirrored ? points.map(([x, y]) => [canvasWidth - x, y]) : points;
    const n = pts.length, out = [];
    if (n < 3) return out;
    for (let i = 0; i < n; i++) {
      const p0 = pts[(i + n - 1) % n], p1 = pts[i], p2 = pts[(i + 1) % n], p3 = pts[(i + 2) % n];
      out.push({
        start: p1,
        c1: [p1[0] + (p2[0] - p0[0]) / 6, p1[1] + (p2[1] - p0[1]) / 6],
        c2: [p2[0] - (p3[0] - p1[0]) / 6, p2[1] - (p3[1] - p1[1]) / 6],
        end: p2,
      });
    }
    return out;
  }
  function pathData(points, mirrored, canvasWidth) {
    const f = (v) => +v.toFixed(3);
    const segs = bezierSegments(points, mirrored, canvasWidth);
    if (!segs.length) return '';
    let d = `M${f(segs[0].start[0])} ${f(segs[0].start[1])}`;
    for (const s of segs) d += `C${f(s.c1[0])} ${f(s.c1[1])} ${f(s.c2[0])} ${f(s.c2[1])} ${f(s.end[0])} ${f(s.end[1])}`;
    return d + 'Z';
  }
  const api = { bezierSegments, pathData };
  if (typeof module !== 'undefined' && module.exports) module.exports = api;
  root.MuscleMap = api;
})(typeof window !== 'undefined' ? window : globalThis);
