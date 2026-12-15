# Architecture Decision Record: RailBondhu

## Platform Decision

The existing repository uses **React 18 + TypeScript + Vite 6** for the frontend, not Flutter as suggested in the development prompt defaults. This decision was made because:

1. A working React/Vite codebase already existed in the repository
2. The 10-screen visual reference board was already implemented in React
3. Rewriting to Flutter would discard implemented, tested UI

The frontend is a web-first, mobile-responsive single-page application. It can be wrapped in a WebView or PWA container for Android distribution if needed.

## Backend Decision

**Supabase (PostgreSQL 17)** was selected as the backend because:

1. Already provisioned: project `wphpwrmonefzixozpppq` in region `ap-south-1` (Mumbai, close to Bangladesh users)
2. Provides PostgreSQL, Realtime, RLS, and auth out of the box
3. Anon key already configured in `.env`
4. Migration `001_initial_schema.sql` written and pushed to remote

## Database

PostgreSQL 17 via Supabase. PostGIS is NOT currently enabled (the schema uses `lat`/`lng` double precision columns instead of PostGIS geometry types). This is a documented limitation — PostGIS should be added when spatial queries (route matching, nearest station) become performance-critical.

Tables:
- `stations`, `trains`, `train_stops`, `live_positions`, `saved_journeys`, `admin_audit_log`
- View: `trains_with_stops`
- Function: `track_admin_action`

## Real-Time Strategy

Supabase Realtime is available but not yet wired into the frontend. Currently, live positions are fetched via polling-like Supabase queries on page load. Realtime channels should be added for live position updates (Stage 7).

## Authentication

Supabase Auth is configured but not yet integrated into the UI. The app currently uses a guest user model with localStorage persistence. Auth integration is needed for `saved_journeys` (which references `auth.users`) and admin access control.

## Deployment

The Vite build outputs to `dist/`. Can be deployed to any static host (Vercel, Netlify, Supabase Hosting, etc.). No containerization is currently used.

## Known Limitations

1. No PostGIS extension — spatial queries use lat/lng columns
2. No Supabase Realtime subscription for live positions
3. No Supabase Auth integration in UI
4. No admin authentication gate on the admin route
5. No CI/CD pipeline configured
