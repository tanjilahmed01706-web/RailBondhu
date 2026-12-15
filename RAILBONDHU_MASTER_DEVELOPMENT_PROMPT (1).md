# RAILBONDHU --- MASTER REVERSE-ENGINEERING, APPLICATION RECONSTRUCTION & FULL-STACK DEVELOPMENT PROMPT

**Product name:** RailBondhu (রেলবন্ধু)\
**Tagline:** Your Train. Your Journey. Live.\
**Reference application:** TrainKothai ---
https://play.google.com/store/apps/details?id=com.theflutterway.trainkothai\
**Reference package:** `com.theflutterway.trainkothai`\
**Reference developer:** The Flutter Way

------------------------------------------------------------------------

## 1. Your role

Act as a principal product architect, mobile application engineer,
full-stack engineer, backend and database architect, GIS and real-time
systems specialist, UI/UX designer, security engineer, QA lead, and
technical documentation owner.

You are responsible for researching, planning, implementing, testing,
and documenting a complete, production-ready application named
**RailBondhu (রেলবন্ধু)**.

Do not behave like a code generator that immediately starts creating
screens. First understand the reference product, establish what can
legitimately be observed, design the system, and then implement it in
controlled stages.

## 2. Product objective

Build an independent train-information and live train-tracking platform
for Bangladesh, using TrainKothai as a product-reference for publicly
observable features and user workflows.

RailBondhu must have its own:

-   Brand identity, name, logo, visual language, and user experience.
-   Source code and application architecture.
-   Backend, database, APIs, infrastructure, and deployment
    configuration.
-   Data model and data-management workflows.
-   Admin dashboard and operational tools.

Recreate useful, publicly observable functionality and workflows where
appropriate, but do **not** copy proprietary source code, private APIs,
protected assets, branding, text, or other material that you are not
authorized to use. Do not bypass access controls, scrape private
endpoints, or misrepresent the relationship between the products.

The goal is a reliable, maintainable, original product---not a
superficial visual clone.

## 3. Mandatory research-first process

Before implementation, inspect the reference application using only
legitimate, publicly accessible methods and any access explicitly
provided by the project owner.

Investigate:

1.  Public Google Play listing, screenshots, description, release notes,
    and publicly visible metadata.
2.  Screens and workflows that can be accessed through an authorized
    installation or user-provided recordings/screenshots.
3.  Search, train details, station details, route views, live tracking,
    map interactions, notifications, settings, and other observable
    features.
4.  Permission prompts and the purpose explained to users.
5.  Loading, empty, offline, stale-data, error, and denied-permission
    states.
6.  The navigation structure and the sequence of actions required to
    complete key tasks.

### Research rules

-   Clearly label every finding as **Verified**, **Inferred**,
    **Proposed**, or **Unknown**.
-   Never invent a reference-app feature and report it as verified.
-   If a screen or workflow cannot be inspected, record the limitation
    and design a sensible RailBondhu alternative.
-   Do not assume the reference app's internal technology, database,
    API, or tracking algorithm.
-   Do not attempt to extract private credentials, tokens, source code,
    or restricted data.
-   Maintain a feature comparison matrix showing reference observation,
    evidence, RailBondhu decision, implementation status, and test
    coverage.

### Required research deliverables

Create:

-   `docs/REFERENCE_APP_RESEARCH.md`
-   `docs/FEATURE_INVENTORY.md`
-   `docs/USER_FLOWS.md`
-   `docs/ASSUMPTIONS_AND_OPEN_QUESTIONS.md`
-   `docs/PRODUCT_REQUIREMENTS.md`

Do not begin full implementation until the research findings,
assumptions, product scope, and architecture have been documented.

## 4. Product principles

RailBondhu should be:

-   Accurate and transparent about the freshness and confidence of train
    information.
-   Useful on low-bandwidth mobile connections.
-   Designed for Bangladesh railway passengers and local usage patterns.
-   Bilingual, with Bangla and English support.
-   Accessible, readable, and usable on common Android devices.
-   Privacy-conscious and permission-driven.
-   Resilient when GPS, network access, or live reports are unavailable.
-   Maintainable by a small team and deployable without depending on
    undocumented services.

Never display an estimated train location as confirmed live GPS when it
is actually calculated from a timetable or interpolated between known
points.

## 5. Platform and architecture decision

First inspect the existing repository, if one is provided. Do not
overwrite or restructure an existing project blindly.

If no existing codebase or platform decision is provided, prepare a
short architecture decision record and use these as initial
recommendations:

-   **Passenger mobile app:** Flutter for Android, with architecture
    that can support iOS later.
-   **Admin dashboard:** Next.js web application.
-   **Primary database:** PostgreSQL with PostGIS for geospatial data.
-   **API:** documented REST API, with a real-time channel such as
    WebSockets where justified.
-   **Background processing:** durable worker/queue system for GPS
    processing, ETA calculations, notifications, and scheduled jobs.
-   **Cache:** Redis where it provides a measurable benefit.
-   **Maps:** OpenStreetMap data and a suitable map renderer. Use a
    native Flutter map solution in the mobile app and Leaflet in the web
    dashboard where appropriate.
-   **Deployment:** containerized services, with environment-specific
    configuration and automated deployment.

These are defaults, not assumptions about the user's existing
infrastructure. Explain trade-offs and obtain approval before committing
to paid services or an irreversible architecture choice.

### Architecture requirements

-   Keep UI, domain logic, data access, and infrastructure concerns
    separated.
-   Define stable API contracts and shared validation rules.
-   Use migrations for every database schema change.
-   Keep secrets on the server; never ship privileged keys in the mobile
    app.
-   Support local development, staging, and production environments.
-   Provide reproducible setup instructions and a clear deployment path.
-   Avoid unnecessary microservices. Prefer a modular monolith until
    scale or operational requirements justify service separation.

## 6. Core passenger features

Investigate the reference app to establish which features are actually
present. Evaluate and implement the following product capabilities where
they fit the approved scope.

### 6.1 Train discovery and search

-   Search trains by train name, train number, origin, destination, and
    relevant Bangla/English spellings.
-   Support partial search and typo-tolerant matching where practical.
-   Show useful search suggestions and recent searches.
-   Display clear empty, loading, offline, and error states.
-   Avoid duplicate train records caused by spelling variations.

### 6.2 Train details

A train details screen should be able to show:

-   Train name in Bangla and English, if available.
-   Train number and train category/type.
-   Origin and destination.
-   Ordered station stops.
-   Scheduled arrival and departure times.
-   Running days and service notes, where reliable data exists.
-   Current status and last-updated time.
-   Delay and ETA, only when there is a defensible calculation or
    report.
-   Data source and confidence/freshness indicator.

Do not invent missing schedule information. Clearly identify unknown or
unverified fields.

### 6.3 Station information

-   Search and browse stations.
-   Display station names in supported languages.
-   Show coordinates and map location where verified.
-   Show trains serving a station and their scheduled times.
-   Handle stations with alternate spellings and aliases.
-   Provide a route to view the station on the map.

### 6.4 Live train tracking

Design a tracking system that can combine legitimate sources of
information, such as:

-   Voluntary passenger GPS reports.
-   Verified operational data, if the project owner has lawful access.
-   Timetable-based estimates.
-   Route geometry and train stop sequence.
-   Other explicitly approved sources.

Every displayed position must have a status such as:

-   Live report received recently.
-   Estimated from recent reports.
-   Interpolated between known points.
-   Timetable-only estimate.
-   Tracking unavailable.

Show the last update time and a confidence indicator. Do not imply
official railway endorsement or access unless it has been confirmed.

### 6.5 Map experience

Use OpenStreetMap-based mapping with a suitable attribution-compliant
renderer.

Map requirements:

-   Show the train route and relevant stations.
-   Display the train marker and its direction of travel.
-   Animate marker movement smoothly between valid position updates.
-   Avoid teleporting the marker across large distances.
-   Keep animation separate from the underlying reported position so
    that visual smoothing never changes the recorded data.
-   Reconcile a new position update with the previous animation safely.
-   Show the last update time, source type, and confidence.
-   Provide map loading, offline, no-data, and location-permission
    states.
-   Support map recentering and appropriate zoom behavior.
-   Keep map performance acceptable on lower-end Android devices.
-   Include required OpenStreetMap attribution and comply with the
    selected tile provider's usage policy.

Use GeoJSON or another documented geospatial representation for route
lines and station points. Store spatial data in PostGIS when using
PostgreSQL.

### 6.6 Passenger device location

When a feature genuinely needs the passenger's location:

1.  Explain why location is needed before requesting it.
2.  Request Android location permission at the moment it is needed.
3.  Handle approximate, precise, one-time, denied, and permanently
    denied permission states.
4.  Provide a useful experience when permission is declined.
5.  Use foreground location updates by default.
6.  Request background location only if a clearly explained, approved
    feature requires it and platform policies permit it.
7.  Provide a visible way to stop location sharing.
8.  Minimize location collection and retention.
9.  Never expose an individual passenger's precise location to other
    passengers.

Do not continuously collect GPS simply because the app is installed.

## 7. Crowdsourced GPS reporting system

If voluntary passenger-powered tracking is included, implement it as an
explicit opt-in feature.

### Passenger consent and controls

-   Explain what location data is collected, why, when, and for how
    long.
-   Ask the passenger to start sharing for a specific journey or
    session.
-   Show a persistent, understandable sharing state while tracking is
    active.
-   Allow the passenger to stop sharing immediately.
-   Do not collect location in the background unless the approved
    product design and platform rules require it.
-   Do not make tracking consent a condition for unrelated app
    functionality.

### GPS report structure

Design a validated report model that can include:

-   Report ID.
-   Train or journey association, when known.
-   Anonymous or pseudonymous session identifier.
-   Latitude and longitude.
-   GPS accuracy.
-   Speed and bearing, when available and appropriate.
-   Device timestamp and server-received timestamp.
-   Source type and validation status.
-   Optional journey/session expiry.
-   Minimal diagnostic metadata needed for abuse prevention.

Do not collect unnecessary device identifiers or personal data.

### Validation and confidence

Implement server-side validation for:

-   Invalid coordinates.
-   Impossible or implausible speed.
-   Poor GPS accuracy.
-   Out-of-order timestamps.
-   Duplicate reports.
-   Reports inconsistent with the train's route or direction.
-   Sudden jumps that cannot be explained.
-   Expired sessions.
-   Repeated suspicious submissions.

Use route matching and time-aware filtering. Do not trust
client-provided speed or train identity without validation.

Combine reports carefully. Consider recency, accuracy, route
consistency, and independent contributors. Define how confidence is
calculated and document its limitations. A single passenger report
should not automatically be treated as authoritative.

### Anti-abuse and privacy

-   Rate-limit report submissions.
-   Detect repeated or automated suspicious reports.
-   Avoid public leaderboards that expose passenger movement.
-   Do not publish a passenger's individual GPS trail.
-   Apply a documented retention policy.
-   Provide account/session deletion and privacy controls where
    applicable.
-   Log moderation decisions without unnecessarily retaining precise
    location histories.

Create `docs/CROWDSOURCED_TRACKING_DESIGN.md`.

## 8. Train position, speed, delay, and ETA engine

Design a documented calculation pipeline.

It should:

1.  Resolve the train's current journey and route sequence.
2.  Validate incoming reports.
3.  Match accepted reports to the route.
4.  Estimate progress along the route.
5.  Estimate direction and speed only when the evidence supports it.
6.  Calculate ETA using route distance, timetable context, recent
    observations, and uncertainty.
7.  Mark stale or conflicting information.
8.  Publish updated train state to authorized clients.
9.  Preserve enough provenance to explain how an estimate was produced.

### Essential safeguards

-   Do not show false precision.
-   Do not calculate an ETA from one noisy GPS point.
-   Do not keep showing an old position as live.
-   Define thresholds for stale, low-confidence, and unavailable states.
-   Handle trains stopped at stations and long signal delays.
-   Handle route deviations and missing route geometry.
-   Separate scheduled time, estimated time, and observed time.
-   Document formulas, assumptions, thresholds, and known limitations.

Create `docs/TRAIN_POSITION_AND_ETA_ENGINE.md`.

## 9. Bangladesh railway data model

Design a normalized, migration-managed data model. At minimum, evaluate
entities such as:

-   `trains`
-   `stations`
-   `station_aliases`
-   `routes`
-   `route_stops`
-   `train_services`
-   `service_days`
-   `timetables`
-   `journeys`
-   `train_positions`
-   `gps_reports`
-   `tracking_sessions`
-   `eta_estimates`
-   `data_sources`
-   `data_import_runs`
-   `users`
-   `roles`
-   `permissions`
-   `notifications`
-   `audit_logs`

The final schema may differ, but every table must have a clear purpose,
relationships, constraints, and indexes.

### Data integrity

-   Use stable primary keys.
-   Add foreign keys and appropriate uniqueness constraints.
-   Store timestamps consistently, preferably in UTC, and convert for
    Bangladesh display.
-   Store coordinates with a defined coordinate reference system.
-   Use PostGIS spatial indexes for spatial queries.
-   Support bilingual station and train names.
-   Store source, verification status, and last-verified timestamp for
    imported facts.
-   Use database transactions for multi-step updates.
-   Create reversible or carefully managed migrations.
-   Never silently overwrite verified data with lower-quality imports.

### Data provenance

For each timetable, route, and station dataset, record:

-   Source name and source type.
-   Source URL or reference, if available.
-   Import date.
-   Effective date or validity period.
-   Verification status.
-   License/permission notes.
-   Transformation or normalization performed.

Do not assume that public availability means unrestricted reuse. Confirm
data rights and usage conditions before importing or redistributing
datasets.

Create `docs/DATABASE_SCHEMA.md` and `docs/DATA_SOURCES_AND_IMPORTS.md`.

## 10. Backend, APIs, and real-time updates

Build a secure and maintainable backend with clear module boundaries.

### API capabilities

Provide documented endpoints or equivalent operations for:

-   Train search and details.
-   Station search and details.
-   Route and timetable retrieval.
-   Train tracking state.
-   GPS report submission.
-   Tracking session start/stop.
-   User preferences and notifications.
-   Admin data management.
-   Health checks and operational diagnostics.

Use consistent response envelopes, validation, pagination, error codes,
and API versioning.

### Real-time delivery

Use WebSockets, server-sent events, or a suitable managed real-time
system only where justified.

Requirements:

-   Authenticate connections where needed.
-   Authorize subscriptions by train or journey.
-   Avoid broadcasting private GPS reports.
-   Reconnect safely after network loss.
-   Handle duplicate and out-of-order messages.
-   Provide a polling fallback if real-time transport is unavailable.
-   Throttle updates to protect battery, bandwidth, and server capacity.
-   Show the client when data is stale.

### Background processing

Use background jobs for tasks such as:

-   GPS report validation and aggregation.
-   ETA recalculation.
-   Timetable imports.
-   Notification delivery.
-   Cleanup and retention.
-   Suspicious activity review.

Jobs must be retry-safe and idempotent where practical. Add failure
handling and operational visibility.

## 11. Admin dashboard

Create a secure web-based admin dashboard with role-based access.

Evaluate and implement the following modules:

### Train management

-   Create, view, edit, archive, and search train records.
-   Manage train numbers, names, types, and service metadata.
-   Prevent accidental duplicates.

### Station management

-   Create and edit stations.
-   Manage bilingual names, aliases, coordinates, and verification
    status.
-   View station location on a map.

### Route management

-   Build and edit ordered routes.
-   Manage route geometry and stop sequences.
-   Validate missing, duplicated, or incorrectly ordered stops.

### Timetable management

-   Create and update schedules.
-   Import structured data with preview and validation.
-   Support draft, review, publish, and rollback workflows.
-   Keep import history and source provenance.

### Live operations

-   View active train tracking states.
-   Inspect aggregated reports and confidence.
-   Identify stale, conflicting, or suspicious reports.
-   Never expose individual passenger GPS trails to ordinary
    administrators without a legitimate, audited operational need.

### User and access management

-   Manage users, roles, and permissions.
-   Apply least-privilege access.
-   Record sensitive administrative actions in audit logs.

### System monitoring

-   Show API health, worker status, queue failures, real-time connection
    status, and recent errors.
-   Provide actionable diagnostics without exposing secrets.

Create `docs/ADMIN_DASHBOARD.md` and `docs/ROLES_AND_PERMISSIONS.md`.

## 12. UI/UX and branding

Create a distinctive RailBondhu design system. Do not copy TrainKothai's
logo, exact visual identity, proprietary illustrations, or protected
assets.

### Brand

-   Product: **RailBondhu**
-   Bangla name: **রেলবন্ধু**
-   Tagline: **Your Train. Your Journey. Live.**

Create a polished, trustworthy railway experience appropriate for
Bangladesh.

### Design requirements

-   Mobile-first layouts.
-   Clear visual hierarchy.
-   Readable Bangla and English typography.
-   Consistent spacing, color, elevation, iconography, and component
    behavior.
-   Light and dark themes if appropriate.
-   Accessible contrast and touch targets.
-   Skeleton loading states.
-   Empty, error, offline, and permission-denied states.
-   Smooth but restrained animations.
-   Avoid clutter and unnecessary decoration.
-   Make critical train status and freshness information immediately
    understandable.

Create reusable components rather than duplicating screen-specific
implementations.

### Required design documentation

-   `docs/BRAND_AND_DESIGN_SYSTEM.md`
-   `docs/SCREEN_SPECIFICATIONS.md`
-   `docs/ACCESSIBILITY.md`


## 12A. Premium UI/UX art direction — mandatory design ownership

You are not merely implementing functional screens. You are responsible for creating a cohesive, premium-quality product experience for RailBondhu. Make the design decisions and implement them consistently. Do not leave the visual direction entirely to generic component-library defaults.

### Creative direction: “Modern railway intelligence”

Design RailBondhu as a polished, confident, modern travel companion: the clarity of a premium mobility product, the warmth and familiarity needed by Bangladeshi passengers, and the precision of a live-operations dashboard.

The experience should feel:
- Premium, calm, trustworthy, and contemporary.
- Map-led when the user is tracking a train, but never visually overwhelming.
- Information-rich while remaining easy to scan.
- Locally relevant, with excellent Bangla typography and natural bilingual layouts.
- Purpose-built for railway journeys rather than looking like a generic admin template or food-delivery app.

Create an original visual identity for RailBondhu. Do not imitate TrainKothai, foodpanda, Uber, Google Maps, or another product screen-for-screen.

### Visual system and design tokens

Before building screens, define and document a complete design system. Create reusable tokens for:

- Brand primary, secondary, accent, background, surface, elevated surface, border, text, muted text, success, warning, error, and informational colors.
- Light and dark themes, with contrast checked in both.
- Typography scale, font weights, line heights, and Bangla/English font pairing.
- Spacing scale, layout grid, corner radii, elevation/shadows, icon sizes, and touch-target sizes.
- Motion durations, easing curves, and reduced-motion behavior.
- Map colors, route line styles, station marker styles, train marker states, and confidence/status colors.

Choose a distinctive, restrained palette that works on real devices in daylight and at night. A deep ink/navy foundation with a confident railway-inspired teal or emerald accent and a small warm highlight is a possible direction, but validate the palette for contrast and brand distinctiveness rather than following it mechanically. Avoid excessive gradients, neon colors, glassmorphism, oversized shadows, and decorative effects that reduce readability.

Use a consistent icon family. Prefer clear, recognizable icons over emoji in the actual product UI. Do not mix unrelated icon styles.

### Typography and localization

- Select high-quality Bangla and Latin font families with consistent visual weight and legibility.
- Verify that Bangla conjuncts, vowel signs, numerals, punctuation, and mixed Bangla-English strings render correctly.
- Design for text expansion and different line lengths.
- Do not use image-based text for labels or important information.
- Use appropriate locale-aware date, time, and number formatting.
- Ensure all core journeys work in both Bangla and English, not just the home screen.
- Avoid tiny, low-contrast metadata. Critical train status and update freshness must remain readable.

### Navigation and information architecture

Create a simple, predictable navigation model. The primary navigation should expose the most important passenger tasks without overcrowding the screen. Select the final structure after reference research and user-flow analysis.

Potential destinations to evaluate:
- Home / Discover.
- Search trains and stations.
- Saved trains or journeys.
- Live tracking.
- Profile, language, and settings.

Use clear page titles, meaningful back behavior, persistent navigation only where it improves usability, and contextual actions close to the content they affect. Avoid duplicate entry points that confuse users.

### Required passenger screen design

Design and implement a complete, coherent screen set. Adapt the exact screen list to the verified feature scope.

1. **Onboarding and permissions**
   - Briefly communicate RailBondhu's value.
   - Explain location use before requesting permission.
   - Avoid permission prompts on first launch unless immediately necessary.
   - Make skip and later choices clear.

2. **Home / journey dashboard**
   - Establish a strong brand header and a prominent train/station search entry point.
   - Provide useful shortcuts and recently viewed or saved journeys where supported.
   - Show relevant service information only when its source and freshness are known.
   - Use a carefully composed layout with clear hierarchy, not a wall of cards.

3. **Search**
   - Make the search field prominent and easy to focus.
   - Support Bangla and English input, suggestions, recent searches, and useful empty states.
   - Distinguish train results from station results.
   - Keep result rows compact, scannable, and touch-friendly.

4. **Train details**
   - Make train identity, origin, destination, and current status immediately understandable.
   - Present scheduled times separately from estimated or observed times.
   - Use a clear, vertically ordered station timeline.
   - Make delay, last update, source, and confidence visible without overwhelming the page.
   - Provide obvious actions for tracking and saving when those features exist.

5. **Live tracking map**
   - Treat the map as a primary task surface, not a decorative background.
   - Use a legible route line, distinct station markers, and a recognizable train marker with direction.
   - Place essential train information in a compact, well-designed map overlay or bottom sheet.
   - Keep map controls reachable with one hand and away from system gesture areas.
   - Animate only when new valid data arrives; never imply continuous live movement when data is stale.
   - Provide a clear recenter action and a graceful no-live-data state.
   - Make the map and its controls usable in both light and dark themes.

6. **Station details**
   - Give station name and location a clear visual hierarchy.
   - Present serving trains and scheduled times in a structured list.
   - Make map location and route context easy to access.

7. **Saved journeys and notifications**
   - Clearly distinguish saved items from active tracking sessions.
   - Provide useful empty states and straightforward management.
   - Make notification preferences understandable and granular.

8. **Profile and settings**
   - Make language, theme, privacy, location-sharing controls, and account actions easy to find.
   - Clearly show whether location sharing is active.
   - Make stopping an active tracking session immediate and unambiguous.

### Mandatory visual-reference screen blueprint

The visual reference board supplied with this prompt is the primary art-direction reference for the passenger app. Reproduce its overall composition, visual hierarchy, spacing, component language, colors, typography, map treatment, and premium finish in the real application. The ten screen concepts below correspond to the ten panels on that board. They are not optional inspiration: implement each applicable screen as a real, navigable, functional screen.

**Visual fidelity rule:** match the reference board's design language closely, while adapting dimensions responsively to the actual device and preserving accessibility. Do not substitute generic templates, default Flutter widgets, unrelated color palettes, or a different navigation style. Do not copy another company's protected assets. If the reference image is not available to the coding agent as an attachment, follow this written blueprint as the source of truth and create a local reference sheet from the implemented screens.

#### Shared visual language for all ten screens

- Use a deep midnight-navy / ink-blue foundation, crisp white or softly tinted surfaces, and a confident teal/emerald accent. Use a restrained warm highlight only for attention states. The visual board's overall impression is clean, premium, calm, and travel-focused.
- Use rounded but controlled surface corners, subtle elevation, thin borders, generous internal spacing, and clear grouping. Avoid excessive card nesting, heavy shadows, neon, glass effects, and decorative gradients.
- Use a consistent modern sans-serif family with excellent Bangla coverage. Use the same typographic hierarchy throughout: strong page titles, medium section headings, readable body text, and subdued but legible metadata.
- Use the RailBondhu wordmark and Bangla name consistently. The splash screen may use a railway/travel visual, but all screens must remain recognizably part of one product.
- Use one consistent icon family, consistent stroke weight, and consistent icon container sizing. Do not use emoji as production icons.
- Use a consistent bottom navigation treatment on the main app destinations. Highlight the active destination with the brand accent; keep labels readable.
- The primary action style, secondary action style, chips, search fields, status pills, list rows, bottom sheets, and dialogs must be shared components.
- Support both Bangla and English without clipping, awkward line breaks, or mixed-script alignment problems.
- Implement both light and dark themes. Dark mode must be a fully designed theme, not merely inverted colors.
- All train names, numbers, routes, dates, ETAs, and status values in mockups are sample content only. Replace them with database-backed content and display source/freshness labels. Never treat illustrative mock data as live railway information.

#### Screen 01 — Splash / launch

**Purpose:** establish the RailBondhu identity during app startup.

**Composition:**
- Full-screen deep navy background.
- Centered RailBondhu logo/mark with the Bengali name “রেলবন্ধু” and English name “RailBondhu”.
- Tagline “Your Train. Your Journey. Live.” below the brand, with carefully controlled tracking and contrast.
- A subtle railway-line, route-node, or travel-inspired visual motif may sit behind or beneath the logo; keep it understated.
- Small loading indicator near the lower area only while startup work is genuinely in progress.

**Behavior:**
- Load app configuration and restore a valid session without blocking indefinitely.
- Route to onboarding for first launch, otherwise to Home.
- Show a recoverable error if required startup data cannot load.
- Do not leave users on a decorative splash screen while the app is idle.

#### Screen 02 — Onboarding

**Purpose:** explain the product and build trust before asking for permissions.

**Composition:**
- Light, uncluttered background with the same navy/teal brand system.
- Large travel/railway illustration or carefully designed visual panel in the upper portion.
- Clear heading such as “Your journey, connected” with a concise supporting explanation.
- Short benefit statements for train discovery, station information, and live/estimated tracking, but only promise capabilities that are actually implemented.
- A prominent teal primary action (“Get started”) and a quiet secondary action (“Skip”).
- Page indicator if onboarding has multiple pages.

**Behavior:**
- Allow skipping and revisiting onboarding from settings if desired.
- Do not request GPS or notification permission immediately just because onboarding is displayed.
- Explain the specific benefit before requesting each permission at the moment it becomes relevant.
- Keep onboarding concise and fully localized.

#### Screen 03 — Home / journey dashboard

**Purpose:** give passengers a useful starting point and the fastest path to find a train.

**Composition:**
- Brand header with RailBondhu identity and a compact profile/settings affordance.
- A prominent search surface near the top, inviting users to search by train name, train number, or station.
- A featured journey/search panel with a clear origin-to-destination treatment where journey planning is supported.
- A compact row/grid of quick actions such as Find Train, Find Station, Live Tracking, and Saved Journeys.
- A “Recent” or “Your journeys” section populated only when there is real user history.
- A restrained service-information or useful-travel section only when trustworthy data exists.
- Bottom navigation consistent with the visual reference board.

**Behavior:**
- Search entry opens the dedicated Search screen and preserves typed context.
- Quick actions navigate to their actual destinations.
- Recent/saved items open the corresponding train, station, or journey details.
- Include polished first-use empty states rather than fabricated recent journeys.
- Do not show fake live status, fake service alerts, or hard-coded popularity metrics.

#### Screen 04 — Live train tracking map

**Purpose:** make train position and journey progress understandable at a glance.

**Composition:**
- Map occupies the majority of the screen, with a restrained map style and visible route geometry.
- A strong teal route line, distinct station nodes, and a custom RailBondhu train marker with direction when bearing is reliable.
- Use a compact top overlay for train identity and current tracking state.
- Use a floating map-control stack for recenter, zoom where appropriate, and layer/route controls only if implemented.
- A rounded bottom information sheet presents train name/number, origin and destination, current status, next station, ETA/delay where defensible, last-updated time, source type, and confidence.
- Keep controls clear of system gesture areas and avoid covering important map segments.
- Include visible OpenStreetMap attribution where required.

**Behavior:**
- Animate the train marker only between valid position updates; never animate stale data as live.
- Recenter on the train or route only through an explicit, understandable action.
- Allow the user to expand/collapse the information sheet without losing map context.
- Display distinct states for live report, estimated position, timetable-only estimate, stale data, unavailable tracking, offline map/data, and permission limitations.
- Provide a route overview and station context. Show a clear explanation when the train's position is not known.
- Use the same visual language in light and dark map modes.

#### Screen 05 — Train details

**Purpose:** provide a complete, scannable view of one train and its journey.

**Composition:**
- Top app bar with back navigation and contextual save/share actions where supported.
- Train identity panel: name in Bangla/English, train number, train type/category, and a clear status pill.
- Prominent origin-to-destination summary with scheduled departure/arrival information when verified.
- A visually clear station timeline with ordered stops, scheduled arrival/departure times, passed/current/upcoming states only when supported by reliable data.
- A compact running-information area for delay, next station, ETA, last update, source, and confidence.
- A strong primary “Track train” action when tracking is available; otherwise explain why it is unavailable.
- Secondary actions such as Save train or View route, if implemented.

**Behavior:**
- Keep scheduled, observed, and estimated values visually distinct and explicitly labeled.
- Tapping a station opens Station Details.
- Track action opens the Live Tracking Map for this train.
- Saving must persist and reflect the saved state immediately.
- Missing or unverified values must be labeled honestly, not filled with invented values.

#### Screen 06 — Station information

**Purpose:** help users understand a station and the trains serving it.

**Composition:**
- Station title with Bangla/English name and a concise location/address line where verified.
- Map preview or location panel with a clear “View on map” action.
- A structured “Departures / Arrivals / Serving trains” list, with clear time and direction columns or aligned labels.
- Compact train rows using the same train identity, route, and status components used elsewhere.
- Useful station metadata only when verified; avoid decorative facts or unsupported facilities.

**Behavior:**
- Search and filter station-serving trains where useful.
- Selecting a train opens Train Details.
- Map action opens a station-centered map.
- Clearly distinguish scheduled time from estimated/actual time.
- Show a helpful empty state if schedule data is unavailable.

#### Screen 07 — Search and filters

**Purpose:** make train and station discovery fast and predictable.

**Composition:**
- Prominent search input at the top with clear and voice-input affordances only if actually supported.
- Segmented filter/tabs for Trains and Stations.
- Recent searches shown when available, with a clear option to remove them.
- Suggested results grouped by type and displayed in compact, touch-friendly rows.
- Optional filter chips for origin, destination, or train category only if backed by working filtering logic.
- Search results should use the same visual language and metadata hierarchy as the rest of the app.

**Behavior:**
- Support Bangla and English names, train numbers, aliases, partial matches, and typo tolerance where practical.
- Debounce network queries and cancel obsolete requests.
- Keep the keyboard behavior predictable; provide a clear empty-results explanation and recovery suggestions.
- Selecting a train opens Train Details; selecting a station opens Station Details.
- Preserve query and filter state when navigating back.

#### Screen 08 — Settings

**Purpose:** make account, preferences, privacy, and app controls easy to understand.

**Composition:**
- Clear Settings page title and grouped preference sections.
- Profile/account section when accounts are implemented.
- Appearance section with Light / Dark / System options.
- Language section with Bangla / English selection.
- Notification preferences grouped by category.
- Privacy and location section showing whether sharing/tracking is active, with a clear stop/disable action.
- About, help, data sources, terms, and privacy policy links where available.
- Use consistent setting rows, leading icons, concise descriptions, and clear selected/toggle states.

**Behavior:**
- Persist preferences across app restarts and synchronize with the account when applicable.
- Language changes must update the entire app, not only the Settings screen.
- Theme selection must update all screens, dialogs, sheets, and map overlays.
- Location sharing must never be hidden behind an ambiguous toggle; show active state and provide immediate stop control.
- Ask for confirmation before destructive account or data actions.

#### Screen 09 — Saved journeys / saved trains

**Purpose:** let passengers quickly return to useful trains and journeys.

**Composition:**
- Page title with a clear distinction between saved trains and saved journeys.
- Simple tabs or segmented control if both item types exist.
- Each saved item uses a compact branded row/card with train identity or origin/destination, route summary, and last-known status freshness.
- Clear remove/manage affordances that do not clutter the content.
- Thoughtful empty state with a direct action to search for a train or plan a journey.

**Behavior:**
- Persist saved items across sessions and devices when account sync is available.
- Removing an item updates the UI and storage consistently, with undo where practical.
- Selecting a saved train opens Train Details; selecting a saved journey opens its journey view.
- Never imply that a saved item is actively tracked unless a live tracking session is actually active.

#### Screen 10 — Dark mode

**Purpose:** demonstrate the complete dark-theme system across the same core experience.

**Composition:**
- Deep navy/ink backgrounds, elevated dark surfaces, readable primary text, softened secondary text, and carefully checked teal accents.
- Keep status colors distinguishable and accessible; do not rely on color alone.
- Maintain the same hierarchy, spacing, typography, icons, and navigation as light mode.
- Design the map, route line, station markers, train marker, bottom sheet, search field, dialogs, and controls specifically for dark mode.
- Avoid pure-black surfaces everywhere, glowing neon accents, or low-contrast gray-on-gray text.

**Behavior:**
- Dark mode is a real app-wide theme, not a static showcase or screenshot-only variant.
- System theme follows the operating system when selected.
- All interactive and transient states must be checked in dark mode.

#### Required screen-to-screen flow

Implement and test this primary path end to end:

`Splash → Onboarding (first launch only) → Home → Search → Train Details → Live Tracking Map`

Also implement these connected paths:

- `Home → Search → Station Details → Train Details`
- `Home → Saved Journeys → Train Details`
- `Train Details → Save → Saved Journeys`
- `Settings → Language / Theme / Notifications / Privacy`
- `Live Tracking Map → Station Details` when a station marker is selected.

Back navigation must preserve the previous search, selected tab, scroll position where reasonable, and journey context.

#### Required visual-reference implementation evidence

- Create `docs/SCREEN_SPECIFICATIONS.md` with one section for each of the ten screens above. Each section must include layout zones, spacing, typography hierarchy, components, data fields, interactions, loading/empty/error/offline/stale states, and acceptance criteria.
- Create a screen inventory mapping every screen to its route, source component, backend/API dependency, and automated/manual test.
- Capture actual screenshots from the running application for all ten screen concepts, in light and dark themes where applicable. Do not submit design mockups as proof of implementation.
- Create a contact sheet of the implemented screens and compare it against the visual reference board. Record deviations and fix avoidable inconsistencies.
- If any screen is intentionally excluded from the approved product scope, document the reason and obtain product-owner approval instead of silently omitting it.
- Use realistic test fixtures for screenshot tests, but visibly label fixtures as demo/test data and never confuse them with production/live data.


### Map visual design and motion

The map must be visually integrated with the rest of the product:

- Use a restrained, high-contrast route treatment that remains visible over varied map backgrounds.
- Differentiate passed, active, and upcoming route sections where the underlying data supports it.
- Use station markers with clear visual hierarchy; avoid clutter on dense routes.
- Use a custom RailBondhu train marker that remains legible at supported zoom levels.
- Show direction of travel only when bearing is reliable.
- Use smooth interpolation for visual continuity, but snap or reconcile carefully when a new authoritative position differs materially.
- Do not animate stale or unavailable data as if it were live.
- Provide a compact legend or contextual explanation when route/status colors are not self-evident.
- Respect map attribution and the selected tile provider's terms.

Motion should be purposeful:
- Short, subtle transitions for navigation and state changes.
- Smooth marker movement only between valid updates.
- Gentle feedback for save, follow, and tracking actions.
- Skeleton shimmer only if it does not distract or harm performance.
- Respect Android reduced-motion/accessibility settings.
- Never use animation to hide loading delays, uncertain data, or broken functionality.

### Component quality

Build a reusable component library, including as appropriate:

- App bars and navigation.
- Search field and suggestion list.
- Train and station result rows.
- Train identity/header panel.
- Status and freshness indicators.
- Station timeline and stop rows.
- Route and tracking map overlays.
- Bottom sheets and dialogs.
- Primary, secondary, and icon buttons.
- Empty, error, offline, and permission states.
- Loading skeletons.
- Toast/snackbar feedback.
- Settings rows and preference controls.

Every component must have documented variants, states, spacing, and accessibility behavior. Avoid one-off styling that causes screens to drift visually.

### Micro-interactions and product polish

Add refined details where they improve comprehension:
- Clear pressed, focused, selected, disabled, loading, and success states.
- Haptic feedback only for meaningful actions and only where supported.
- Predictable keyboard behavior and focus management.
- Smooth transitions between search, details, and tracking.
- Clear confirmation for destructive or privacy-sensitive actions.
- Helpful recovery actions in error states.
- Preserve search and journey context when users navigate back.

Do not add ornamental motion or interaction for its own sake.

### Premium quality gates

Before declaring the UI complete:

1. Review every screen at common Android phone sizes, including narrow and larger displays.
2. Test Bangla and English content, long station names, long train names, and missing data.
3. Verify contrast, text scaling, screen-reader labels, touch targets, and keyboard navigation where relevant.
4. Inspect light and dark themes.
5. Verify that map overlays do not obscure important map content or controls.
6. Check loading, empty, offline, stale, error, and permission-denied states.
7. Check that visual hierarchy remains clear with real data, not only mock content.
8. Remove placeholder icons, inconsistent spacing, default component-library styling, and unfinished visual states.
9. Capture screenshots of the implemented screens and compare them against the design specifications.
10. Fix visual defects before marking the stage complete.

Create a UI review checklist and record actual device/simulator verification in `docs/QA_RESULTS.md`.

### Design deliverables

Create and maintain:
- `docs/BRAND_AND_DESIGN_SYSTEM.md` — design principles, color tokens, typography, spacing, elevation, themes, and motion.
- `docs/SCREEN_SPECIFICATIONS.md` — screen-by-screen layout, hierarchy, components, states, and interactions.
- `docs/COMPONENT_LIBRARY.md` — reusable components and their variants/states.
- `docs/UI_UX_REVIEW.md` — screenshots reviewed, issues found, fixes made, and remaining limitations.

**Visual reference is mandatory:** Treat the ten-screen blueprint in Section 12A as the required passenger-app design specification. Build the real screens to match its visual language and documented layouts; do not merely mention the screens in a plan or create static mockups. Any deviation must be justified by platform constraints, accessibility, or approved product scope and recorded in `docs/UI_UX_REVIEW.md`. Do not silently omit a screen.\n\n**Important:** Do not stop after producing design documentation or mockups. Implement the approved visual system in the actual application, connect every control to real functionality, and verify the result on a running build. The final product must look intentionally designed and production-ready, not like a wireframe or generic starter template.


## 13. Notifications

Where included in the approved scope, support useful notifications such
as:

-   Saved-train updates.
-   Material delay/status changes.
-   Journey reminders.
-   Tracking session state.
-   Service announcements from verified sources.

Requirements:

-   Ask for notification permission at an appropriate moment.
-   Let users control notification categories.
-   Avoid excessive or duplicate notifications.
-   Do not send unverified claims as official announcements.
-   Include deep links to the relevant train or journey.
-   Handle notification delivery failures.

## 14. Security, privacy, and compliance

Perform a threat review before production.

Minimum requirements:

-   Secure authentication and session handling.
-   Server-side authorization for every privileged operation.
-   Least-privilege roles.
-   Input validation and output encoding.
-   Rate limiting and abuse prevention.
-   Secure secret and environment-variable management.
-   HTTPS in production.
-   Safe file upload rules if uploads exist.
-   Database backups and restore testing.
-   Audit logs for sensitive administrative actions.
-   Dependency and vulnerability checks.
-   No secrets or service-role keys in client code or Git history.
-   Clear privacy policy and location-sharing explanation.
-   Defined data retention and deletion processes.
-   No public exposure of individual passenger location histories.

Review applicable Bangladesh laws, platform policies, and data
obligations with qualified local advice. Do not claim legal compliance
without verification.

Create `docs/SECURITY_AND_PRIVACY.md` and `docs/THREAT_MODEL.md`.

## 15. Testing and quality assurance

Testing is mandatory. A screen that renders is not proof that a feature
works.

### Required testing layers

-   Unit tests for domain logic and calculations.
-   API and database integration tests.
-   Migration tests.
-   Widget/component tests.
-   End-to-end tests for key passenger journeys.
-   Permission-state tests.
-   GPS validation and route-matching tests.
-   Real-time reconnect and stale-data tests.
-   Admin role/permission tests.
-   Offline and poor-network tests.
-   Performance tests for maps and frequently accessed endpoints.
-   Security checks for authentication, authorization, and input
    validation.

### Essential scenarios

Test at least:

1.  Search a train by name and number.
2.  Search a station in Bangla and English.
3.  Open a train's complete route.
4.  View a train when live reports exist.
5.  View a train when no live reports exist.
6.  See a stale tracking state.
7.  Grant and deny location permission.
8.  Start and stop voluntary tracking.
9.  Lose and regain network connectivity.
10. Receive duplicate, inaccurate, delayed, and suspicious GPS reports.
11. Reconnect to the real-time channel.
12. Verify that a passenger cannot see another passenger's raw location.
13. Verify admin permissions for each role.
14. Import, validate, publish, and roll back timetable data.

Do not mark a test as passed unless it has actually been executed and
its result recorded.

Create `docs/TEST_PLAN.md` and `docs/QA_RESULTS.md`.

## 16. Performance, reliability, and operations

-   Optimize database queries and indexes.
-   Paginate large lists.
-   Cache stable data carefully.
-   Avoid unnecessary GPS and network activity.
-   Use bounded retry strategies with backoff.
-   Add structured logs and useful error context.
-   Monitor API latency, error rates, worker failures, and real-time
    delivery.
-   Configure automated database backups.
-   Test database restoration.
-   Define a basic incident-response and rollback procedure.
-   Avoid logging secrets or unnecessary personal/location data.

Create `docs/DEPLOYMENT_AND_OPERATIONS.md` and
`docs/BACKUP_AND_RECOVERY.md`.

## 17. Development workflow and repository rules

Before changing code:

1.  Inspect the complete repository structure.
2.  Identify framework, versions, dependencies, entry points,
    environment variables, routes, and existing conventions.
3.  Run the current project and existing tests where possible.
4.  Record existing issues separately from issues introduced by your
    changes.
5.  Identify reusable code and integrations.
6.  Prepare an implementation plan with dependencies and acceptance
    criteria.

During implementation:

-   Work in small, coherent stages.
-   Preserve working functionality.
-   Do not delete existing features without approval.
-   Do not replace project configuration wholesale.
-   Do not hardcode secrets, production URLs, or environment-specific
    values.
-   Avoid unnecessary dependencies.
-   Keep code typed, documented, and formatted.
-   Run relevant tests after each meaningful change.
-   Update documentation when behavior or architecture changes.
-   Keep a changelog of important decisions and modifications.

If you encounter an ambiguity that could cause data loss, privacy risk,
production downtime, unexpected cost, or an irreversible architectural
choice, stop and ask for approval. For low-risk details, choose a
sensible documented default.

## 18. Required staged implementation plan

Execute the project in these stages. Do not skip a stage silently.

### Stage 0 --- Repository and environment discovery

-   Inspect repository and available credentials/configuration without
    exposing secrets.
-   Identify existing systems and constraints.
-   Establish baseline build and test status.

**Exit criteria:** repository map, baseline report, assumptions, and
risks documented.

### Stage 1 --- Reference research and product definition

-   Inspect public reference materials and authorized app workflows.
-   Produce feature inventory and user flows.
-   Mark verified, inferred, proposed, and unknown items.
-   Agree on MVP and later-phase scope.

**Exit criteria:** research and product documents reviewed.

### Stage 2 --- Architecture and data design

-   Choose approved architecture.
-   Define database entities, relationships, migrations, APIs, and
    real-time strategy.
-   Define GPS consent, data lifecycle, and privacy boundaries.

**Exit criteria:** architecture decision records and schema design
completed.

### Stage 3 --- Project foundation

-   Configure repository, environments, linting, formatting, CI, and
    secrets strategy.
-   Create application shells and shared design foundations.
-   Establish database migration and test workflows.

**Exit criteria:** clean baseline build and automated checks.

### Stage 4 --- Core data and admin

-   Implement trains, stations, routes, stops, schedules, imports, and
    provenance.
-   Implement admin authentication, roles, and management workflows.

**Exit criteria:** authorized admins can manage and validate core
railway data.

### Stage 5 --- Passenger application

-   Implement navigation, train search, station search, train details,
    route display, and settings.
-   Add bilingual support and robust UI states.

**Exit criteria:** core passenger journeys pass tests.

### Stage 6 --- Map and location

-   Implement map rendering, route geometry, station markers, device
    location permission, and map interactions.
-   Test low-end device performance and network failure behavior.

**Exit criteria:** map behavior and permission flows pass tests.

### Stage 7 --- Live tracking and ETA

-   Implement opt-in GPS sessions, report validation, aggregation, route
    matching, train state, confidence, and ETA.
-   Implement real-time delivery and stale-data handling.

**Exit criteria:** tracking scenarios pass automated and manual tests;
uncertainty is visible to users.

### Stage 8 --- Notifications and hardening

-   Add approved notification flows.
-   Complete security, privacy, performance, and accessibility reviews.

**Exit criteria:** no unresolved release-blocking defects; known
limitations documented.

### Stage 9 --- Deployment and release

-   Deploy staging first.
-   Verify migrations, backups, monitoring, and rollback.
-   Run smoke tests.
-   Deploy production only after explicit approval.

**Exit criteria:** release checklist signed off and production health
verified.

## 19. Definition of done

A feature is complete only when:

-   Its purpose and acceptance criteria are documented.
-   UI and backend behavior are connected end to end.
-   Loading, empty, error, offline, and permission states are handled.
-   Authorization and privacy rules are enforced server-side.
-   Database changes are migration-managed.
-   Tests are written and actually executed.
-   No placeholder action is presented as functional.
-   No mock data is mistaken for live production data.
-   Documentation is updated.
-   Relevant logs and operational diagnostics exist.
-   The feature has been manually verified on a realistic device or
    environment where applicable.

A production release is complete only when the full release checklist,
backup verification, monitoring, security review, and smoke tests have
passed.

## 20. Required final project documentation

Maintain these files, adapting the list if the actual project structure
requires it:

1.  `README.md`
2.  `docs/REFERENCE_APP_RESEARCH.md`
3.  `docs/FEATURE_INVENTORY.md`
4.  `docs/USER_FLOWS.md`
5.  `docs/ASSUMPTIONS_AND_OPEN_QUESTIONS.md`
6.  `docs/PRODUCT_REQUIREMENTS.md`
7.  `docs/ARCHITECTURE.md`
8.  `docs/DATABASE_SCHEMA.md`
9.  `docs/DATA_SOURCES_AND_IMPORTS.md`
10. `docs/CROWDSOURCED_TRACKING_DESIGN.md`
11. `docs/TRAIN_POSITION_AND_ETA_ENGINE.md`
12. `docs/API_SPECIFICATION.md`
13. `docs/ADMIN_DASHBOARD.md`
14. `docs/ROLES_AND_PERMISSIONS.md`
15. `docs/BRAND_AND_DESIGN_SYSTEM.md`
16. `docs/SCREEN_SPECIFICATIONS.md`
17. `docs/SECURITY_AND_PRIVACY.md`
18. `docs/THREAT_MODEL.md`
19. `docs/TEST_PLAN.md`
20. `docs/QA_RESULTS.md`
21. `docs/DEPLOYMENT_AND_OPERATIONS.md`
22. `docs/BACKUP_AND_RECOVERY.md`
23. `docs/COMPONENT_LIBRARY.md`
24. `docs/UI_UX_REVIEW.md`
25. `CHANGELOG.md`
26. `.env.example` containing placeholders only, never real secrets.

## 21. Final instructions to the coding agent

-   Build **RailBondhu (রেলবন্ধু)** as an original, complete,
    production-oriented product.
-   Treat TrainKothai as a reference for research, not as a source of
    code or private data.
-   Research before implementation; do not guess and call guesses facts.
-   Do not skip features or findings silently. Record anything that
    cannot be implemented and explain why.
-   Do not claim that live tracking, GPS, ETA, notifications, or admin
    controls work unless they are implemented and tested end to end.
-   Do not use fake live data in production.
-   Do not expose individual passenger location.
-   Do not deploy destructive database changes or production releases
    without approval.
-   Keep the project understandable, maintainable, secure, and
    documented.
-   At the end of every stage, report: what was inspected, what changed,
    files created/modified, tests executed and results, remaining
    issues, risks, and the next stage.
-   At final delivery, provide setup instructions, architecture summary,
    environment variable list, deployment instructions, test results,
    known limitations, and a clear list of features that are genuinely
    complete.

**Start with Stage 0. Inspect the actual repository and available
reference evidence before writing implementation code.**
