# Product Requirements: RailBondhu (রেলবন্ধু)

## Overview
RailBondhu is a Bangladesh railway companion app providing station information, train schedules, live tracking, and journey management. Built with React 18 + Vite + TypeScript, Leaflet maps, and Supabase backend.

## Target Users
- Bangladesh railway passengers
- Daily commuters on intercity routes
- Travelers planning train journeys across Bangladesh

## Core Requirements

### FR-01: Station Directory
- Display list of Bangladesh Railway stations
- Each station: English name, Bengali name, station code, district, coordinates
- Search stations by name (en/bn) or code

### FR-02: Train Search
- Search trains by origin station, destination station, date
- Filter by category (Intercity, Express, Mail, Local)
- Filter by status (ontime, delayed, early, unknown)
- Sort by departure time, arrival time, duration

### FR-03: Train Details
- Full train information: number, name (en/bn), category, origin, destination
- Departure/arrival times, duration, operating days
- Intermediate stops with arrival/departure times and platform numbers
- Live position: speed, next station, ETA, confidence level, last updated

### FR-04: Live Map
- Leaflet map of Bangladesh with rail network
- Train markers with heading rotation
- Click marker → bottom sheet with live status
- Recenter on user location
- Zoom controls
- Stale/offline state indicators

### FR-05: Saved Journeys
- Save favorite trains/journeys
- View saved journeys list
- Toggle alerts for saved journeys
- Delete saved journeys

### FR-06: Settings
- Theme: system / light / dark
- Language: English / Bengali
- Notification preferences

### FR-07: i18n (English/Bengali)
- All UI strings in English and Bengali
- Station names in both languages
- Train names in both languages
- Date/time formatting per locale

### FR-08: Admin Dashboard (Stage 4)
- View all stations, trains, train stops, live positions
- CRUD operations on stations and trains
- Update train status and delay minutes
- View admin audit log
- RLS-protected admin actions

## Non-Functional Requirements

### NFR-01: Performance
- App loads in < 3 seconds on 3G
- Map renders < 100 train markers smoothly
- Search results in < 500ms

### NFR-02: Reliability
- Graceful degradation when live data unavailable
- "Demo data — not live" labels on simulated data
- Offline mode with cached station/train data

### NFR-03: Accessibility
- WCAG 2.1 AA contrast ratios
- Touch targets ≥ 44px
- Screen reader support

### NFR-04: Security
- RLS policies on all tables
- Admin actions require `auth.jwt() ->> 'role' = 'admin'`
- Saved journeys scoped to authenticated user

### NFR-05: Data Integrity
- `gen_random_uuid()` for all UUID primary keys (pgcrypto)
- Foreign key constraints on all relationships
- Unique constraints on station codes and train numbers

## Success Metrics
- Station data: 80+ stations imported from reference research
- Rail lines: 20+ routes with polyline geometries
- Train data: 12+ trains with live status simulation
- Build: `npm run build` passes without errors
- Supabase: Migration pushed and RLS verified

## Out of Scope (v1)
- Push notifications (in-app alerts only)
- Ticket booking
- Payment integration
- User profiles beyond saved journeys
- Offline maps (online Leaflet tiles only)