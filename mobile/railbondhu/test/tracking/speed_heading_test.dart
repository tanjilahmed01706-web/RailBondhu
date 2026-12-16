import 'package:flutter_test/flutter_test.dart';
import 'package:railbondhu/src/tracking/speed_heading.dart';

MatchedFix fix({
  double lat = 23.8103,
  double lng = 90.4125,
  double progress = 0.0,
  double? speedKmh,
  double? headingDeg,
  SourceType source = SourceType.operator,
  int deviceTs = 0,
  int receivedTs = 0,
  bool onRoute = true,
  double routeMetersOff = 0,
}) {
  return MatchedFix(
    lat: lat,
    lng: lng,
    progress: progress,
    speedKmh: speedKmh,
    headingDeg: headingDeg,
    source: source,
    deviceTs: deviceTs,
    receivedTs: receivedTs,
    onRoute: onRoute,
    routeMetersOff: routeMetersOff,
  );
}

void main() {
  group('estimateSpeedAndHeading', () {
    test('no previous fix returns nulls', () {
      final est = estimateSpeedAndHeading(null, fix(receivedTs: 100));
      expect(est['speedKmh'], isNull);
      expect(est['headingDeg'], isNull);
    });

    test('non-positive dt returns nulls', () {
      final prev = fix(receivedTs: 100);
      final curr = fix(receivedTs: 100);
      final est = estimateSpeedAndHeading(prev, curr);
      expect(est['speedKmh'], isNull);
    });

    test('computes speed and heading between two fixes', () {
      // ~111 km = 1 deg lat at fixed lng, over 1 hour -> 111 km/h
      final prev = fix(lat: 23.0, lng: 90.0, receivedTs: 0);
      final curr = fix(lat: 24.0, lng: 90.0, receivedTs: 3600);
      final est = estimateSpeedAndHeading(prev, curr);
      expect(est['speedKmh'], closeTo(111, 2));
      expect(est['headingDeg'], closeTo(0, 1));
    });

    test('implausible speed returns nulls', () {
      final prev = fix(lat: 23.0, lng: 90.0, receivedTs: 0);
      // jump 10 deg lat in 1 sec -> implausible
      final curr = fix(lat: 33.0, lng: 90.0, receivedTs: 1);
      final est = estimateSpeedAndHeading(prev, curr);
      expect(est['speedKmh'], isNull);
      expect(est['headingDeg'], isNull);
    });
  });

  group('MatchedFix', () {
    test('constructs with required fields', () {
      final f = fix();
      expect(f.lat, 23.8103);
      expect(f.progress, 0.0);
      expect(f.source, SourceType.operator);
    });
  });
}
