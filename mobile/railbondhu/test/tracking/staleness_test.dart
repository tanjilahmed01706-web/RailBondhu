import 'package:flutter_test/flutter_test.dart';
import 'package:railbondhu/src/tracking/staleness.dart';

void main() {
  group('stalenessStatus', () {
    test('null lastUpdate returns stale + unavailable', () {
      final s = stalenessStatus(lastUpdate: null, nowSec: 1000);
      expect(s.updatedMinAgo, isNull);
      expect(s.stale, isTrue);
      expect(s.unavailable, isTrue);
    });

    test('recent update is fresh', () {
      final s = stalenessStatus(lastUpdate: 999, nowSec: 1000);
      expect(s.updatedMinAgo, 0);
      expect(s.stale, isFalse);
      expect(s.unavailable, isFalse);
    });

    test('older than 10 min is stale but not unavailable', () {
      // 11 minutes = 660 sec > 600 stale, < 1800 unavailable
      final s = stalenessStatus(lastUpdate: 0, nowSec: 660);
      expect(s.updatedMinAgo, 11);
      expect(s.stale, isTrue);
      expect(s.unavailable, isFalse);
    });

    test('older than 30 min is unavailable', () {
      // 31 minutes = 1860 sec > 1800
      final s = stalenessStatus(lastUpdate: 0, nowSec: 1860);
      expect(s.updatedMinAgo, 31);
      expect(s.stale, isTrue);
      expect(s.unavailable, isTrue);
    });

    test('exactly at threshold is not stale (> not >=)', () {
      final s = stalenessStatus(lastUpdate: 0, nowSec: 600);
      expect(s.stale, isFalse);
      expect(s.unavailable, isFalse);
    });

    test('clamps negative age to 0 minutes ago', () {
      final s = stalenessStatus(lastUpdate: 2000, nowSec: 1000);
      expect(s.updatedMinAgo, 0);
    });
  });
}
