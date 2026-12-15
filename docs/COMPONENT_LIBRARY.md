# Component Library: RailBondhu

## Shared Components

### AppBar
**File:** `src/screens.tsx`

Top navigation bar with back arrow, logo/brand, title, subtitle, notification bell, and menu button.

**Variants:** With back, without back (brand), with bell, with menu.

**States:** Default, active.

**Accessibility:** ARIA labels on all buttons.

### BottomNav
**File:** `src/screens.tsx`

Bottom navigation with 5 items: Home, Map, Saved, Settings. Active state highlighted with brand teal.

**Variants:** Active/inactive per item, badge on Saved.

**Accessibility:** `aria-current="page"` on active item.

### SearchCard
**File:** `src/screens.tsx`

Journey planner card with from/to station selects, swap button, date picker, search button.

**Variants:** Compact, full.

**States:** Default, focused.

### StationSelect
**File:** `src/components.tsx`

Station dropdown select with label, value, excludeId (prevent same station), onChange.

**States:** Default, selected.

### TrainCard
**File:** `src/components.tsx`

Train result row with thumbnail, name/number, status chip, save toggle, onTap.

**Variants:** Full, compact (SavedScreen).

**States:** Saved/unsaved, loading.

### StatusChip
**File:** `src/components.tsx`

Status pill: ontime (green), delayed (amber), early (blue), unknown (grey).

**Variants:** 4 status types, with/without delay minutes.

### DemoTag
**File:** `src/components.tsx`

"Demo data — not live" badge shown on screens using simulated data.

**States:** Always visible on demo data screens.

### EmptyState
**File:** `src/components.tsx`

Empty state with icon, title, subtitle, optional action button.

**Variants:** Different icons (search, bookmark, clock, train).

### ErrorState
**File:** `src/components.tsx`

Error state with icon, title, retry button.

**States:** Error, offline.

### SkeletonCards
**File:** `src/components.tsx`

Loading skeleton placeholders (3 cards).

**States:** Loading shimmer.

### NoResults
**File:** `src/components.tsx`

No results state with search icon and message.

### TrainMarkerSVG
**File:** `src/components.tsx`

SVG train marker for Leaflet map with heading rotation.

**States:** Default, rotated by heading.

### LiveMap
**File:** `src/LiveMap.tsx`

Leaflet map with Catmull-Rom route smoothing, train marker, bottom live-status sheet, zoom/recenter, stale/offline states.

**States:** Loading, live, stale, offline.

### Logo
**File:** `src/components.tsx`

RailBondhu wordmark logo.

**Sizes:** 38px (AppBar), 56px (side panel), 72px (about), 104px (splash).

### TrainArt
**File:** `src/components.tsx`

Train illustration SVG.

**Sizes:** 92px–104px.

## Missing Components (Planned)

1. **Search suggestions dropdown** — not implemented, search uses free-text input
2. **Voice search** — not implemented
3. **Bottom sheet component** — inline in LiveMap, not reusable
4. **Modal component** — inline in Settings/Saved, not reusable
5. **Switch component** — inline, not reusable
6. **Toast component** — inline in main.tsx, not reusable
7. **Pagination component** — not implemented
8. **Filter sidebar** — not implemented, filter chips inline

## Known Limitations

1. Components not extracted to a shared library — all in `src/screens.tsx` and `src/components.tsx`
2. No Storybook or component documentation site
3. No automated component tests
4. No variant documentation beyond this file
