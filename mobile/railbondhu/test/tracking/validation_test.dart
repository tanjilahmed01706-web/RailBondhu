import 'package:flutter_test/flutter_test.dart';
import 'package:railbondhu/src/tracking/validation.dart';

void main() {
  group('validateReport', () {
    test('accepts a valid report', () {
      final result = validateReport(
        lat: 23.8103,
        lng: 90.4125,
        deviceTs: 100,
        receivedTs: 105,
      );
      expect(result.isOk, isTrue);
      final ok = result as Ok<ValidatedReport>;
      expect(ok.value.lat, 23.8103);
      expect(ok.value.lng, 90.4125);
    });

    test('rejects invalid coordinates', () {
      final result = validateReport(
        lat: 91,
        lng: 90.4125,
        deviceTs: 100,
        receivedTs: 105,
      );
      expect(result.isErr, isTrue);
      final err = result as Err<ValidatedReport>;
      expect(err.code, RejectionReason.invalidCoordinates);
    });

    test('rejects out-of-range longitude', () {
      final result = validateReport(
        lat: 23.8103,
        lng: 200,
        deviceTs: 100,
        receivedTs: 105,
      );
      expect(result.isErr, isTrue);
      final err = result as Err<ValidatedReport>;
      expect(err.code, RejectionReason.invalidCoordinates);
    });

    test('rejects NaN coordinates', () {
      final result = validateReport(
        lat: double.nan,
        lng: 90.4125,
        deviceTs: 100,
        receivedTs: 105,
      );
      expect(result.isErr, isTrue);
      final err = result as Err<ValidatedReport>;
      expect(err.code, RejectionReason.invalidCoordinates);
    });

    test('rejects out-of-order timestamps', () {
      final result = validateReport(
        lat: 23.8103,
        lng: 90.4125,
        deviceTs: 200,
        receivedTs: 100,
      );
      expect(result.isErr, isTrue);
      final err = result as Err<ValidatedReport>;
      expect(err.code, RejectionReason.outOfOrderTimestamps);
    });

    test('allows small device clock drift', () {
      final result = validateReport(
        lat: 23.8103,
        lng: 90.4125,
        deviceTs: 150,
        receivedTs: 100,
      );
      expect(result.isOk, isTrue);
    });

    test('rejects stale device timestamp (>24h)', () {
      final result = validateReport(
        lat: 23.8103,
        lng: 90.4125,
        deviceTs: 0,
        receivedTs: 24 * 3600 + 1,
      );
      expect(result.isErr, isTrue);
      final err = result as Err<ValidatedReport>;
      expect(err.code, RejectionReason.staleDeviceTimestamp);
    });

    test('rejects poor GPS accuracy', () {
      final result = validateReport(
        lat: 23.8103,
        lng: 90.4125,
        deviceTs: 100,
        receivedTs: 105,
        accuracyMeters: 1000,
      );
      expect(result.isErr, isTrue);
      final err = result as Err<ValidatedReport>;
      expect(err.code, RejectionReason.poorGpsAccuracy);
    });

    test('accepts accuracy at boundary', () {
      final result = validateReport(
        lat: 23.8103,
        lng: 90.4125,
        deviceTs: 100,
        receivedTs: 105,
        accuracyMeters: 500,
      );
      expect(result.isOk, isTrue);
    });

    test('rejects implausible speed', () {
      final result = validateReport(
        lat: 23.8103,
        lng: 90.4125,
        deviceTs: 100,
        receivedTs: 105,
        speedKmh: 200,
      );
      expect(result.isErr, isTrue);
      final err = result as Err<ValidatedReport>;
      expect(err.code, RejectionReason.implausibleSpeed);
    });

    test('rejects negative speed', () {
      final result = validateReport(
        lat: 23.8103,
        lng: 90.4125,
        deviceTs: 100,
        receivedTs: 105,
        speedKmh: -1,
      );
      expect(result.isErr, isTrue);
    });
  });

  group('constants', () {
    test('routeMatchMeters is 300', () {
      expect(routeMatchMeters, 300);
    });
    test('staleSeconds is 600', () {
      expect(staleSeconds, 600);
    });
    test('unavailableSeconds is 1800', () {
      expect(unavailableSeconds, 1800);
    });
    test('maxSpeedKmh is 180', () {
      expect(maxSpeedKmh, 180);
    });
    test('stationDwellSpeedKmh is 12', () {
      expect(stationDwellSpeedKmh, 12);
    });
  });
}
