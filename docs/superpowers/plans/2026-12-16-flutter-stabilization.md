# RailBondhu Flutter Stabilization Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Make the existing app compile and reliably connect its core navigation, train/station discovery, saved journeys, live map, and tracking-session UI to the existing data layer.

**Architecture:** Preserve the current single-package Riverpod/GoRouter/Supabase structure. Fix startup and typed-result boundaries first, then replace demo-only core flows with repository-backed states and additive database repairs.

**Tech Stack:** Flutter 3.52, Dart 3.15, Riverpod 2.6, GoRouter 14, Supabase Flutter, flutter_test.

**Spec:** docs/superpowers/specs/2026-12-16-flutter-stabilization-design.md

## Global Constraints

- Preserve unrelated uncommitted changes; no reset or wholesale formatting of untouched files.
- No credentials in source; use `SUPABASE_URL` and `SUPABASE_ANON_KEY` compile-time definitions.
- Every recoverable repository/UI failure is represented, not force-cast or swallowed.
- Guard context/state after every await and dispose controllers/subscriptions.
- Do not claim live backend/device verification without valid configuration.

## Review Focus

- Missing/invalid Supabase configuration must produce a visible startup/configuration state, not a hung splash or later cast error.
- Backend `Err` and empty results must render stable UI rather than throw or remain on an infinite spinner.
- Navigating between shell tabs and detail routes must call GoRouter and show only one bottom navigator.
- Realtime cancellation must not emit after close or launch overlapping refreshes.
- GPS permission/app-settings and validation paths must not recurse or diverge between implementations.

### Task 1: Safe configuration and startup

**Files:** `mobile/railbondhu/lib/src/data/supabase_client.dart`, `mobile/railbondhu/lib/main.dart`, `mobile/railbondhu/test/supabase_config_test.dart`
**Interfaces:** Produces `SupabaseConfig.fromEnvironment`, `SupabaseConfig.isConfigured`, and a startup path that awaits initialization before `runApp`.

- [ ] Add tests for absent/present compile-time configuration and placeholder rejection.
- [ ] Run the new test and confirm it fails before implementation.
- [ ] Implement environment-based configuration, fix localization imports, await initialization, and render an error screen on failure.
- [ ] Run the focused test and `flutter analyze` to confirm the compile error is gone.

### Task 2: Tracking validation and permission regression fixes

**Files:** `mobile/railbondhu/lib/src/tracking/gps_report_submission.dart`, `mobile/railbondhu/lib/src/tracking/location_permission.dart`, `mobile/railbondhu/lib/src/tracking/tracking_session.dart`, `mobile/railbondhu/test/tracking/gps_submission_test.dart`, `mobile/railbondhu/test/tracking/location_permission_test.dart`
**Interfaces:** GPS submission consumes the shared `validateReport`; permission calls the platform `openAppSettings` exactly once.

- [ ] Add failing tests for shared validation behavior, rate limiting, permission status/request handling, and the settings call.
- [ ] Remove duplicate validation, inject the submission clock, fix recursive settings invocation, and guard the tracking-screen snackbar after await.
- [ ] Run focused tracking tests and confirm they pass.

### Task 3: Navigation and route integration

**Files:** `mobile/railbondhu/lib/src/navigation/app_router.dart`, affected files under `mobile/railbondhu/lib/src/screens/`, `mobile/railbondhu/test/router_test.dart`
**Interfaces:** The tracking route renders `TrackingSessionScreen(trainId: id)`; shell branch navigation uses `StatefulNavigationShell.goBranch`; detail navigation uses GoRouter.

- [ ] Add router/widget regression tests for the real tracking route and single shell navigator.
- [ ] Replace placeholder tracking routing, replace state-only navigation calls with GoRouter calls, and remove duplicate branch-screen bottom bars.
- [ ] Run router/widget tests and analysis.

### Task 4: Typed data states and repository-backed discovery

**Files:** `mobile/railbondhu/lib/src/screens/home_screen.dart`, `mobile/railbondhu/lib/src/screens/search_screen.dart`, `mobile/railbondhu/lib/src/screens/train_details_screen.dart`, `mobile/railbondhu/lib/src/screens/station_screen.dart`, `mobile/railbondhu/test/repository_result_widgets_test.dart`
**Interfaces:** Screens consume `Result<T, Failure>` exhaustively and expose loading, error/retry, empty, and data states.

- [ ] Add failing widget tests using overridden repository providers for `Ok`, `Err`, and empty results.
- [ ] Remove the forced `Ok` cast and demo search data; implement query/category filtering and mounted-safe detail/station loading with retry.
- [ ] Run focused widget tests and analysis.

### Task 5: Saved journeys and live positions

**Files:** `mobile/railbondhu/lib/src/screens/saved_screen.dart`, `mobile/railbondhu/lib/src/screens/train_details_screen.dart`, `mobile/railbondhu/lib/src/screens/live_map_screen.dart`, `mobile/railbondhu/lib/src/data/repositories.dart`, related tests
**Interfaces:** Saved operations use `SavedJourneyRepository`; the live map consumes `LivePositionRepository` and handles no-position/error states without simulated movement.

- [ ] Add fake-repository tests for list/save/remove and live-position success/error/empty states.
- [ ] Connect saved UI to the current authenticated user with a signed-out fallback, connect save/remove actions, replace the map demo timer with realtime data, and make realtime refresh/cancellation sequential.
- [ ] Run focused tests and analysis.

### Task 6: Database contract repairs

**Files:** `supabase/migrations/001_initial_schema.sql`, `supabase/migrations/004_stability_and_rls_repairs.sql`, `docs/DEPLOYMENT_AND_OPERATIONS.md` if needed
**Interfaces:** Fresh and existing databases use available UUID generation, latest-live-position view rows, and non-public tracking-session metadata.

- [ ] Document the confirmed fresh-install and existing-database cases.
- [ ] Replace UUID defaults consistently and add an additive, non-destructive migration for existing installations and RLS/view corrections.
- [ ] Statically review SQL/app column and policy contracts; do not claim migration execution without a database connection.

### Task 7: Full verification

**Files:** all touched files

- [ ] Run `dart format` only on touched Dart files.
- [ ] Run `flutter analyze` and require zero issues.
- [ ] Run `flutter test --reporter expanded` and require all tests to pass.
- [ ] Run an available debug build or widget smoke check; record any unavailable platform/toolchain check.
- [ ] Report changed files, verification evidence, required Supabase environment/migration steps, and remaining device/backend checks.
