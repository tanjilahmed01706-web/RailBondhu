/// Staleness tracking for the RailBondhu position & ETA engine (§8).
///
/// Total, side-effect free. `nowSec` is injected so the function is
/// deterministic in tests (a real app injects a `Clock`).
const int staleSeconds = 600; // >10 min old → "stale"
const int unavailableSeconds = 1800; // >30 min old → unavailable

/// The result of [stalenessStatus].
class StalenessStatus {
  const StalenessStatus({
    required this.updatedMinAgo,
    required this.stale,
    required this.unavailable,
  });

  /// Minutes since the last update (`null` when there is no update).
  final int? updatedMinAgo;

  /// True when the position is older than `staleSeconds`.
  final bool stale;

  /// True when the position is older than `unavailableSeconds` (or missing).
  final bool unavailable;

  @override
  String toString() =>
      'StalenessStatus(updatedMinAgo=$updatedMinAgo stale=$stale unavailable=$unavailable)';
}

/// Compute staleness status for a position last seen at `lastUpdate`
/// (epoch seconds), relative to `nowSec` (epoch seconds, defaults to now).
StalenessStatus stalenessStatus({
  required int? lastUpdate,
  required int nowSec,
}) {
  if (lastUpdate == null) {
    return const StalenessStatus(
      updatedMinAgo: null,
      stale: true,
      unavailable: true,
    );
  }

  final ageSec = nowSec - lastUpdate;
  final updatedMinAgo = ageSec < 0 ? 0 : (ageSec / 60).round();

  return StalenessStatus(
    updatedMinAgo: updatedMinAgo,
    stale: ageSec > staleSeconds,
    unavailable: ageSec > unavailableSeconds,
  );
}
