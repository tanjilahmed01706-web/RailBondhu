# RailBondhu (রেলবন্ধu)

Your Train. Your Journey. Live.

A Bangladesh railway companion app for train discovery, station information, live tracking, and journey management.

## Overview

RailBondhu is an original, production-oriented railway companion application for Bangladesh. It provides:

- Train search by name, number, origin, and destination (English and Bengali)
- Station directory with bilingual names and coordinates
- Live train tracking with confidence and freshness indicators
- Saved journeys and journey alerts
- Admin dashboard for railway data management
- Bilingual UI (English / Bengali) with light and dark themes

## Tech Stack

- **Frontend:** React 18 + TypeScript + Vite 6
- **Maps:** Leaflet v1.9.4 (OpenStreetMap)
- **Icons:** lucide-react
- **Backend:** Supabase (PostgreSQL 17, Realtime, RLS)
- **Fonts:** Poppins, Noto Sans Bengali, Inter (Google Fonts)
- **Language:** TypeScript (strict)

## Project Structure

```
src/
  main.tsx          # App root, navigation state, toast system
  screens.tsx       # All 10 screens + chrome components
  components.tsx    # Reusable UI components
  data.ts           # Data layer, i18n strings, Supabase-backed fetch
  lib/supabase.ts   # Supabase client + Database type definitions
  LiveMap.tsx       # Leaflet map with train tracking
  index.css         # Design tokens and styles
supabase/
  migrations/
    001_initial_schema.sql  # Database schema with RLS
docs/               # Product documentation (26 files)
.env                # Environment variables (placeholders only)
```

## Getting Started

### Prerequisites

- Node.js 18+
- npm or yarn
- Supabase account and project

### Installation

```bash
# Clone the repository
cd RAILBONDHU_MASTER_PROMPT_WITH_VISUALS

# Install dependencies
npm install

# Copy environment variables
cp .env.example .env
# Edit .env with your Supabase URL and anon key

# Start development server
npm run dev

# Build for production
npm run build
```

### Environment Variables

| Variable | Description | Example |
|----------|-------------|---------|
| `VITE_SUPABASE_URL` | Supabase project URL | `https://your-project.supabase.co` |
| `VITE_SUPABASE_ANON_KEY` | Supabase anon key | `eyJ...` |

See `.env.example` for placeholders. Never commit real secrets.

## Database

The schema is in `supabase/migrations/001_initial_schema.sql`. It includes:

- `stations` — Bangladesh Railway stations (bilingual)
- `trains` — Train records with category, status, delay
- `train_stops` — Ordered station stops per train
- `live_positions` — Train position reports with confidence
- `saved_journeys` — User-saved trains and routes
- `admin_audit_log` — Admin action audit trail
- `trains_with_stops` — View for train details with live info
- `track_admin_action` — Function to record admin actions

Row Level Security (RLS) is enabled on all tables.

## Screens

1. Splash — Brand identity on launch
2. Onboarding — Product introduction and permissions
3. Home — Journey dashboard with search and quick actions
4. Search — Train and station discovery with filters
5. Train Details — Complete train information and route
6. Station Information — Station details and serving trains
7. Live Map — Train tracking map with bottom status sheet
8. Saved Journeys — Saved trains and recent searches
9. Settings — Language, theme, notifications, privacy
10. Admin — Railway data management (stations, trains, live, audit)

## Documentation

See `docs/` for the complete set of 26 documentation files per the development prompt.

## License

Private — RailBondhu is an original product. TrainKothai is used only as a research reference.
