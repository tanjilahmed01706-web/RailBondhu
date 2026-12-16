/* Train-state aggregation for the RailBondhu position & ETA engine (§8).
 *
 * buildTrainState aggregates validated, route-matched fixes into a
 * publishable TrainState with an EstimateProvenance, applying the §8
 * safeguards:
 *   - Never show false precision.
 *   - Never compute ETA from a single noisy GPS point.
 *   - Never show an old position as live.
 *   - Separate scheduled, estimated, and observed times.
 *   - Handle trains stopped at stations, route deviations, and missing
 *     geometry.
 *
 * Everything here is pure and side-effect free; nowSec is injected so the
 * function is deterministic and testable.
 */
import 'package:railbondhu/src/tracking/eta.dart';
import 'package:railbondhu/src/tracking/position.dart';
import 'package:railbondhu/src/tracking/speed_heading.dart';
import 'package:railbondhu/src/tracking/staleness.dart';
import 'package:railbondhu/src/tracking/validation.dart';

const int stationDwellProximityM = 150; // within ~150 m of a station stop

/// The timetable status of a train.
enum TrainStatus { ontime, delayed, early, unknown }

/// Current published train state sent to clients.
final class TrainState {
  const TrainState({
    required this.trainId,
    required this.progress,
    required this.status,
    required this.delayMinutes,
    required this.speedKmh,
    required this.headingDeg,
    required this.nextStationId,
    required this.eta,
    required this.etaBasis,
    required this.confidence,
    required this.updatedMinAgo,
    required this.stale,
    required this.unavailable,
    required this.source,
    required this.lastUpdate,
  });

  final String trainId;
  final double? progress; // null = unknown
  final TrainStatus status;
  final int? delayMinutes; // vs timetable
  final double? speedKmh;
  final double? headingDeg;
  final String? nextStationId;
  final String? eta; // HH:MM or null
  final String? etaBasis; // 'live' | 'timetable' | 'estimated' | null
  final SourceType confidence;
  final int? updatedMinAgo;
  final bool stale;
  final bool unavailable;
  final SourceType source;
  final int? lastUpdate; // epoch seconds

  TrainState copyWith({
    String? trainId,
    double? progress,
    TrainStatus? status,
    int? delayMinutes,
    double? speedKmh,
    double? headingDeg,
    String? nextStationId,
    String? eta,
    String? etaBasis,
    SourceType? confidence,
    int? updatedMinAgo,
    bool? stale,
    bool? unavailable,
    SourceType? source,
    int? lastUpdate,
  }) {
    return TrainState(
      trainId: trainId ?? this.trainId,
      progress: progress ?? this.progress,
      status: status ?? this.status,
      delayMinutes: delayMinutes ?? this.delayMinutes,
      speedKmh: speedKmh ?? this.speedKmh,
      headingDeg: headingDeg ?? this.headingDeg,
      nextStationId: nextStationId ?? this.nextStationId,
      eta: eta ?? this.eta,
      etaBasis: etaBasis ?? this.etaBasis,
      confidence: confidence ?? this.confidence,
      updatedMinAgo: updatedMinAgo ?? this.updatedMinAgo,
      stale: stale ?? this.stale,
      unavailable: unavailable ?? this.unavailable,
      source: source ?? this.source,
      lastUpdate: lastUpdate ?? this.lastUpdate,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TrainState &&
          runtimeType == other.runtimeType &&
          trainId == other.trainId &&
          progress == other.progress &&
          status == other.status &&
          delayMinutes == other.delayMinutes &&
          speedKmh == other.speedKmh &&
          headingDeg == other.headingDeg &&
          nextStationId == other.nextStationId &&
          eta == other.eta &&
          etaBasis == other.etaBasis &&
          confidence == other.confidence &&
          updatedMinAgo == other.updatedMinAgo &&
          stale == other.stale &&
          unavailable == other.unavailable &&
          source == other.source &&
          lastUpdate == other.lastUpdate;

  @override
  int get hashCode => Object.hash(
    trainId,
    progress,
    status,
    delayMinutes,
    speedKmh,
    headingDeg,
    nextStationId,
    eta,
    etaBasis,
    confidence,
    updatedMinAgo,
    stale,
    unavailable,
    source,
    lastUpdate,
  );

  @override
  String toString() => 'TrainState(train: $trainId, progress=$progress)';
}

/// Provenance explaining how an estimate was produced.
final class EstimateProvenance {
  const EstimateProvenance({
    required this.basis,
    required this.fixCount,
    required this.newestFixAgeSec,
    required this.source,
    required this.note,
  });

  /// 'live-report' | 'interpolated' | 'timetable-only' | 'unavailable'
  final String basis;
  final int fixCount;
  final int? newestFixAgeSec;
  final SourceType source;
  final String note;

  @override
  String toString() => 'EstimateProvenance(basis=$basis fixCount=$fixCount)';
}

/// A scheduled stop of a train at a station, used for dwell detection.
final class TrainStop {
  const TrainStop({
    required this.stationId,
    required this.lat,
    required this.lng,
  });

  final String stationId;
  final double lat;
  final double lng;
}

/// Format `totalMinutes` (from midnight) as an `HH:MM` string.
String _formatHhMm(int totalMinutes) {
  final h = totalMinutes ~/ 60;
  final m = totalMinutes % 60;
  final hh = h.toString().padLeft(2, '0');
  final mm = m.toString().padLeft(2, '0');
  return '$hh:$mm';
}

/// Minutes from midnight in Bangladesh time (UTC+6) for `nowSec` (epoch
/// seconds). Keeps `buildTrainState` deterministic when `nowSec` is injected.
int _nowMinutesBD(int nowSec) {
  final utcMin = (nowSec % (24 * 3600)) ~/ 60;
  var bdMin = utcMin + 6 * 60; // +6 UTC
  bdMin = ((bdMin % (24 * 60)) + 24 * 60) % (24 * 60);
  return bdMin;
}

/// Whether the train is stopped at a station, given current progress and
/// speed. Returns the matched station id and its progress on the route.
StoppedAtStation _isStoppedAtStation(
  double? progress,
  double? speedKmh,
  List<TrainStop> stops,
  List<LatLng> route,
) {
  if (progress == null) {
    return const StoppedAtStation(false, null, null);
  }
  if (speedKmh == null || speedKmh > stationDwellSpeedKmh) {
    return const StoppedAtStation(false, null, null);
  }

  StoppedAtStation? best;
  for (final st in stops) {
    final proj = projectToRoute(st.lat, st.lng, route);
    final dist = (progress - proj.progress).abs() * 1000; // rough progress-km
    if (best == null || dist < best.dist) {
      best = StoppedAtStation(
        false,
        st.stationId,
        proj.progress,
        dist: proj.routeMetersOff,
      );
    }
  }

  if (best == null) {
    return const StoppedAtStation(false, null, null);
  }
  if (best.dist <= stationDwellProximityM) {
    return StoppedAtStation(
      true,
      best.stationId,
      best.progressAtStop,
      dist: best.dist,
    );
  }
  return StoppedAtStation(false, null, null);
}

/// Result of the station-stop check.
final class StoppedAtStation {
  const StoppedAtStation(
    this.stopped,
    this.stationId,
    this.progressAtStop, {
    this.dist = 0,
  });

  final bool stopped;
  final String? stationId;
  final double? progressAtStop;
  final double dist;
}

/// Aggregate validated fixes into a publishable [TrainState] with
/// [EstimateProvenance].
///
/// `fixes` are newest first. `nowSec` (epoch seconds) is injected; it defaults
/// to the current time.
(TrainState state, EstimateProvenance provenance) buildTrainState({
  required String trainId,
  required List<MatchedFix> fixes,
  required List<LatLng> route,
  required double? routeKm,
  required List<TrainStop> stops,
  required int? timetableETAmin,
  required TrainStatus status,
  required int? delayMinutes,
  int? nowSec,
}) {
  final now = nowSec ?? DateTime.now().millisecondsSinceEpoch ~/ 1000;
  final newest = fixes.isNotEmpty ? fixes.first : null;
  final prev = fixes.length > 1 ? fixes[1] : null;

  final staleness = stalenessStatus(
    lastUpdate: newest?.receivedTs,
    nowSec: now,
  );

  double? progress;
  double? speedKmh;
  double? headingDeg;
  var source = SourceType.estimated;

  if (newest != null) {
    progress = newest.progress;
    speedKmh = newest.speedKmh;
    headingDeg = newest.headingDeg;
    source = newest.source;
  } else if (prev != null) {
    // No newest fix, but an older one exists → interpolated, not live.
    progress = prev.progress;
    source = prev.source;
  }

  // Speed/heading from two fixes when unsupported by the newest alone.
  if (speedKmh == null && prev != null && newest != null) {
    final est = estimateSpeedAndHeading(prev, newest);
    speedKmh = est['speedKmh'];
    headingDeg = est['headingDeg'];
  }

  final stopped = _isStoppedAtStation(progress, speedKmh, stops, route);

  // ETA
  final nowMin = _nowMinutesBD(now);
  final eta = estimateETA(
    progress: progress,
    routeKm: routeKm,
    speedKmh: speedKmh,
    timetableETAmin: timetableETAmin,
    nowMin: nowMin,
  );

  final etaBasis = switch (eta.basis) {
    'live' => 'live',
    'timetable' => 'timetable',
    _ => null,
  };

  // Confidence: freshness + source + count
  var confidence = source;
  if (staleness.unavailable || staleness.stale) {
    confidence = SourceType.estimated;
  }

  final fixCount = fixes.length;
  final newestFixAgeSec = newest != null ? now - newest.receivedTs : null;

  final String basis;
  final String note;
  if (staleness.unavailable) {
    basis = 'unavailable';
    note = 'No recent position report; tracking unavailable.';
  } else if (newest != null) {
    basis = 'live-report';
    final singlePassenger =
        newest.source == SourceType.passenger && fixCount < 2;
    note = singlePassenger
        ? '${eta.note} (single passenger report; not treated as authoritative)'
        : eta.note;
  } else if (prev != null) {
    basis = 'interpolated';
    note = 'Position interpolated from last known fix; not current.';
  } else {
    basis = 'timetable-only';
    note = 'No live position report; position from timetable estimate.';
  }

  final etaMinutes = eta.etaMin;

  final state = TrainState(
    trainId: trainId,
    progress: staleness.unavailable ? null : progress,
    status: status,
    delayMinutes: delayMinutes,
    speedKmh: staleness.unavailable ? null : speedKmh,
    headingDeg: staleness.unavailable ? null : headingDeg,
    nextStationId: stopped.stopped ? stopped.stationId : null,
    eta: etaMinutes == null ? null : _formatHhMm(etaMinutes),
    etaBasis: etaBasis,
    confidence: confidence,
    updatedMinAgo: staleness.updatedMinAgo,
    stale: staleness.stale,
    unavailable: staleness.unavailable,
    source: source,
    lastUpdate: newest?.receivedTs,
  );

  final provenance = EstimateProvenance(
    basis: basis,
    fixCount: fixCount,
    newestFixAgeSec: newestFixAgeSec,
    source: source,
    note: note,
  );

  return (state, provenance);
}
