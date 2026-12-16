import { describe, it, expect } from 'vitest';
import { bnNum, fmtDate, toISODate } from './data';
import type { Lang } from './data';

describe('bnNum (Bengali numeral conversion)', () => {
  const cases: [string | number, Lang, string][] = [
    ['123', 'en', '123'],
    ['0', 'en', '0'],
    ['123', 'bn', '১২৩'],
    ['0', 'bn', '০'],
    ['৫মিন', 'bn', '৫মিন'],
    ['07:00 AM', 'bn', '০৭:০০ AM'],
  ];

  it.each(cases)('converts %s (lang=%s) to %s', (input, lang, expected) => {
    expect(bnNum(input, lang)).toBe(expected);
  });
});

describe('fmtDate', () => {
  it('renders Bangla locale with Bengali digits for bn', () => {
    const d = new Date(2026, 0, 15);
    const out = fmtDate(d, 'bn');
    expect(out).toContain('জানু');
    expect(out).toMatch(/১৫/);
  });

  it('renders English locale for en', () => {
    const d = new Date(2026, 0, 15);
    const out = fmtDate(d, 'en');
    expect(out).toContain('Jan');
  });
});

describe('toISODate', () => {
  it('returns YYYY-MM-DD in local time', () => {
    const d = new Date(2026, 11, 16);
    expect(toISODate(d)).toBe('2026-12-16');
  });
});
