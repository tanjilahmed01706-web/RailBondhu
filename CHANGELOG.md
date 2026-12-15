# Changelog: RailBondhu

## v1.0.0 (Current)

### Added
- 10 passenger screens (Splash, Onboarding, Home, Search, Train Details, Station, Live Map, Saved, Settings, Admin)
- Supabase backend integration (stations, trains, train_stops, live_positions, saved_journeys, admin_audit_log)
- Row Level Security (RLS) on all tables
- Bilingual UI (English / Bengali)
- Light and dark themes
- Leaflet map with train tracking
- Demo data with clear "Demo data — not live" labels
- Admin dashboard with stations/trains/live/audit tabs
- `track_admin_action` RPC for audit logging

### Changed
- Replaced simulated `fetchTrains`/`fetchStationTrains` with Supabase queries (with demo fallback)
- Fixed migration: `uuid_generate_v4()` → `gen_random_uuid()` (pgcrypto)
- Added `vite-env.d.ts` for `import.meta.env` TypeScript support
- Added `admin` to Screen type and navigation

### Fixed
- Build passes (`npm run build` succeeds)
- Supabase migration pushed to remote project `wphpwrmonefzixozpppq`

## Unreleased

- Supabase Auth integration
- Admin authentication gate
- Real-time subscriptions for live positions
- PostGIS extension
- CRUD operations in admin dashboard
- E2E tests
- CI/CD pipeline
