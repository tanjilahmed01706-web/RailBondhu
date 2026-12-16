import 'package:flutter_test/flutter_test.dart';
import 'package:railbondhu/src/tracking/position.dart';

void main() {
  group('LatLng', () {
    test('is a list of two doubles', () {
      final p = [23.8103, 90.4125];
      expect(p.length, 2);
    });
  });

  group('haversineMeters', () {
    test('distance from a point to itself is zero', () {
      final p = [23.8103, 90.4125];
      expect(haversineMeters(p, p), closeTo(0, 1));
    });

    test('computes a known great-circle distance', () {
      // Dhaka to Chattogram approx ~219 km (great-circle)
      final dhaka = [23.8103, 90.4125];
      final ctg = [22.3355, 91.8322];
      final d = haversineMeters(dhaka, ctg);
      expect(d, closeTo(219_000, 3_000));
    });

    test('is symmetric', () {
      final a = [23.8103, 90.4125];
      final b = [22.3355, 91.8322];
      expect(haversineMeters(a, b), closeTo(haversineMeters(b, a), 1));
    });
  });

  group('bearing', () {
    test('north is 0 degrees', () {
      expect(bearing([0, 0], [1, 0]), closeTo(0, 0.1));
    });

    test('east is 90 degrees', () {
      expect(bearing([0, 0], [0, 1]), closeTo(90, 0.1));
    });

    test('is normalized to 0..359', () {
      final b = bearing([0, 0], [0, -1]);
      expect(b, greaterThanOrEqualTo(0));
      expect(b, lessThan(360));
    });
  });

  group('pointToSegmentMeters', () {
    test('point on segment returns zero distance', () {
      final res = pointToSegmentMeters([0, 0.5], [0, 0], [0, 1]);
      expect(res.distM, closeTo(0, 0.1));
      expect(res.frac, closeTo(0.5, 0.01));
    });

    test('point beyond segment clamps to nearest endpoint', () {
      final res = pointToSegmentMeters([0, 2], [0, 0], [0, 1]);
      expect(res.frac, closeTo(1, 0.01));
      expect(res.distM, greaterThan(0));
    });
  });

  group('pointAt', () {
    test('frac 0 returns first vertex', () {
      final route = [
        [0.0, 0.0],
        [0.0, 1.0],
      ];
      expect(pointAt(route, 0), [0.0, 0.0]);
    });

    test('frac 1 returns last vertex', () {
      final route = [
        [0.0, 0.0],
        [0.0, 1.0],
      ];
      expect(pointAt(route, 1), [0.0, 1.0]);
    });

    test('frac 0.5 returns midpoint', () {
      final route = [
        [0.0, 0.0],
        [0.0, 1.0],
      ];
      final mid = pointAt(route, 0.5);
      expect(mid[0], closeTo(0.0, 0.01));
      expect(mid[1], closeTo(0.5, 0.01));
    });
  });

  group('projectToRoute', () {
    test('point on route returns progress and onRoute true', () {
      final route = [
        [0.0, 0.0],
        [0.0, 10.0],
      ];
      final proj = projectToRoute(0.0, 5.0, route);
      expect(proj.progress, closeTo(0.5, 0.01));
      expect(proj.onRoute, isTrue);
      expect(proj.routeMetersOff, closeTo(0, 1));
    });

    test('far point returns onRoute false', () {
      final route = [
        [0.0, 0.0],
        [0.0, 10.0],
      ];
      final proj = projectToRoute(1.0, 5.0, route);
      expect(proj.onRoute, isFalse);
      expect(proj.routeMetersOff, greaterThan(100_000));
    });

    test('short route returns onRoute true', () {
      final route = [
        [0.0, 0.0],
        [0.0, 0.001],
      ];
      final proj = projectToRoute(0.0, 0.0005, route);
      expect(proj.onRoute, isTrue);
    });
  });

  group('smoothRoute', () {
    test('returns input unchanged for fewer than 4 points', () {
      final pts = [
        [0.0, 0.0],
        [0.0, 1.0],
        [0.0, 2.0],
      ];
      expect(smoothRoute(pts), pts);
    });

    test('produces more points for 4+ inputs', () {
      final pts = [
        [0.0, 0.0],
        [0.0, 1.0],
        [0.0, 2.0],
        [0.0, 3.0],
      ];
      final out = smoothRoute(pts);
      expect(out.length, greaterThan(pts.length));
      expect(out.first, [0.0, 0.0]);
      expect(out.last, [0.0, 3.0]);
    });
  });
}
