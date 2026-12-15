# Screen Specifications: RailBondhu

## Screen 01 — Splash / Launch

**Layout zones:** Full-screen deep navy background, centered logo + Bengali name + English name + tagline, loading indicator at bottom.

**Typography:** Brand name 34px font-weight 800, Bengali name 26px font-weight 700 (teal), tagline 14px font-weight 500.

**Components:** Logo, loadbar progress indicator.

**Data fields:** None (static branding).

**Interactions:** Auto-routes to onboarding (first launch) or home after 1600ms.

**States:** Loading (startup), error (recoverable if startup data fails).

**Acceptance criteria:** Routes correctly on first launch vs. return; no indefinite blocking.

## Screen 02 — Onboarding

**Layout zones:** 3 pages with illustration, heading, body text, page dots, primary/secondary actions.

**Typography:** Headings 25px font-weight 800, body 15px.

**Components:** Illustrations (train, map, bell), page dots, primary button, skip link.

**Data fields:** None.

**Interactions:** Page navigation, skip, get started.

**States:** Page 1/2/3, completed.

**Acceptance criteria:** Skippable, revisitable from settings, fully localized.

## Screen 03 — Home / Journey Dashboard

**Layout zones:** App bar, hero greeting, search card, journey planner (SearchCard), quick actions grid, popular routes, live/popular trains.

**Typography:** Greeting 21px font-weight 800, section titles 16px font-weight 800.

**Components:** AppBar, SearchCard, TrainCard, StatusChip, DemoTag, SkeletonCards, ErrorState, NoResults.

**Data fields:** Greeting, query, trains list, popular routes, live status.

**Interactions:** Search, quick action taps, route chip taps, train card taps.

**States:** Loading, error, offline, empty, demo data.

**Acceptance criteria:** Search opens SearchScreen; quick actions navigate correctly; demo data labelled.

## Screen 04 — Live Train Tracking Map

**Layout zones:** Leaflet map (majority), top overlay with train identity, bottom sheet with live status, map controls (recenter, zoom).

**Typography:** Train name 19px font-weight 800, status 13px, metadata 12.5px.

**Components:** LiveMap, train marker, bottom sheet, StatusChip, DemoTag.

**Data fields:** Train name/number, origin/destination, status, next station, ETA, speed, last updated, confidence.

**Interactions:** Marker tap → bottom sheet, recenter, zoom, sheet expand/collapse.

**States:** Live report, estimated, timetable-only, stale, unavailable, offline, permission-limited.

**Acceptance criteria:** Marker animates only between valid updates; stale data not shown as live; OSM attribution visible.

## Screen 05 — Train Details

**Layout zones:** App bar, header card (name, number, category, status), meta grid, track/save button, tabs (schedule/route/about).

**Typography:** Train name 19px font-weight 800, meta labels 12px, values 14px font-weight 700.

**Components:** StatusChip, DemoTag, TrainArt, timeline (tl-row, tl-dot).

**Data fields:** Train number, name (en/bn), category, route, direction, operating days, last updated, stops with times/platforms.

**Interactions:** Station stop tap → StationScreen, track live → LiveMap, save → toggle saved state.

**States:** Live available / unavailable, saved / unsaved.

**Acceptance criteria:** Scheduled/estimated/observed values visually distinct; missing values labelled honestly.

## Screen 06 — Station Information

**Layout zones:** App bar, hero (name, code, district, coordinates), tabs (arrivals/departures/info), train list.

**Typography:** Station name 20px font-weight 800, code chip, metadata 12.5px.

**Components:** StatusChip, DemoTag, TrainCard (compact), EmptyState, ErrorState.

**Data fields:** Station name (en/bn), code, district, lat/lng, serving trains with times.

**Interactions:** Train tap → TrainDetailsScreen, map action → LiveMap.

**States:** Loading, error, empty (no trains), info tab.

**Acceptance criteria:** Scheduled vs estimated times distinguished; empty state helpful.

## Screen 07 — Search and Filters

**Layout zones:** App bar with back, SearchCard, search input, filter chips, results list.

**Typography:** Section title 16px font-weight 800, results count 13px.

**Components:** SearchCard, TrainCard, StatusChip, DemoTag, SkeletonCards, ErrorState, EmptyState.

**Data fields:** Search query, category filter, results list, recent searches.

**Interactions:** Search, filter selection, result tap, clear query.

**States:** Loading, error, empty, no match.

**Acceptance criteria:** Bangla/English search, debounced queries, filter state preserved on back.

## Screen 08 — Settings

**Layout zones:** App bar, profile card, settings rows, modal sheets (language, theme, location, privacy, help, about).

**Typography:** Section labels 15px font-weight 700, values 12.5px.

**Components:** Settings rows, switches, modal sheets, DemoTag.

**Data fields:** Language, theme mode, notifications, location state.

**Interactions:** Row taps open sheets, toggle switches, language/theme changes apply app-wide.

**States:** Location granted/denied/prompt, notifications on/off.

**Acceptance criteria:** Language updates entire app; theme updates all screens; location state visible.

## Screen 09 — Saved Journeys

**Layout zones:** App bar, tabs (trains/recent), saved train list with alert toggle, recent searches list, clear all confirmation.

**Typography:** Section titles 16px font-weight 800, train names 14.5px font-weight 700.

**Components:** TrainCard, switch, modal, EmptyState.

**Data fields:** Saved trains, alert states, recent searches with dates.

**Interactions:** Toggle save, toggle alert, clear all (with confirmation), recent search tap.

**States:** Empty (no saved), confirmation dialog.

**Acceptance criteria:** Persist across sessions; remove updates UI; undo where practical.

## Screen 10 — Admin Dashboard

**Layout zones:** App bar with back, tab navigation (stations/trains/live/audit), data tables.

**Typography:** Section titles 16px font-weight 800, row values 12.5px.

**Components:** StatusChip, chips, data rows.

**Data fields:** Stations, trains, live positions, audit log entries.

**Interactions:** Tab switching, row viewing.

**States:** Loading, empty per tab.

**Acceptance criteria:** Read-only view of all core data; audit log shows admin actions.

## Navigation Paths

- Splash → Onboarding (first launch) → Home
- Home → Search → Train Details → Live Tracking Map
- Home → Search → Station Details → Train Details
- Home → Saved Journeys → Train Details
- Train Details → Save → Saved Journeys
- Settings → Language / Theme / Notifications / Privacy
- Live Tracking Map → Station Details (station marker)

## Screen Inventory

| Screen | Route | Component | Backend Dependency | Test |
|--------|-------|-----------|-------------------|------|
| Splash | splash | SplashScreen | None | Manual |
| Onboarding | onboarding | OnboardingScreen | None | Manual |
| Home | home | HomeScreen | Supabase (trains_with_stops) | Manual |
| Search | search | SearchScreen | Supabase (trains_with_stops) | Manual |
| Train Details | details | TrainDetailsScreen | Supabase (trains_with_stops) | Manual |
| Station | station | StationScreen | Supabase (trains_with_stops) | Manual |
| Live Map | map | LiveMapScreen | Supabase (live_positions) | Manual |
| Saved | saved | SavedScreen | localStorage (demo) | Manual |
| Settings | settings | SettingsScreen | None | Manual |
| Admin | admin | AdminDashboardScreen | Supabase (all tables) | Manual |
