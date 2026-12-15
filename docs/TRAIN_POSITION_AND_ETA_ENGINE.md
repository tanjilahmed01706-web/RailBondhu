# Train Position and ETA Engine: RailBondhu

## Status

**Partially implemented.** Live position data model exists in Supabase (`live_positions` table), but the ETA calculation engine is not yet implemented.

## Calculation Pipeline (Planned)

1. **Resolve journey** — match train to its route sequence and current service day
2. **Validate reports** — apply validation rules from CROWDSOURCED_TRACKING_DESIGN.md
3. **Match to route** — snap accepted reports to the nearest point on the train's route geometry
4. **Estimate progress** — calculate percentage of route completed
5. **Estimate direction and speed** — only when evidence supports it (multiple validated reports)
6. **Calculate ETA** — using route distance, timetable context, recent observations, and uncertainty
7. **Mark stale/conflicting** — flag data exceeding staleness thresholds
8. **Publish state** — update train state for authorized clients
9. **Preserve provenance** — record how each estimate was produced

## Safeguards

- No false precision — round ETA to nearest 5 minutes
- No ETA from a single noisy GPS point
- No stale positions shown as live — define staleness threshold (e.g., 5 minutes)
- Handle trains stopped at stations
- Handle long signal delays
- Handle route deviations and missing geometry
- Separate scheduled time, estimated time, and observed time

## Staleness Thresholds (Proposed)

| State | Threshold | Description |
|-------|-----------|-------------|
| Live | < 2 minutes | Recent validated report |
| Estimated | 2–5 minutes | Recent report with interpolation |
| Stale | 5–15 minutes | Old report, position uncertain |
| Unavailable | > 15 minutes | No recent data |

## Known Limitations

1. ETA calculation engine not implemented
2. No route-matching algorithm
3. No confidence calculation
4. No staleness tracking in UI
5. No provenance tracking for estimates
