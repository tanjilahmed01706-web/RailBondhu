// GPS report submission for RailBondhu's crowdsourced GPS reporting (§7).
//
// Submits GPS reports via [GpsReportRepository.submitReport], performs
// client-side pre-validation with [validateReport], and enforces client-side
// rate-limit awareness so the app never floods the server.
//
// Minimal data collection (lat/lng, accuracy, speed, bearing, timestamps,
// session id) — no unnecessary device identifiers.

import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../data/failures.dart';
import '../data/models.dart';
import '../data/repositories.dart';

/// The result of submitting a GPS report.
sealed class GpsReportSubmissionResult {
  const GpsReportSubmissionResult();
}

/// Report accepted by the server.
final class GpsReportSubmitted extends GpsReportSubmissionResult {
  const GpsReportSubmitted(this.report);
  final GpsReport report;
}

/// Report failed validation before submission.
final class GpsReportValidationFailed extends GpsReportSubmissionResult {
  const GpsReportValidationFailed(this.code, this.message);
  final String code;
  final String message;
}

/// Report failed to submit (network/server error).
final class GpsReportSubmissionFailed extends GpsReportSubmissionResult {
  const GpsReportSubmissionFailed(this.failure);
  final Failure failure;
}

/// Rate-limit state so the client paces submissions.
class SubmissionRateLimiter {
  SubmissionRateLimiter({
    required this.minIntervalSeconds,
    this.clock = DateTime.now,
  });

  /// Minimum seconds between submissions.
  final int minIntervalSeconds;

  /// Injected clock (deterministic for tests).
  final DateTime Function() clock;

  DateTime? _lastSubmission;

  /// Whether a submission is allowed right now.
  bool get canSubmit {
    if (_lastSubmission == null) return true;
    return clock().difference(_lastSubmission!).inSeconds >= minIntervalSeconds;
  }

  /// Seconds remaining until the next submission is allowed, or 0.
  int get secondsRemaining {
    if (_lastSubmission == null) return 0;
    final elapsed = clock().difference(_lastSubmission!).inSeconds;
    return (minIntervalSeconds - elapsed).clamp(0, minIntervalSeconds);
  }

  /// Record that a submission just occurred.
  void markSubmitted() => _lastSubmission = clock();
}

/// Default minimum interval between GPS report submissions (seconds).
const kDefaultMinSubmissionIntervalSeconds = 10;

/// Notifier owning GPS report submission state.
class GpsReportSubmissionNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {
    // Nothing to load; submission is triggered via [submitReport].
  }

  GpsReportRepository get _repository => ref.read(gpsReportRepositoryProvider);

  /// Validate a GPS report client-side.
  /// Returns a [ValidationFailure] if invalid, or null if valid.
  ValidationFailure? _validateReport({
    required double lat,
    required double lng,
    required DateTime deviceTs,
    double? speedKmh,
    double? accuracyMeters,
  }) {
    // Invalid coordinates.
    if (!lat.isFinite || !lng.isFinite) {
      return const ValidationFailure(
        code: 'invalid-coordinates',
        message: 'Latitude and longitude must be finite numbers',
      );
    }
    if (lat < -90 || lat > 90 || lng < -180 || lng > 180) {
      return const ValidationFailure(
        code: 'invalid-coordinates',
        message: 'Latitude must be -90..90 and longitude -180..180',
      );
    }

    // Out-of-order timestamps: device clock can't be in the future relative
    // to receipt (allowing a small drift tolerance).
    const maxDeviceClockDriftSec = 60;
    const maxDeviceAgeSec = 24 * 3600;
    final nowSec = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final deviceSec = deviceTs.millisecondsSinceEpoch ~/ 1000;
    if (deviceSec > nowSec + maxDeviceClockDriftSec) {
      return const ValidationFailure(
        code: 'out-of-order-timestamps',
        message: 'Device timestamp is after the received timestamp',
      );
    }
    if (nowSec - deviceSec > maxDeviceAgeSec) {
      return const ValidationFailure(
        code: 'stale-device-timestamp',
        message: 'Device timestamp is older than 24 hours',
      );
    }

    // Poor GPS accuracy.
    const minAccuracyM = 3.0;
    const maxAccuracyM = 500.0;
    if (accuracyMeters != null &&
        (accuracyMeters < minAccuracyM || accuracyMeters > maxAccuracyM)) {
      return ValidationFailure(
        code: 'poor-gps-accuracy',
        message:
            'GPS accuracy outside plausible range '
            '($minAccuracyM–$maxAccuracyM m)',
      );
    }

    // Implausible speed.
    const maxSpeedKmh = 180.0;
    if (speedKmh != null && (speedKmh < 0 || speedKmh > maxSpeedKmh)) {
      return ValidationFailure(
        code: 'implausible-speed',
        message: 'Speed $speedKmh km/h is implausible for BD rail',
      );
    }

    return null; // Valid
  }

  /// Submit a GPS report after client-side pre-validation and rate-limit check.
  Future<GpsReportSubmissionResult> submitReport({
    required String sessionId,
    required String? trainId,
    required double lat,
    required double lng,
    required DateTime deviceTs,
    double? speedKmh,
    double? accuracyMeters,
    double? headingDeg,
  }) async {
    // Rate-limit awareness: refuse if we're still cooling down.
    final limiter = ref.read(submissionRateLimiterProvider);
    if (!limiter.canSubmit) {
      return GpsReportSubmissionFailed(
        const ValidationFailure(
          code: 'rate_limited',
          message: 'Please wait before sending another report',
        ),
      );
    }

    // Client-side pre-validation.
    final validationError = _validateReport(
      lat: lat,
      lng: lng,
      deviceTs: deviceTs,
      speedKmh: speedKmh,
      accuracyMeters: accuracyMeters,
    );

    if (validationError != null) {
      return GpsReportValidationFailed(
        validationError.code,
        validationError.message,
      );
    }

    // Build the minimal report payload — lat/lng, accuracy, speed, bearing,
    // timestamps, session id. No device identifiers.
    final report = GpsReport(
      id: '', // assigned by the server
      sessionId: sessionId,
      trainId: trainId,
      lat: lat,
      lng: lng,
      accuracyMeters: accuracyMeters,
      speedKmh: speedKmh,
      headingDeg: headingDeg,
      deviceTs: deviceTs,
      source: 'passenger',
      validationStatus: 'pending',
    );

    final result = await _repository.submitReport(report);
    if (result case Ok(:final value)) {
      limiter.markSubmitted();
      return GpsReportSubmitted(value);
    }
    if (result case Err(:final error)) {
      return GpsReportSubmissionFailed(error);
    }
    return GpsReportSubmissionFailed(
      const ValidationFailure(
        code: 'unknown',
        message: 'Unknown submission error',
      ),
    );
  }
}

/// Provider for [GpsReportSubmissionNotifier].
final gpsReportSubmissionNotifierProvider =
    AsyncNotifierProvider<GpsReportSubmissionNotifier, void>(
      GpsReportSubmissionNotifier.new,
    );

/// Client-side rate limiter for GPS report submissions.
final submissionRateLimiterProvider = Provider<SubmissionRateLimiter>((ref) {
  return SubmissionRateLimiter(
    minIntervalSeconds: kDefaultMinSubmissionIntervalSeconds,
  );
});
