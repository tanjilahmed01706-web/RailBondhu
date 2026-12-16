/* Speed and heading estimation between two validated fixes (§8).
 *
 * Side-effect free and fully testable. Never shows unsupported speed:
 * returns nulls when evidence is insufficient.
 */
import 'package:railbondhu/src/tracking/position.dart';
import 'package:railbondhu/src/tracking/validation.dart';

/// The provenance authority of a position report.
enum SourceType { operator, passenger, estimated }

/// A validated + route-matched position fix.
class MatchedFix {
  const MatchedFix({
    required this.lat,
    required this.lng,
    required this.progress,
    this.speedKmh,
    this.headingDeg,
    this.accuracyMeters,
    required this.source,
    required this.deviceTs,
    required this.receivedTs,
    required this.onRoute,
    required this.routeMetersOff,
  });

  final double lat;
  final double lng;
  final double progress; // 0..1 along route
  final double? speedKmh; // validated speed, null if unsupported
  final double? headingDeg; // validated bearing, null if unsupported
  final double? accuracyMeters;
  final SourceType source; // 'operator' | 'passenger' | 'estimated'
  final int deviceTs;
  final int receivedTs;
  final bool onRoute; // false = deviating / geometry missing
  final double routeMetersOff; // distance off route (meters)

  @override
  String toString() =>
      'MatchedFix($lat,$lng progress=$progress source=$source)';
}

/// Estimate speed (km/h) and heading (degrees) between two validated fixes.
///
/// Returns nulls when evidence is insufficient (§8: never show unsupported
/// speed). Requires a previous fix; `prev == null` yields nulls.
///
/// `dtSec` is computed from `receivedTs` and must be in (0, 24h]; the implied
/// speed must not exceed `maxSpeedKmh`, otherwise the jump is treated as
/// implausible and nulls are returned.
Map<String, double?> estimateSpeedAndHeading(
  MatchedFix? prev,
  MatchedFix curr,
) {
  if (prev == null) {
    return {'speedKmh': null, 'headingDeg': null};
  }

  final distM = haversineMeters([prev.lat, prev.lng], [curr.lat, curr.lng]);
  final dtSec = curr.receivedTs - prev.receivedTs;
  if (dtSec <= 0 || dtSec > 24 * 3600) {
    return {'speedKmh': null, 'headingDeg': null};
  }

  final speedKmh = (distM / 1000) / (dtSec / 3600);
  if (speedKmh > maxSpeedKmh) {
    return {'speedKmh': null, 'headingDeg': null}; // implausible jump
  }

  final headingDeg = bearing([prev.lat, prev.lng], [curr.lat, curr.lng]);
  return {'speedKmh': speedKmh, 'headingDeg': headingDeg};
}
