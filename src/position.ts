/* ---------- Pure position/ETA math (RailBondhu §8 engine) ----------
 *
 * These functions are side-effect free and fully testable. They are used by
 * the live-tracking layer to interpolate a train marker along its route and
 * to estimate progress/heading. Nothing here invents a position: callers
 * must supply two known fixes (or route + progress) and treat any value
 * derived from stale data as non-live per §4 safeguards.
 */

export type LatLng = [number, number];

/** Linear interpolation between two route points by fraction f (0..1). */
export function pointAt(route: LatLng[], frac: number): LatLng {
  if (!route.length) return [23.73518, 90.42605]; // Dhaka fallback
  const f = Math.max(0, Math.min(1, frac)) * (route.length - 1);
  const i = Math.floor(f);
  const j = Math.min(route.length - 1, i + 1);
  const t = f - i;
  return [
    route[i][0] + (route[j][0] - route[i][0]) * t,
    route[i][1] + (route[j][1] - route[i][1]) * t,
  ];
}

/** Initial bearing (degrees 0..359) from point a to point b. */
export function bearing(a: LatLng, b: LatLng): number {
  const dLng = ((b[1] - a[1]) * Math.PI) / 180;
  const la1 = (a[0] * Math.PI) / 180;
  const la2 = (b[0] * Math.PI) / 180;
  const y = Math.sin(dLng) * Math.cos(la2);
  const x =
    Math.cos(la1) * Math.sin(la2) -
    Math.sin(la1) * Math.cos(la2) * Math.cos(dLng);
  return ((Math.atan2(y, x) * 180) / Math.PI + 360) % 360;
}

/** Catmull-Rom spline through station coords -> smooth route polyline (fallback). */
export function smoothRoute(pts: LatLng[]): LatLng[] {
  if (pts.length < 3) return pts;
  const out: LatLng[] = [];
  const ext = [pts[0], ...pts, pts[pts.length - 1]];
  for (let i = 1; i < ext.length - 2; i++) {
    const p0 = ext[i - 1];
    const p1 = ext[i];
    const p2 = ext[i + 1];
    const p3 = ext[i + 2];
    for (let j = 0; j < 14; j++) {
      const t = j / 14;
      const t2 = t * t;
      const t3 = t2 * t;
      out.push([
        0.5 *
          (2 * p1[0] +
            (-p0[0] + p2[0]) * t +
            (2 * p0[0] - 5 * p1[0] + 4 * p2[0] - p3[0]) * t2 +
            (-p0[0] + 3 * p1[0] - 3 * p2[0] + p3[0]) * t3),
        0.5 *
          (2 * p1[1] +
            (-p0[1] + p2[1]) * t +
            (2 * p0[1] - 5 * p1[1] + 4 * p2[1] - p3[1]) * t2 +
            (-p0[1] + 3 * p1[1] - 3 * p2[1] + p3[1]) * t3),
      ]);
    }
  }
  out.push(pts[pts.length - 1]);
  return out;
}
