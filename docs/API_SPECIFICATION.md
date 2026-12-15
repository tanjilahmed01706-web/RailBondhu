# API Specification: RailBondhu

## Status

**Not implemented as a standalone API.** The frontend uses Supabase client directly (PostgreSQL over REST via Supabase JS client). No separate REST API server exists.

## Current Data Access Pattern

The React frontend calls Supabase directly:

```typescript
import { supabase } from './lib/supabase';

// Fetch trains
const { data, error } = await supabase
  .from('trains_with_stops')
  .select('*')
  .ilike('from_station_en', '%Dhaka%');

// Insert live position
const { error } = await supabase
  .from('live_positions')
  .insert({ train_id, lat, lng, speed_kmh, confidence, source });
```

## Planned API Endpoints (If a separate API is built)

| Endpoint | Method | Description | Auth |
|----------|--------|-------------|------|
| `/api/v1/stations` | GET | List/search stations | Public |
| `/api/v1/stations/:id` | GET | Station details | Public |
| `/api/v1/trains` | GET | List/search trains | Public |
| `/api/v1/trains/:id` | GET | Train details | Public |
| `/api/v1/trains/:id/stops` | GET | Train stops | Public |
| `/api/v1/live-positions` | GET | Current train positions | Public |
| `/api/v1/gps-reports` | POST | Submit GPS report | Authenticated |
| `/api/v1/saved-journeys` | GET/POST | User's saved journeys | Authenticated |
| `/api/v1/admin/stations` | GET/POST/PUT/DELETE | Manage stations | Admin |
| `/api/v1/admin/trains` | GET/POST/PUT/DELETE | Manage trains | Admin |
| `/api/v1/health` | GET | Health check | Public |

## Response Envelope (Planned)

```json
{
  "data": [...],
  "error": null,
  "meta": {
    "page": 1,
    "per_page": 20,
    "total": 100
  }
}
```

## Real-Time

Supabase Realtime is available but not yet wired. Planned for live position updates on the tracking map.

## Known Limitations

1. No standalone API server — direct Supabase client access
2. No API versioning
3. No pagination on most queries
4. No rate limiting
5. No OpenAPI/Swagger specification
