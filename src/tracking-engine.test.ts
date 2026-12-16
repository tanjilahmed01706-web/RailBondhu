import { describe, it, expect } from 'vitest';
import { bearing } from './position';
import {
  validateReport,
  projectToRoute,
  estimateETA,
  hhmmToMinutes,
  nowMinutesBD,
  stalenessStatus,
  estimateSpeedAndHeading,
  buildTrainState,
  type MatchedFix,
  type SourceType,
} from './tracking-engine';

const route: [number, number][] = [
  [23.73518, 90.42605], // Dhaka
  [23.99825, 90.42078], // Joydebpur
  [24.27388, 89.93768], // Tangail
];

const stops = [
  { stationId: 'dhaka', lat: 23.73518, lng: 90.42605 },
  { stationId: 'joydebpur', lat: 23.99825, lng: 90.42078 },
  { stationId: 'tangail', lat: 24.27388, lng: 89.93768 },
];

describe('validateReport', () => {
  const base = {
    lat: 23.73518,
    lng: 90.42605,
    deviceTs: 100,
    receivedTs: 100,
  };

  it('accepts a valid report', () => {
    const r = validateReport(base);
    expect(r.ok).toBe(true);
    if (r.ok) expect(r.report.lat).toBe(23.73518);
  });

  it('rejects invalid coordinates', () => {
    expect(validateReport({ ...base, lat: 91 })).toMatchObject({
      ok: false,
      reason: 'invalid-coordinates',
    });
    expect(validateReport({ ...base, lat: null as unknown as number })).toMatchObject({
      ok: false,
      reason: 'invalid-coordinates',
    });
    expect(validateReport({ ...base, lng: NaN as unknown as number })).toMatchObject({
      ok: false,
      reason: 'invalid-coordinates',
    });
  });

  it('rejects out-of-order timestamps', () => {
    expect(validateReport({ ...base, deviceTs: 200, receivedTs: 100 })).toMatchObject({
      ok: false,
      reason: 'out-of-order-timestamps',
    });
  });

  it('rejects implausible speed', () => {
    expect(validateReport({ ...base, speedKmh: 250 })).toMatchObject({
      ok: false,
      reason: 'implausible-speed',
    });
    expect(validateReport({ ...base, speedKmh: -5 })).toMatchObject({
      ok: false,
      reason: 'implausible-speed',
    });
  });

  it('rejects poor GPS accuracy', () => {
    expect(validateReport({ ...base, accuracyMeters: 900 })).toMatchObject({
      ok: false,
      reason: 'poor-gps-accuracy',
    });
    expect(validateReport({ ...base, accuracyMeters: 1 })).toMatchObject({
      ok: false,
      reason: 'poor-gps-accuracy',
    });
  });
});

describe('projectToRoute', () => {
  it('matches a point on the route with progress ~0', () => {
    const r = projectToRoute(23.73518, 90.42605, route);
    expect(r.onRoute).toBe(true);
    expect(r.progress).toBeCloseTo(0, 2);
    expect(r.routeMetersOff).toBeLessThan(10);
  });

  it('matches midpoint with progress ~0.25 (midpoint of first of 2 segments)', () => {
    // midpoint between Dhaka and Joydebpur: segment 0 of 2 → progress ~0.25
    const r = projectToRoute(23.8667, 90.4234, route);
    expect(r.onRoute).toBe(true);
    expect(r.progress).toBeGreaterThan(0.2);
    expect(r.progress).toBeLessThan(0.3);
  });

  it('flags a far-off-route point as not on route', () => {
    const r = projectToRoute(25.0, 90.0, route); // far north
    expect(r.onRoute).toBe(false);
    expect(r.routeMetersOff).toBeGreaterThan(300);
  });

  it('handles a short route gracefully', () => {
    const r = projectToRoute(23.73518, 90.42605, [[0, 0]]);
    expect(r.onRoute).toBe(true);
    expect(r.progress).toBe(0);
  });
});

describe('estimateETA', () => {
  it('computes live ETA from progress + speed', () => {
    const r = estimateETA(
      0.5, // halfway
      321, // route km
      60, // km/h
      null,
      420, // 07:00
    );
    expect(r.basis).toBe('live');
    // remaining 160.5 km at 60 km/h = 160.5 min → 420+160.5 = 580.5 → 580/581
    expect(r.etaMinFromMidnight).toBeGreaterThan(500);
    expect(r.provenanceNote).toContain('live position');
  });

  it('falls back to timetable when no speed evidence', () => {
    const r = estimateETA(0.5, 321, null, 480, 420); // timetable 08:00
    expect(r.basis).toBe('timetable');
    expect(r.etaMinFromMidnight).toBe(480);
  });

  it('returns null when no evidence at all', () => {
    const r = estimateETA(null, null, null, null, null);
    expect(r.basis).toBeNull();
    expect(r.etaMinFromMidnight).toBeNull();
  });
});

describe('hhmmToMinutes', () => {
  it('parses HH:MM', () => {
    expect(hhmmToMinutes('07:00')).toBe(420);
    expect(hhmmToMinutes('23:59')).toBe(23 * 60 + 59);
    expect(hhmmToMinutes('00:00')).toBe(0);
    expect(hhmmToMinutes('bogus')).toBeNull();
    expect(hhmmToMinutes('25:00')).toBeNull();
  });
});

describe('nowMinutesBD', () => {
  it('returns a valid 0..1439 minute value', () => {
    const m = nowMinutesBD();
    expect(m).toBeGreaterThanOrEqual(0);
    expect(m).toBeLessThan(24 * 60);
  });
});

describe('stalenessStatus', () => {
  const now = Math.floor(Date.now() / 1000);

  it('null lastUpdate → stale + unavailable', () => {
    const s = stalenessStatus(null, now);
    expect(s.updatedMinAgo).toBeNull();
    expect(s.stale).toBe(true);
    expect(s.unavailable).toBe(true);
  });

  it('recent update → not stale', () => {
    const s = stalenessStatus(now - 60, now); // 1 min ago
    expect(s.updatedMinAgo).toBe(1);
    expect(s.stale).toBe(false);
    expect(s.unavailable).toBe(false);
  });

  it('12 min ago → stale but available', () => {
    const s = stalenessStatus(now - 12 * 60, now);
    expect(s.stale).toBe(true);
    expect(s.unavailable).toBe(false);
  });

  it('35 min ago → unavailable', () => {
    const s = stalenessStatus(now - 35 * 60, now);
    expect(s.unavailable).toBe(true);
    expect(s.stale).toBe(true);
  });
});

describe('estimateSpeedAndHeading', () => {
  it('returns nulls with only one fix', () => {
    const curr: MatchedFix = {
      lat: 23.8, lng: 90.4, progress: 0.2, speedKmh: null, headingDeg: null,
      accuracyMeters: 10, source: 'operator', deviceTs: 100, receivedTs: 100,
      onRoute: true, routeMetersOff: 10,
    };
    const r = estimateSpeedAndHeading(null, curr);
    expect(r.speedKmh).toBeNull();
    expect(r.headingDeg).toBeNull();
  });

  it('computes speed and heading between two fixes', () => {
    const prev: MatchedFix = {
      lat: 23.73518, lng: 90.42605, progress: 0, speedKmh: null, headingDeg: null,
      accuracyMeters: 10, source: 'operator', deviceTs: 100, receivedTs: 100,
      onRoute: true, routeMetersOff: 10,
    };
    // ~1.1 km north over ~60 s → ~66 km/h
    const curr: MatchedFix = {
      lat: 23.745, lng: 90.42605, progress: 0.05, speedKmh: null, headingDeg: null,
      accuracyMeters: 10, source: 'operator', deviceTs: 160, receivedTs: 160,
      onRoute: true, routeMetersOff: 10,
    };
    const r = estimateSpeedAndHeading(prev, curr);
    expect(r.speedKmh).toBeGreaterThan(50);
    expect(r.speedKmh).toBeLessThan(100);
    expect(r.headingDeg).toBeGreaterThanOrEqual(0);
    expect(r.headingDeg).toBeLessThan(20); // ~north
  });
});

describe('buildTrainState', () => {
  const makeFix = (overrides: Partial<MatchedFix>): MatchedFix => ({
    lat: 23.8, lng: 90.4, progress: 0.3, speedKmh: 60, headingDeg: 5,
    accuracyMeters: 10, source: 'operator', deviceTs: 100, receivedTs: 100,
    onRoute: true, routeMetersOff: 10,
    ...overrides,
  });

  it('publishes live state with recent operator fix', () => {
    const now = Math.floor(Date.now() / 1000);
    const fix = makeFix({ receivedTs: now, deviceTs: now - 5 });
    const { state, provenance } = buildTrainState({
      trainId: 't1',
      fixes: [fix],
      route,
      routeKm: 321,
      stops,
      timetableETAmin: 480,
      status: 'ontime',
      delayMinutes: 0,
    });
    expect(state.unavailable).toBe(false);
    expect(state.stale).toBe(false);
    expect(state.progress).toBe(0.3);
    expect(state.speedKmh).toBe(60);
    expect(state.confidence).toBe('operator');
    expect(provenance.basis).toBe('live-report');
  });

  it('marks unavailable when no recent fix', () => {
    const now = Math.floor(Date.now() / 1000);
    const oldFix = makeFix({ receivedTs: now - 40 * 60 }); // 40 min ago
    const { state } = buildTrainState({
      trainId: 't1',
      fixes: [oldFix],
      route,
      routeKm: 321,
      stops,
      timetableETAmin: 480,
      status: 'ontime',
      delayMinutes: 0,
    });
    expect(state.unavailable).toBe(true);
    expect(state.progress).toBeNull();
    expect(state.speedKmh).toBeNull();
  });

  it('derives ETA from timetable when no live speed', () => {
    const now = Math.floor(Date.now() / 1000);
    const fix = makeFix({ receivedTs: now, speedKmh: null });
    const { state } = buildTrainState({
      trainId: 't1',
      fixes: [fix],
      route,
      routeKm: 321,
      stops,
      timetableETAmin: 480,
      status: 'ontime',
      delayMinutes: 0,
    });
    expect(state.etaBasis).toBe('timetable');
    expect(state.eta).toBe('08:00');
  });
});
