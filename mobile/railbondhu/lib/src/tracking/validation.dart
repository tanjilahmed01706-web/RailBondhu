/// GPS report validation for the RailBondhu position & ETA engine (§8).
///
/// Total, side-effect free validation: every input yields an [Ok] holding the
/// normalized report or an [Err] holding a machine-readable rejection reason.
/// A normalized, validated GPS report.
final class ValidatedReport {
  const ValidatedReport({
    required this.lat,
    required this.lng,
    required this.deviceTs,
    required this.receivedTs,
    this.speedKmh,
    this.accuracyMeters,
  });

  final double lat;
  final double lng;
  final int deviceTs; // client-reported device timestamp (epoch seconds)
  final int receivedTs; // server-received timestamp (epoch seconds)
  final double? speedKmh;
  final double? accuracyMeters;

  @override
  String toString() =>
      'ValidatedReport($lat,$lng deviceTs=$deviceTs receivedTs=$receivedTs)';
}

/// Plausibility thresholds for BD rail GPS reports.
const double routeMatchMeters = 300;
const int staleSeconds = 600; // >10 min old → "stale"
const int unavailableSeconds = 1800; // >30 min old → unavailable
const int minSpeedObservations = 2;
const double maxSpeedKmh = 180; // implausible above this for BD rail
const double stationDwellSpeedKmh = 12; // below this → stopped at station

const double minAccuracyM = 3;
const double maxAccuracyM = 500;

const int _maxDeviceClockDriftSec = 60;
const int _maxDeviceAgeSec = 24 * 3600;

/// Sealed result of validating a GPS report.
sealed class ValidationResult<T> {
  const ValidationResult();
  bool get isOk => this is Ok<T>;
  bool get isErr => this is Err<T>;
}

/// A successful validation carrying the normalized [ValidatedReport].
final class Ok<T> extends ValidationResult<T> {
  const Ok(this.value);
  final T value;
  @override
  String toString() => 'Ok($value)';
}

/// A failed validation carrying a machine-readable rejection [code].
final class Err<T> extends ValidationResult<T> {
  const Err(this.code, this.message);
  final String code;
  final String message;
  @override
  String toString() => 'Err($code: $message)';
}

/// Rejection reasons produced by [validateReport].
abstract class RejectionReason {
  static const invalidCoordinates = 'invalid-coordinates';
  static const outOfOrderTimestamps = 'out-of-order-timestamps';
  static const staleDeviceTimestamp = 'stale-device-timestamp';
  static const poorGpsAccuracy = 'poor-gps-accuracy';
  static const implausibleSpeed = 'implausible-speed';
}

/// Validate a raw GPS report against plausibility rules.
///
/// Returns [Ok] carrying the normalized [ValidatedReport] on success, or
/// [Err] carrying one of:
///   - `invalid-coordinates`
///   - `out-of-order-timestamps`
///   - `stale-device-timestamp`
///   - `poor-gps-accuracy`
///   - `implausible-speed`
ValidationResult<ValidatedReport> validateReport({
  required double lat,
  required double lng,
  required int deviceTs,
  required int receivedTs,
  double? speedKmh,
  double? accuracyMeters,
}) {
  // Invalid coordinates
  if (!lat.isFinite || !lng.isFinite) {
    return const Err(
      RejectionReason.invalidCoordinates,
      'Latitude and longitude must be finite numbers',
    );
  }
  if (lat < -90 || lat > 90 || lng < -180 || lng > 180) {
    return const Err(
      RejectionReason.invalidCoordinates,
      'Latitude must be -90..90 and longitude -180..180',
    );
  }

  // Out-of-order timestamps: device clock can't be in the future relative
  // to receipt (allowing a small drift tolerance).
  if (deviceTs > receivedTs + _maxDeviceClockDriftSec) {
    return const Err(
      RejectionReason.outOfOrderTimestamps,
      'Device timestamp is after the received timestamp',
    );
  }
  if (receivedTs - deviceTs > _maxDeviceAgeSec) {
    return const Err(
      RejectionReason.staleDeviceTimestamp,
      'Device timestamp is older than 24 hours',
    );
  }

  // Poor GPS accuracy
  if (accuracyMeters != null &&
      (accuracyMeters < minAccuracyM || accuracyMeters > maxAccuracyM)) {
    return const Err(
      RejectionReason.poorGpsAccuracy,
      'GPS accuracy outside plausible range '
      '($minAccuracyM–$maxAccuracyM m)',
    );
  }

  // Implausible speed
  if (speedKmh != null && (speedKmh < 0 || speedKmh > maxSpeedKmh)) {
    return Err(
      RejectionReason.implausibleSpeed,
      'Speed $speedKmh km/h is implausible for BD rail',
    );
  }

  return Ok(
    ValidatedReport(
      lat: lat,
      lng: lng,
      deviceTs: deviceTs,
      receivedTs: receivedTs,
      speedKmh: speedKmh,
      accuracyMeters: accuracyMeters,
    ),
  );
}
