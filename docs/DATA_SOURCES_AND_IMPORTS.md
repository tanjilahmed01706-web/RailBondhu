# Data Sources and Imports: RailBondhu

## Current Data State

All train and station data in the current build is **demo sample data**, clearly labelled "Demo data — not live" in the UI. No verified Bangladesh Railway API is connected.

## Reference Data from TrainKothai Research

During REA analysis of the TrainKothai XAPK (v1.6.5), the following data assets were extracted from the APK:

| Asset | File | Content |
|-------|------|---------|
| Stations | `assets/geo/stations_v1.json` | 80+ stations with id, code, en/bn names, lat/lng |
| Rail Lines | `assets/geo/rail_lines_v1.json` | 20+ routes with encoded polylines, ~3,234 km total |
| Districts | `assets/geo/districts.json` | Bangladesh ADM2 boundaries (geoBoundaries, CC BY 3.0 IGO) |
| Cell Towers | `assets/cell/cell_map.json` | Cell tower database for offline location fallback |
| Network | `assets/geo/passport_network.json` | Station coordinate map, network_km: 3234.0 |

**Status:** Reference data extracted but NOT imported into RailBondhu's Supabase database. Import requires data rights verification.

## Data Import Policy

Per the development prompt Section 9:

1. **Do not assume public availability means unrestricted reuse.** Confirm data rights and usage conditions before importing.
2. **Record provenance** for each dataset: source name, type, URL, import date, validity period, verification status, license, transformations.
3. **Never silently overwrite verified data** with lower-quality imports.
4. **Use database transactions** for multi-step updates.

## Planned Import Sources (Not Yet Verified)

| Source | Type | Status | Notes |
|--------|------|--------|-------|
| Bangladesh Railway official API | Timetable, positions | Unknown | Not yet contacted |
| TrainKothai reference data | Stations, routes | Extracted | Rights not verified |
| OpenStreetMap | Station coordinates | Unknown | Not yet evaluated |
| geoBoundaries BGD ADM2 | District boundaries | CC BY 3.0 IGO | Verified license |

## Import Workflow (Planned)

1. Create `data_import_runs` table to track imports
2. For each dataset: record source, import date, verification status
3. Import in a transaction with validation
4. Mark records with source and verification status
5. Keep import history for rollback

## Known Limitations

1. No import pipeline implemented yet
2. No data provenance tracking in the current schema
3. No verification status column on stations/trains
4. No scheduled import jobs
