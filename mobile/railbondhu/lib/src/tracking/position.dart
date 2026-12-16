/* Pure geodesy and route-polyline helpers for the RailBondhu position &
 * ETA engine (§8). Side-effect free and fully testable.
 *
 * Coordinates are WGS84 (lat/lng) and every point is a [lat, lng] pair.
 */
import 'dart:math';

import 'package:railbondhu/src/tracking/validation.dart';

/// A WGS84 coordinate pair: `[lat, lng]` in degrees.
typedef LatLng = List<double>;

const double _earthRadiusM = 6_371_000;
const double _mPerDegLat = 111_320;

double _toRad(double d) => d * pi / 180;

/// Interpolate a point on a route polyline at fraction `frac` (0..1).
///
/// `frac <= 0` returns the first vertex; `frac >= 1` returns the last.
/// Fractions are measured by accumulated great-circle distance along the
/// polyline, so the returned point lies on the segment that contains the
/// requested distance.
LatLng pointAt(List<LatLng> route, double frac) {
  if (route.isEmpty) return [0.0, 0.0];
  if (route.length == 1) return List<double>.from(route.first);
  if (frac <= 0.0) return List<double>.from(route.first);
  if (frac >= 1.0) return List<double>.from(route.last);

  // Accumulated segment lengths (meters) and total length.
  final segLen = <double>[];
  var total = 0.0;
  for (var i = 0; i < route.length - 1; i++) {
    final d = haversineMeters(route[i], route[i + 1]);
    segLen.add(d);
    total += d;
  }
  if (total == 0.0) return List<double>.from(route.first);

  final target = frac * total;
  var acc = 0.0;
  for (var i = 0; i < route.length - 1; i++) {
    final seg = segLen[i];
    if (acc + seg >= target || i == route.length - 2) {
      final t = seg == 0.0 ? 0.0 : (target - acc) / seg;
      final a = route[i];
      final b = route[i + 1];
      return [a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t];
    }
    acc += seg;
  }
  return List<double>.from(route.last);
}

/// Initial (great-circle) bearing from `a` to `b`, normalized to 0..359
/// degrees clockwise from north.
double bearing(LatLng a, LatLng b) {
  final lat1 = _toRad(a[0]);
  final lat2 = _toRad(b[0]);
  final dLon = _toRad(b[1] - a[1]);

  final y = sin(dLon) * cos(lat2);
  final x = cos(lat1) * sin(lat2) - sin(lat1) * cos(lat2) * cos(dLon);

  var brng = atan2(y, x) * 180 / pi;
  brng = (brng % 360 + 360) % 360;
  return brng;
}

/// Great-circle distance between two WGS84 points, in meters.
double haversineMeters(LatLng a, LatLng b) {
  final dLat = _toRad(b[0] - a[0]);
  final dLng = _toRad(b[1] - a[1]);
  final lat1 = _toRad(a[0]);
  final lat2 = _toRad(b[0]);

  final h =
      pow(sin(dLat / 2), 2).toDouble() +
      cos(lat1) * cos(lat2) * pow(sin(dLng / 2), 2).toDouble();
  return 2 * _earthRadiusM * asin(sqrt(h));
}

/// Distance (m) from point `p` to segment `a`–`b`, plus the nearest-point
/// fraction `t` (0..1) along the segment.
///
/// Local metric projection: `X = lng * mPerDegLng`, `Y = lat * mPerDegLat`
/// around the segment's mean latitude, which is accurate over the short
/// segment lengths used for route matching.
PointToSegmentResult pointToSegmentMeters(LatLng p, LatLng a, LatLng b) {
  final [plat, plng] = p;
  final [alat, alng] = a;
  final [blat, blng] = b;

  final latRad = ((alat + blat) / 2) * pi / 180;
  final mPerDegLng = _mPerDegLat * cos(latRad);

  final axM = alng * mPerDegLng;
  final ayM = alat * _mPerDegLat;
  final bxM = blng * mPerDegLng;
  final byM = blat * _mPerDegLat;
  final pxM = plng * mPerDegLng;
  final pyM = plat * _mPerDegLat;

  final abx = bxM - axM;
  final aby = byM - ayM;
  final apx = pxM - axM;
  final apy = pyM - ayM;
  final abLen2 = abx * abx + aby * aby;

  if (abLen2 == 0) {
    return PointToSegmentResult(distM: sqrt(apx * apx + apy * apy), frac: 0);
  }

  var t = (apx * abx + apy * aby) / abLen2;
  t = t.clamp(0.0, 1.0);
  final closestX = axM + t * abx;
  final closestY = ayM + t * aby;
  final distM = sqrt(
    (pxM - closestX) * (pxM - closestX) + (pyM - closestY) * (pyM - closestY),
  );
  return PointToSegmentResult(distM: distM, frac: t);
}

/// Result of [pointToSegmentMeters].
final class PointToSegmentResult {
  const PointToSegmentResult({required this.distM, required this.frac});

  /// Distance from the point to the segment, in meters.
  final double distM;

  /// Fraction (0..1) of the nearest point along the segment.
  final double frac;
}

/// Project a GPS point onto the route polyline. Returns progress (0..1),
/// distance off route (m), and nearest segment fraction.
///
/// The nearest point across all segments wins; progress is measured along the
/// polyline by accumulated distance. Returns `onRoute: true` when within
/// [routeMatchMeters] (imported from `validation.dart`).
Projection projectToRoute(double lat, double lng, List<LatLng> route) {
  if (route.length < 2) {
    return Projection(progress: 0, routeMetersOff: 0, onRoute: true);
  }

  var bestDist = double.infinity;
  var bestProgress = 0.0;

  for (var i = 0; i < route.length - 1; i++) {
    final seg = pointToSegmentMeters([lat, lng], route[i], route[i + 1]);
    final segProgress = (i + seg.frac) / (route.length - 1);
    if (seg.distM < bestDist) {
      bestDist = seg.distM;
      bestProgress = segProgress;
    }
  }

  return Projection(
    progress: bestProgress,
    routeMetersOff: bestDist,
    onRoute: bestDist <= routeMatchMeters,
  );
}

/// Result of [projectToRoute].
final class Projection {
  const Projection({
    required this.progress,
    required this.routeMetersOff,
    required this.onRoute,
  });

  /// Progress along the route, 0..1.
  final double progress;

  /// Distance off the route, in meters.
  final double routeMetersOff;

  /// Whether the point is considered on the route.
  final bool onRoute;
}

/// Resample a polyline with a Centripetal Catmull-Rom spline.
///
/// Returns a smoothed polyline passing through (or near) each input point.
/// With fewer than 4 control points it returns the input unchanged — this is
/// the "fallback" behaviour: missing geometry degrades gracefully rather than
/// inventing a shape.
List<LatLng> smoothRoute(List<LatLng> pts) {
  if (pts.length < 4) return List<LatLng>.from(pts);

  final result = <LatLng>[];
  result.add(List<double>.from(pts.first));

  const samples = 8; // interpolated points per segment
  for (var i = 0; i < pts.length - 3; i++) {
    final p0 = pts[i];
    final p1 = pts[i + 1];
    final p2 = pts[i + 2];
    final p3 = pts[i + 3];

    // Centripetal parameterization: alpha = 0.5.
    final double t0 = 0.0;
    final double d1 = sqrt(pow(p1[0] - p0[0], 2) + pow(p1[1] - p0[1], 2));
    final double d2 = sqrt(pow(p2[0] - p1[0], 2) + pow(p2[1] - p1[1], 2));
    final double d3 = sqrt(pow(p3[0] - p2[0], 2) + pow(p3[1] - p2[1], 2));
    final double t1 = t0 + d1;
    final double t2 = t1 + d2;
    final double t3 = t2 + d3;

    for (var s = 1; s <= samples; s++) {
      final t = t1 + (t2 - t1) * s / samples;
      result.add([
        _catmullRom(t, t0, t1, t2, t3, p0[0], p1[0], p2[0], p3[0]),
        _catmullRom(t, t0, t1, t2, t3, p0[1], p1[1], p2[1], p3[1]),
      ]);
    }
  }

  result.add(List<double>.from(pts.last));
  return result;
}

/// One Catmull-Rom coordinate at parameter `t`.
double _catmullRom(
  double t,
  double t0,
  double t1,
  double t2,
  double t3,
  double p0,
  double p1,
  double p2,
  double p3,
) {
  final l1 = (t - t0) / (t1 - t0) * p0 + (t1 - t) / (t1 - t0) * p1;
  final l2 = (t - t1) / (t2 - t1) * p1 + (t2 - t) / (t2 - t1) * p2;
  final l3 = (t - t2) / (t3 - t2) * p2 + (t3 - t) / (t3 - t2) * p3;
  final ll1 = (t - t0) / (t2 - t0) * l1 + (t2 - t) / (t2 - t0) * l2;
  final ll2 = (t - t1) / (t3 - t1) * l2 + (t3 - t) / (t3 - t1) * l3;
  return (t - t1) / (t2 - t1) * ll1 + (t2 - t) / (t2 - t1) * ll2;
}
