import 'package:flutter_test/flutter_test.dart';
import 'package:railbondhu/src/tracking/engine.dart';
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
  group('buildTrainState', () {
    final route = [
      [23.8103, 90.4125],
      [23.8203, 90.4225],
      [23.8303, 90.4325],
    ];
    final stops = [
      TrainStop(stationId: 'dhaka', lat: 23.8103, lng: 90.4125),
      TrainStop(stationId: 'ctg', lat: 23.8303, lng: 90.4325),
    ];

    test('live state from a fresh fix', () {
      final nowSec = 1_000_000;
      final (state, prov) = buildTrainState(
        trainId: 'T1',
        fixes: [fix(progress: 0.4, speedKmh: 60, receivedTs: nowSec)],
        route: route,
        routeKm: 100,
        stops: stops,
        timetableETAmin: 600,
        status: TrainStatus.ontime,
        delayMinutes: 0,
        nowSec: nowSec,
      );

      expect(state.unavailable, isFalse);
      expect(state.stale, isFalse);
      expect(state.progress, closeTo(0.4, 0.001));
      expect(state.speedKmh, 60);
      expect(state.confidence, SourceType.operator);
      expect(state.eta, isNotNull);
      expect(prov.basis, 'live-report');
    });

    test('unavailable when no recent fix', () {
      final nowSec = 1_000_000;
      // fix is 35 min old (> 1800 unavailable)
      final (state, prov) = buildTrainState(
        trainId: 'T1',
        fixes: [fix(progress: 0.4, receivedTs: nowSec - 2100)],
        route: route,
        routeKm: 100,
        stops: stops,
        timetableETAmin: 600,
        status: TrainStatus.ontime,
        delayMinutes: 0,
        nowSec: nowSec,
      );

      expect(state.unavailable, isTrue);
      expect(state.stale, isTrue);
      expect(state.progress, isNull);
      expect(state.speedKmh, isNull);
      expect(state.confidence, SourceType.estimated);
      expect(prov.basis, 'unavailable');
      expect(prov.note, contains('unavailable'));
    });

    test('stale (not unavailable) lowers confidence to estimated', () {
      final nowSec = 1_000_000;
      // 11 min old (> 600 stale, < 1800 unavailable)
      final (state, prov) = buildTrainState(
        trainId: 'T1',
        fixes: [fix(progress: 0.4, receivedTs: nowSec - 660)],
        route: route,
        routeKm: 100,
        stops: stops,
        timetableETAmin: 600,
        status: TrainStatus.delayed,
        delayMinutes: 10,
        nowSec: nowSec,
      );

      expect(state.stale, isTrue);
      expect(state.unavailable, isFalse);
      expect(state.confidence, SourceType.estimated);
      expect(state.status, TrainStatus.delayed);
      expect(state.delayMinutes, 10);
    });

    test('eta timetable basis when no speed', () {
      final nowSec = 1_000_000;
      final (state, prov) = buildTrainState(
        trainId: 'T1',
        fixes: [fix(progress: 0.4, receivedTs: nowSec)],
        route: route,
        routeKm: null,
        stops: stops,
        timetableETAmin: 600,
        status: TrainStatus.ontime,
        delayMinutes: 0,
        nowSec: nowSec,
      );

      expect(state.etaBasis, 'timetable');
      expect(state.eta, '10:00');
    });

    test('empty fixes gives interpolated/timetable-only with no fix', () {
      final nowSec = 1_000_000;
      final (state, prov) = buildTrainState(
        trainId: 'T1',
        fixes: const [],
        route: route,
        routeKm: 100,
        stops: stops,
        timetableETAmin: 600,
        status: TrainStatus.unknown,
        delayMinutes: null,
        nowSec: nowSec,
      );

      expect(state.unavailable, isTrue);
      expect(prov.basis, 'unavailable');
    });

    test('eta live basis with speed and progress', () {
      final nowSec = 1_000_000;
      final (state, prov) = buildTrainState(
        trainId: 'T1',
        fixes: [fix(progress: 0.5, speedKmh: 50, receivedTs: nowSec)],
        route: route,
        routeKm: 100,
        stops: stops,
        timetableETAmin: 600,
        status: TrainStatus.ontime,
        delayMinutes: 0,
        nowSec: nowSec,
      );

      expect(state.etaBasis, 'live');
      // remaining = 50 km at 50 km/h = 60 min; BD now for nowSec
      expect(state.eta, isNotNull);
    });
  });

  group('TrainState', () {
    test('copyWith derives a new state', () {
      final orig = TrainState(
        trainId: 'T1',
        progress: 0.3,
        status: TrainStatus.ontime,
        delayMinutes: 0,
        speedKmh: 50,
        headingDeg: 10,
        nextStationId: 'dhaka',
        eta: '10:00',
        etaBasis: 'live',
        confidence: SourceType.operator,
        updatedMinAgo: 2,
        stale: false,
        unavailable: false,
        source: SourceType.operator,
        lastUpdate: 100,
      );
      final copy = orig.copyWith(progress: 0.5);
      expect(copy.progress, 0.5);
      expect(copy.trainId, 'T1');
      expect(copy != orig, isTrue);
    });

    test('value equality over all fields', () {
      final a = TrainState(
        trainId: 'T1',
        progress: 0.3,
        status: TrainStatus.ontime,
        delayMinutes: 0,
        speedKmh: 50,
        headingDeg: 10,
        nextStationId: 'dhaka',
        eta: '10:00',
        etaBasis: 'live',
        confidence: SourceType.operator,
        updatedMinAgo: 2,
        stale: false,
        unavailable: false,
        source: SourceType.operator,
        lastUpdate: 100,
      );
      final b = TrainState(
        trainId: 'T1',
        progress: 0.3,
        status: TrainStatus.ontime,
        delayMinutes: 0,
        speedKmh: 50,
        headingDeg: 10,
        nextStationId: 'dhaka',
        eta: '10:00',
        etaBasis: 'live',
        confidence: SourceType.operator,
        updatedMinAgo: 2,
        stale: false,
        unavailable: false,
        source: SourceType.operator,
        lastUpdate: 100,
      );
      expect(a, b);
    });
  });

  group('EstimateProvenance', () {
    test('holds basis, fix count, age, source, note', () {
      final p = EstimateProvenance(
        basis: 'live-report',
        fixCount: 2,
        newestFixAgeSec: 30,
        source: SourceType.passenger,
        note: 'ETA from live position',
      );
      expect(p.fixCount, 2);
      expect(p.newestFixAgeSec, 30);
      expect(p.source, SourceType.passenger);
    });
  });
}
