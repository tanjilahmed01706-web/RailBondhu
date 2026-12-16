# RailBondhu Flutter Stabilization Design

## Intent

Make the existing Flutter app compile, start predictably, navigate correctly, expose typed failures instead of crashing, and use its Supabase repositories for the core train/station/saved/live-tracking flows. Preserve the user's current uncommitted work and existing visual design.

## Goals

- Eliminate current analyzer errors and unsafe async/UI behavior.
- Move Supabase configuration to compile-time environment values and make startup failure visible.
- Use one GoRouter navigation mechanism and one shell bottom navigator.
- Replace forced result casts, swallowed failures, demo-only search, and disconnected tracking routes.
- Connect saved journeys and live positions to their existing repositories, with signed-in/empty/error states.
- Repair confirmed schema/RLS defects through additive SQL migrations.
- Add focused regression tests, then run format, analysis, the full test suite, and an available build check.

## Non-goals

- A visual redesign or broad architectural rewrite.
- Production signing, store release, admin moderation implementation, or a notification backend.
- Claiming live Supabase connectivity without a valid project anon key and network access.
- Discarding or rewriting unrelated user changes.

## Constraints

- Flutter 3.52.0-0.1.pre and Dart 3.15.0-256.0.dev are installed.
- The project uses Riverpod 2.6, GoRouter 14, Supabase Flutter, and handwritten localizations; retain these project facts.
- The current working tree is already modified. Make focused edits and never reset it.
- No secrets in source. Supabase values come from `--dart-define` / `--dart-define-from-file`.
- Recoverable repository operations continue to return `Result<T, Failure>`.

## Approaches

1. **Compile-only cleanup:** fastest, but leaves the primary product flows simulated and does not meet the request.
2. **Staged stabilization and core integration (selected):** repair build/startup/navigation first, then connect core repositories and add migrations/tests. This produces independently verifiable improvements without a risky wholesale rewrite.
3. **Full product completion in one pass:** auth, admin, notifications, release, and all screens together would be too broad to verify safely and includes work requiring credentials and product decisions.

## Implementation decisions

- Add a small immutable Supabase configuration value and a bootstrap result; render a configuration error rather than silently continuing after failed initialization.
- Keep repository interfaces, but make realtime refreshes sequential and cancellation-safe.
- Use `context.go`/`context.push` for actual navigation; remove duplicated per-screen bottom navigation from shell branches.
- Represent screen loading/error/data explicitly and guard `setState`/context use after awaits.
- Reuse the pure GPS validator and fix the recursive app-settings method.
- Keep demo content out of live search, saved journeys, and live-position presentation.
- Supply a new non-destructive migration for existing databases while correcting fresh-install schema definitions.

## Verification and remaining external checks

Automated checks cover compilation, pure logic, failure states, and available builds. Live authentication, RLS behavior, realtime updates, GPS platform channels, and tile networking require valid Supabase configuration, applied migrations, and a device/emulator; these are reported separately rather than claimed as verified.
