/// ETA estimation helpers for the RailBondhu position & ETA engine (§8).
///
/// Total, side-effect free functions. `nowMinutesBD` accepts an injected
/// `DateTime` so it stays deterministic in tests (a real app injects a
/// `Clock`; here the parameter is the seam).
/// The result of [estimateETA].
class EtaEstimate {
  const EtaEstimate({
    required this.etaMin,
    required this.basis,
    required this.note,
  });

  /// Estimated arrival as minutes from midnight, or `null` when no
  /// defensible estimate exists (never false precision).
  final int? etaMin;

  /// `'live'`, `'timetable'`, or `null` when unavailable.
  final String? basis;

  /// Human-readable provenance note explaining how the estimate was produced.
  final String note;

  @override
  String toString() => 'EtaEstimate(etaMin=$etaMin basis=$basis)';
}

/// Estimate ETA at destination from current progress.
///
/// - Prefers the live basis: `progress` + `routeKm` + a supported
///   `speedKmh` → time to cover the remaining route.
/// - Falls back to the timetable basis when live speed evidence is
///   insufficient.
/// - Returns `etaMin == null` when no defensible estimate exists.
///
/// `routeKm` is total route length in km (precomputed from the polyline).
/// `timetableETAmin` is the scheduled arrival as minutes from midnight, or
/// `null`. `nowMin` is the current time as minutes from midnight (for the
/// live absolute ETA), or `null` to report a relative "minutes from now".
EtaEstimate estimateETA({
  required double? progress,
  required double? routeKm,
  required double? speedKmh,
  required int? timetableETAmin,
  required int? nowMin,
}) {
  // Live basis: need progress, route length, and a supported speed.
  if (progress != null &&
      routeKm != null &&
      routeKm > 0 &&
      speedKmh != null &&
      speedKmh > 0) {
    final remainingKm = routeKm * (1 - progress);
    final minutes = (remainingKm / speedKmh) * 60;
    if (nowMin != null) {
      final raw = nowMin + minutes;
      return EtaEstimate(
        etaMin: raw.clamp(0, 24 * 60).round(),
        basis: 'live',
        note:
            'ETA from live position: '
            '${remainingKm.toStringAsFixed(1)} km remaining at '
            '${speedKmh.toStringAsFixed(0)} km/h',
      );
    }
    return EtaEstimate(
      etaMin: minutes.round(),
      basis: 'live',
      note: 'ETA from live position: ~${minutes.round()} min from now',
    );
  }

  // Timetable fallback: no defensible live speed → use scheduled arrival.
  if (timetableETAmin != null) {
    return EtaEstimate(
      etaMin: timetableETAmin,
      basis: 'timetable',
      note: 'ETA from published timetable (no live speed evidence)',
    );
  }

  return const EtaEstimate(
    etaMin: null,
    basis: null,
    note: 'ETA unavailable: no live speed evidence and no timetable arrival',
  );
}

/// Minutes from midnight for an `HH:MM` string, or `null` if malformed.
int? hhmmToMinutes(String hhmm) {
  final m = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(hhmm);
  if (m == null) return null;
  final h = int.tryParse(m.group(1)!);
  final min = int.tryParse(m.group(2)!);
  if (h == null || min == null) return null;
  if (h < 0 || h > 23 || min < 0 || min > 59) return null;
  return h * 60 + min;
}

/// Current minutes from midnight in Bangladesh time (UTC+6).
///
/// `now` is injected so the function is deterministic and testable; pass
/// `DateTime.now()` in production.
int nowMinutesBD({DateTime? now}) {
  final nowUtc = now ?? DateTime.now().toUtc();
  var bdMin = nowUtc.hour * 60 + nowUtc.minute + 6 * 60; // +6 UTC
  bdMin = ((bdMin % (24 * 60)) + 24 * 60) % (24 * 60);
  return bdMin;
}
