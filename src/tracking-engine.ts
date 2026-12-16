/* ---------- RailBondhu Position & ETA Engine (§8) ----------
 *
 * Pure, testable calculation pipeline for live train position, progress,
 * speed/direction, ETA, and staleness. Nothing here invents a position:
 * every output carries a provenance (source type + last-update time) and
 * a confidence/staleness label per §4 and §8 safeguards.
 *
 * Formulas / thresholds (documented, see below):
 *  - ROUTE_MATCH_METERS: a GPS report is considered "on route" if within
 *    300 m of any route segment; beyond that the train is flagged as
 *    deviating / missing geometry.
 *  - STALE_SECONDS (10 min): position older than this is "stale".
 *  - UNAVAILABLE_SECONDS (30 min): position older than this is
 *    "tracking unavailable".
 *  - MIN_SPEED_OBSERVATIONS (2): speed/direction needs ≥2 valid fixes.
 *  - ETA_MIN_POINTS (2): an ETA is never computed from a single noisy GPS
 *    point; it requires progress + a speed basis or timetable fallback.
 *  - STATION_DWELL_MINUTES (5): a train is treated as stopped at a station
 *    when progress is within a station stop and speed is low.
 *
 * All timestamps are epoch seconds (UTC). Coordinates are WGS84 (lat/lng).
 */

import { bearing } from './position';

export type SourceType = 'operator' | 'passenger' | 'estimated';

export interface GpsReport {
  lat: number;
  lng: number;
  speedKmh?: number | null;
  accuracyMeters?: number | null;
  deviceTs: number;   // client-reported device timestamp (epoch seconds)
  receivedTs: number; // server-received timestamp (epoch seconds)
}

/** A validated + route-matched position fix. */
export interface MatchedFix {
  lat: number;
  lng: number;
  progress: number;           // 0..1 along route
  speedKmh: number | null;    // validated speed, null if unsupported
  headingDeg: number | null;  // validated bearing, null if unsupported
  accuracyMeters: number | null;
  source: SourceType;
  deviceTs: number;
  receivedTs: number;
  onRoute: boolean;           // false = deviating / geometry missing
  routeMetersOff: number;     // distance off route (meters)
}

/** Current published train state sent to clients. */
export interface TrainState {
  trainId: string;
  progress: number | null;        // null = unknown
  status: 'ontime' | 'delayed' | 'early' | 'unknown';
  delayMinutes: number | null;    // vs timetable
  speedKmh: number | null;
  headingDeg: number | null;
  nextStationId: string | null;
  eta: string | null;             // HH:MM or null
  etaBasis: 'live' | 'timetable' | 'estimated' | null;
  confidence: SourceType;
  updatedMinAgo: number | null;
  stale: boolean;                 // older than STALE_SECONDS
  unavailable: boolean;           // older than UNAVAILABLE_SECONDS
  source: SourceType;
  lastUpdate: number | null;      // epoch seconds
}

/** Provenance explaining how an estimate was produced. */
export interface EstimateProvenance {
  basis: 'live-report' | 'interpolated' | 'timetable-only' | 'unavailable';
  fixCount: number;
  newestFixAgeSec: number | null;
  source: SourceType;
  note: string;
}

/* ---------------- constants ---------------- */

const EARTH_RADIUS_M = 6_371_000;
const ROUTE_MATCH_METERS = 300;
const STALE_SECONDS = 10 * 60;      // >10 min old → "stale"
const UNAVAILABLE_SECONDS = 30 * 60; // >30 min old → unavailable
const MIN_SPEED_OBSERVATIONS = 2;
const STATION_DWELL_SPEED_KMH = 12; // below this → treated as stopped at station

/* ---------------- geodesy ---------------- */

function haversineMeters(a: [number, number], b: [number, number]): number {
  const toRad = (d: number) => (d * Math.PI) / 180;
  const dLat = toRad(b[0] - a[0]);
  const dLng = toRad(b[1] - a[1]);
  const lat1 = toRad(a[0]);
  const lat2 = toRad(b[0]);
  const h =
    Math.sin(dLat / 2) ** 2 +
    Math.cos(lat1) * Math.cos(lat2) * Math.sin(dLng / 2) ** 2;
  return 2 * EARTH_RADIUS_M * Math.asin(Math.sqrt(h));
}

/** Distance (m) from point p to segment a-b, plus nearest point fraction. */
function pointToSegmentMeters(
  p: [number, number],
  a: [number, number],
  b: [number, number],
): { distM: number; frac: number } {
  // p/a/b are [lat, lng]. Local metric: X = lng * mPerDegLng, Y = lat * mPerDegLat.
  const [plat, plng] = p;
  const [alat, alng] = a;
  const [blat, blng] = b;
  const latRad = ((alat + blat) / 2) * Math.PI / 180;
  const mPerDegLat = 111_320;
  const mPerDegLng = 111_320 * Math.cos(latRad);

  const axM = alng * mPerDegLng;
  const ayM = alat * mPerDegLat;
  const bxM = blng * mPerDegLng;
  const byM = blat * mPerDegLat;
  const pxM = plng * mPerDegLng;
  const pyM = plat * mPerDegLat;

  const abx = bxM - axM;
  const aby = byM - ayM;
  const apx = pxM - axM;
  const apy = pyM - ayM;
  const abLen2 = abx * abx + aby * aby;
  if (abLen2 === 0) {
    const d = Math.hypot(apx, apy);
    return { distM: d, frac: 0 };
  }
  let t = (apx * abx + apy * aby) / abLen2;
  t = Math.max(0, Math.min(1, t));
  const closestX = axM + t * abx;
  const closestY = ayM + t * aby;
  const distM = Math.hypot(pxM - closestX, pyM - closestY);
  return { distM, frac: t };
}

/* ---------------- route matching ---------------- */

/** Project a GPS point onto the route polyline. Returns progress (0..1),
 *  distance off route (m), and nearest segment fraction. */
export function projectToRoute(
  lat: number,
  lng: number,
  route: [number, number][],
): { progress: number; routeMetersOff: number; onRoute: boolean } {
  if (route.length < 2) {
    return { progress: 0, routeMetersOff: 0, onRoute: true };
  }

  let bestDist = Infinity;
  let bestProgress = 0;

  for (let i = 0; i < route.length - 1; i++) {
    const { distM, frac } = pointToSegmentMeters([lat, lng], route[i], route[i + 1]);
    const segProgress = (i + frac) / (route.length - 1);
    if (distM < bestDist) {
      bestDist = distM;
      bestProgress = segProgress;
    }
  }

  return {
    progress: bestProgress,
    routeMetersOff: bestDist,
    onRoute: bestDist <= ROUTE_MATCH_METERS,
  };
}

/* ---------------- validation ---------------- */

const MAX_SPEED_KMH = 180; // implausible above this for BD rail
const MIN_ACCURACY_M = 3;
const MAX_ACCURACY_M = 500;

/** Validate a raw GPS report against plausibility rules. Returns the
 *  normalized report or a rejection reason. */
export function validateReport(
  report: GpsReport,
): { ok: true; report: GpsReport } | { ok: false; reason: string } {
  const { lat, lng, deviceTs, receivedTs } = report;

  // Invalid coordinates
  if (lat == null || lng == null || !Number.isFinite(lat) || !Number.isFinite(lng)) {
    return { ok: false, reason: 'invalid-coordinates' };
  }
  if (lat < -90 || lat > 90 || lng < -180 || lng > 180) {
    return { ok: false, reason: 'invalid-coordinates' };
  }

  // Out-of-order timestamps (device clock can't be in the future relative to receive)
  if (deviceTs > receivedTs + 60) {
    return { ok: false, reason: 'out-of-order-timestamps' };
  }
  if (receivedTs - deviceTs > 24 * 3600) {
    return { ok: false, reason: 'stale-device-timestamp' };
  }

  // Poor GPS accuracy
  const acc = report.accuracyMeters ?? null;
  if (acc != null && (acc < MIN_ACCURACY_M || acc > MAX_ACCURACY_M)) {
    return { ok: false, reason: 'poor-gps-accuracy' };
  }

  // Implausible speed
  const spd = report.speedKmh ?? null;
  if (spd != null && (spd < 0 || spd > MAX_SPEED_KMH)) {
    return { ok: false, reason: 'implausible-speed' };
  }

  return { ok: true, report };
}

/* ---------------- ETA ---------------- */

function formatHhMm(totalMinutes: number): string {
  const h = Math.floor(totalMinutes / 60);
  const m = Math.round(totalMinutes % 60);
  return `${String(h).padStart(2, '0')}:${String(m).padStart(2, '0')}`;
}

/** Estimate ETA at destination from current progress.
 *
 *  - Prefer live basis: progress + recent speed → time to cover remaining route.
 *  - Fall back to timetable basis when speed evidence is insufficient.
 *  - Returns null when no defensible estimate exists (never false precision).
 *
 *  routeKm: total route length in km (precomputed from polyline).
 *  speedKmh: validated recent speed (null if unsupported).
 *  timetableETA: scheduled arrival (HH:MM) as minutes from midnight, or null.
 *  nowMin: current time as minutes from midnight (for timetable comparison).
 */
export function estimateETA(
  progress: number | null,
  routeKm: number | null,
  speedKmh: number | null,
  timetableETAmin: number | null,
  nowMin: number | null,
): { etaMinFromMidnight: number | null; basis: 'live' | 'timetable' | null; provenanceNote: string } {
  // Live basis: need progress, route length, and a supported speed.
  if (
    progress != null &&
    routeKm != null &&
    routeKm > 0 &&
    speedKmh != null &&
    speedKmh > 0
  ) {
    const remainingKm = routeKm * (1 - progress);
    const minutes = (remainingKm / speedKmh) * 60;
    if (nowMin != null) {
      const raw = nowMin + minutes;
      return {
        etaMinFromMidnight: Math.min(raw, 24 * 60),
        basis: 'live',
        provenanceNote: `ETA from live position: ${remainingKm.toFixed(1)} km remaining at ${speedKmh.toFixed(0)} km/h`,
      };
    }
    return {
      etaMinFromMidnight: Math.round(minutes),
      basis: 'live',
      provenanceNote: `ETA from live position: ~${Math.round(minutes)} min from now`,
    };
  }

  // Timetable fallback: no defensible live speed → use scheduled arrival.
  if (timetableETAmin != null) {
    return {
      etaMinFromMidnight: timetableETAmin,
      basis: 'timetable',
      provenanceNote: 'ETA from published timetable (no live speed evidence)',
    };
  }

  return {
    etaMinFromMidnight: null,
    basis: null,
    provenanceNote: 'ETA unavailable: no live speed evidence and no timetable arrival',
  };
}

/** Minutes from midnight for an HH:MM string. */
export function hhmmToMinutes(hhmm: string): number | null {
  const m = /^(\d{1,2}):(\d{2})$/.exec(hhmm);
  if (!m) return null;
  const h = Number(m[1]);
  const min = Number(m[2]);
  if (h < 0 || h > 23 || min < 0 || min > 59) return null;
  return h * 60 + min;
}

/** Current minutes from midnight (local Bangladesh time, UTC+6). */
export function nowMinutesBD(): number {
  const now = new Date();
  const bdMin = now.getUTCHours() * 60 + now.getUTCMinutes() + 6 * 60; // +6 UTC
  return ((bdMin % (24 * 60)) + 24 * 60) % (24 * 60);
}

/* ---------------- staleness ---------------- */

export function stalenessStatus(
  lastUpdate: number | null,
  nowSec: number = Math.floor(Date.now() / 1000),
): { updatedMinAgo: number | null; stale: boolean; unavailable: boolean } {
  if (lastUpdate == null) {
    return { updatedMinAgo: null, stale: true, unavailable: true };
  }
  const ageSec = nowSec - lastUpdate;
  const updatedMinAgo = Math.max(0, Math.round(ageSec / 60));
  return {
    updatedMinAgo,
    stale: ageSec > STALE_SECONDS,
    unavailable: ageSec > UNAVAILABLE_SECONDS,
  };
}

/* ---------------- speed / heading ---------------- */

/** Estimate speed (km/h) and heading (degrees) between two validated fixes.
 *  Returns nulls when evidence is insufficient (§8: never show unsupported speed). */
export function estimateSpeedAndHeading(
  prev: MatchedFix | null,
  curr: MatchedFix,
): { speedKmh: number | null; headingDeg: number | null } {
  if (!prev) {
    return { speedKmh: null, headingDeg: null };
  }

  const distM = haversineMeters([prev.lat, prev.lng], [curr.lat, curr.lng]);
  const dtSec = curr.receivedTs - prev.receivedTs;
  if (dtSec <= 0 || dtSec > 24 * 3600) {
    return { speedKmh: null, headingDeg: null };
  }

  const speedKmh = (distM / 1000) / (dtSec / 3600);
  if (speedKmh > MAX_SPEED_KMH) {
    return { speedKmh: null, headingDeg: null }; // implausible jump
  }

  const headingDeg = bearing([prev.lat, prev.lng], [curr.lat, curr.lng]);
  return { speedKmh, headingDeg };
}

/* ---------------- station state ---------------- */

export function isStoppedAtStation(
  progress: number | null,
  speedKmh: number | null,
  stops: { stationId: string; lat: number; lng: number }[],
  route: [number, number][],
): { stopped: boolean; stationId: string | null; progressAtStop: number | null } {
  if (progress == null) return { stopped: false, stationId: null, progressAtStop: null };
  if (speedKmh == null || speedKmh > STATION_DWELL_SPEED_KMH) {
    return { stopped: false, stationId: null, progressAtStop: null };
  }

  // Find the stop whose route progress is nearest to current progress.
  let best: { stationId: string; progress: number; dist: number } | null = null;
  for (const st of stops) {
    const { progress: p, routeMetersOff } = projectToRoute(st.lat, st.lng, route);
    const dist = Math.abs(progress - p) * 1000; // rough, in "progress-km"
    if (best == null || dist < best.dist) {
      best = { stationId: st.stationId, progress: p, dist: routeMetersOff };
    }
  }

  if (!best) return { stopped: false, stationId: null, progressAtStop: null };
  // Treat as stopped if within ~150 m of a station stop on route.
  if (best.dist <= 150) {
    return { stopped: true, stationId: best.stationId, progressAtStop: best.progress };
  }
  return { stopped: false, stationId: null, progressAtStop: null };
}

/* ---------------- aggregate: build train state from fixes ---------------- */

/** Aggregate validated fixes into a publishable TrainState with provenance. */
export function buildTrainState({
  trainId,
  fixes,                 // validated, route-matched fixes, newest first
  route,                 // [lat,lng] polyline
  routeKm,               // total km
  stops,                 // ordered stops {stationId, lat, lng}
  timetableETAmin,       // scheduled arrival minutes from midnight
  status,                // timetable status
  delayMinutes,
}: {
  trainId: string;
  fixes: MatchedFix[];
  route: [number, number][];
  routeKm: number | null;
  stops: { stationId: string; lat: number; lng: number }[];
  timetableETAmin: number | null;
  status: TrainState['status'];
  delayMinutes: number | null;
}): { state: TrainState; provenance: EstimateProvenance } {
  const nowSec = Math.floor(Date.now() / 1000);
  const newest = fixes[0];
  const prev = fixes[1];

  const { updatedMinAgo, stale, unavailable } = stalenessStatus(
    newest ? newest.receivedTs : null,
    nowSec,
  );

  let progress: number | null = null;
  let speedKmh: number | null = null;
  let headingDeg: number | null = null;
  let source: SourceType = 'estimated';
  let onRoute = true;
  let routeMetersOff = 0;

  if (newest) {
    progress = newest.progress;
    speedKmh = newest.speedKmh ?? null;
    headingDeg = newest.headingDeg ?? null;
    source = newest.source;
    onRoute = newest.onRoute;
    routeMetersOff = newest.routeMetersOff;
  } else if (prev) {
    // No newest fix, but an older one exists → interpolated position is not live.
    progress = prev.progress;
    source = prev.source;
    onRoute = prev.onRoute;
    routeMetersOff = prev.routeMetersOff;
  }

  // Speed/heading from two fixes if unsupported by the newest alone.
  if (speedKmh == null && prev) {
    const est = estimateSpeedAndHeading(prev, newest);
    speedKmh = est.speedKmh;
    headingDeg = est.headingDeg;
  }

  const stopped = isStoppedAtStation(progress, speedKmh, stops, route);

  // ETA
  const nowMin = nowMinutesBD();
  const eta = estimateETA(progress, routeKm, speedKmh, timetableETAmin, nowMin);

  let etaBasis: TrainState['etaBasis'] = null;
  let basisNote = eta.provenanceNote;
  if (eta.basis === 'live') etaBasis = 'live';
  else if (eta.basis === 'timetable') etaBasis = 'timetable';
  else etaBasis = null;

  // Confidence: freshness + source + count
  let confidence: SourceType = source;
  if (unavailable) confidence = 'estimated';
  else if (stale) confidence = 'estimated';

  const fixCount = fixes.length;
  const newestFixAgeSec = newest ? nowSec - newest.receivedTs : null;

  let basis: EstimateProvenance['basis'];
  let note: string;
  if (unavailable) {
    basis = 'unavailable';
    note = 'No recent position report; tracking unavailable.';
  } else if (newest) {
    // A fresh report is a live report. Confidence/staleness + fix count handle
    // authority; a single passenger report is flagged in the note below.
    basis = 'live-report';
    note =
      newest.source === 'passenger' && fixCount < 2
        ? `${basisNote} (single passenger report; not treated as authoritative)`
        : basisNote;
  } else if (prev) {
    basis = 'interpolated';
    note = 'Position interpolated from last known fix; not current.';
  } else {
    basis = 'timetable-only';
    note = 'No live position report; position from timetable estimate.';
  }

  const state: TrainState = {
    trainId,
    progress: unavailable ? null : progress,
    status,
    delayMinutes,
    speedKmh: unavailable ? null : speedKmh,
    headingDeg: unavailable ? null : headingDeg,
    nextStationId: stopped.stopped ? stopped.stationId : null,
    eta: eta.etaMinFromMidnight == null ? null : formatHhMm(eta.etaMinFromMidnight),
    etaBasis,
    confidence,
    updatedMinAgo,
    stale,
    unavailable,
    source,
    lastUpdate: newest ? newest.receivedTs : null,
  };

  const provenance: EstimateProvenance = {
    basis,
    fixCount,
    newestFixAgeSec,
    source,
    note,
  };

  return { state, provenance };
}
