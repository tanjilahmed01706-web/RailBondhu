import 'package:flutter_test/flutter_test.dart';
import 'package:railbondhu/src/tracking/eta.dart';

void main() {
  group('estimateETA', () {
    test('live basis uses remaining distance and speed', () {
      final result = estimateETA(
        progress: 0.5,
        routeKm: 100,
        speedKmh: 50,
        timetableETAmin: null,
        nowMin: 500,
      );
      expect(result.basis, 'live');
      // remaining = 50 km at 50 km/h = 60 min; 500 + 60 = 560
      expect(result.etaMin, 560);
      expect(result.note, contains('50.0 km remaining'));
    });

    test('live basis clamps to end of day when nowMin given', () {
      final result = estimateETA(
        progress: 0.9,
        routeKm: 100,
        speedKmh: 10,
        timetableETAmin: null,
        nowMin: 23 * 60 + 50,
      );
      expect(result.basis, 'live');
      expect(result.etaMin, lessThanOrEqualTo(24 * 60));
    });

    test('live relative when nowMin null', () {
      final result = estimateETA(
        progress: 0.0,
        routeKm: 10,
        speedKmh: 60,
        timetableETAmin: null,
        nowMin: null,
      );
      expect(result.basis, 'live');
      expect(result.note, contains('min from now'));
    });

    test('timetable fallback when no live speed', () {
      final result = estimateETA(
        progress: null,
        routeKm: null,
        speedKmh: null,
        timetableETAmin: 450,
        nowMin: 400,
      );
      expect(result.basis, 'timetable');
      expect(result.etaMin, 450);
      expect(result.note, contains('timetable'));
    });

    test('returns null when no evidence', () {
      final result = estimateETA(
        progress: null,
        routeKm: null,
        speedKmh: null,
        timetableETAmin: null,
        nowMin: null,
      );
      expect(result.basis, isNull);
      expect(result.etaMin, isNull);
      expect(result.note, contains('unavailable'));
    });

    test('progress of 1.0 yields near-zero remaining', () {
      final result = estimateETA(
        progress: 1.0,
        routeKm: 100,
        speedKmh: 50,
        timetableETAmin: null,
        nowMin: null,
      );
      expect(result.basis, 'live');
      expect(result.etaMin, 0);
    });
  });

  group('hhmmToMinutes', () {
    test('parses HH:MM', () {
      expect(hhmmToMinutes('09:30'), 570);
      expect(hhmmToMinutes('23:59'), 23 * 60 + 59);
      expect(hhmmToMinutes('0:05'), 5);
    });

    test('returns null for malformed input', () {
      expect(hhmmToMinutes('9:3'), isNull);
      expect(hhmmToMinutes('25:00'), isNull);
      expect(hhmmToMinutes('10:60'), isNull);
      expect(hhmmToMinutes('not-a-time'), isNull);
    });
  });

  group('nowMinutesBD', () {
    test('applies UTC+6 offset', () {
      // UTC 18:00 -> BD 00:00 next day
      final now = DateTime.utc(2026, 12, 16, 18, 0);
      expect(nowMinutesBD(now: now), 0);
    });

    test('UTC 00:00 -> BD 06:00', () {
      final now = DateTime.utc(2026, 12, 16, 0, 0);
      expect(nowMinutesBD(now: now), 6 * 60);
    });
  });
}
