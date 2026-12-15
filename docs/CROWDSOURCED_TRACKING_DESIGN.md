# Crowdsourced Tracking Design: RailBondhu

## Status

**Not implemented.** This document describes the planned design for voluntary passenger-powered GPS tracking.

## Consent Model

1. **Explicit opt-in** — passengers must explicitly start sharing for a specific journey or session
2. **Clear explanation** — what data is collected, why, when, and for how long
3. **Persistent sharing state** — visible indicator while tracking is active
4. **Immediate stop** — passenger can stop sharing at any time
5. **No background collection** — foreground location only unless an approved feature requires background
6. **Not a condition** — tracking consent is not required for unrelated app functionality

## GPS Report Structure

| Field | Type | Description |
|-------|------|-------------|
| report_id | uuid | Primary key |
| train_id | uuid | FK → trains (nullable, when known) |
| session_id | uuid | Pseudonymous session identifier |
| latitude | double precision | WGS84 latitude |
| longitude | double precision | WGS84 longitude |
| accuracy_m | double precision | GPS accuracy in meters |
| speed_kmh | double precision | Speed when available |
| bearing_deg | double precision | Direction when available |
| device_timestamp | timestamptz | Device-reported time |
| server_timestamp | timestamptz | Server-received time |
| source_type | text | passenger / operator / demo |
| validation_status | text | pending / validated / rejected |

## Server-Side Validation

Reports are validated for:

- Invalid coordinates (outside Bangladesh bounds)
- Impossible or implausible speed (>200 km/h for trains)
- Poor GPS accuracy (>100m)
- Out-of-order timestamps
- Duplicate reports
- Route inconsistency (report not near train's known route)
- Sudden unexplained jumps
- Expired sessions
- Repeated suspicious submissions

## Confidence Calculation

Combines reports considering:
- Recency (newer = higher confidence)
- Accuracy (better GPS accuracy = higher confidence)
- Route consistency (report matches expected route)
- Independent contributors (multiple reporters = higher confidence)

A single passenger report is **not** treated as authoritative.

## Anti-Abuse

- Rate-limit report submissions
- Detect automated or suspicious reports
- No public leaderboards exposing passenger movement
- No publication of individual GPS trails
- Documented retention policy
- Session deletion and privacy controls

## Data Retention

- GPS reports: retain for 30 days, then aggregate or delete
- Sessions: expire after journey completion + 24 hours
- Audit logs: retain for 90 days

## Known Limitations

1. Not implemented in current build
2. No GPS report submission endpoint
3. No session management
4. No validation pipeline
5. No confidence calculation
