import { describe, it, expect } from 'vitest';
import { pointAt, bearing, smoothRoute } from './position';

describe('pointAt (route interpolation)', () => {
  const route: [number, number][] = [
    [0, 0],
    [10, 0],
    [20, 0],
  ];

  it('returns first point at frac 0', () => {
    expect(pointAt(route, 0)).toEqual([0, 0]);
  });

  it('returns last point at frac 1', () => {
    expect(pointAt(route, 1)).toEqual([20, 0]);
  });

  it('interpolates mid-segment', () => {
    expect(pointAt(route, 0.5)).toEqual([10, 0]);
  });

  it('clamps below 0 and above 1', () => {
    expect(pointAt(route, -1)).toEqual([0, 0]);
    expect(pointAt(route, 2)).toEqual([20, 0]);
  });

  it('falls back to Dhaka for empty route', () => {
    expect(pointAt([], 0.5)).toEqual([23.73518, 90.42605]);
  });
});

describe('bearing', () => {
  it('north is 0 degrees', () => {
    expect(bearing([0, 0], [1, 0])).toBeCloseTo(0, 1);
  });

  it('east is 90 degrees', () => {
    expect(bearing([0, 0], [0, 1])).toBeCloseTo(90, 1);
  });

  it('south is 180 degrees', () => {
    expect(bearing([0, 0], [-1, 0])).toBeCloseTo(180, 1);
  });

  it('west is 270 degrees', () => {
    expect(bearing([0, 0], [0, -1])).toBeCloseTo(270, 1);
  });
});

describe('smoothRoute', () => {
  it('returns input unchanged for < 3 points', () => {
    const pts: [number, number][] = [
      [0, 0],
      [10, 0],
    ];
    expect(smoothRoute(pts)).toEqual(pts);
  });

  it('produces a smooth curve including endpoints', () => {
    const pts: [number, number][] = [
      [0, 0],
      [10, 0],
      [10, 10],
      [0, 10],
    ];
    const out = smoothRoute(pts);
    expect(out[0]).toEqual([0, 0]);
    expect(out[out.length - 1]).toEqual([0, 10]);
    expect(out.length).toBeGreaterThan(4);
  });
});
