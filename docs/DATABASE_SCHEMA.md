# Database Schema: RailBondhu

## Source

`supabase/migrations/001_initial_schema.sql` — pushed to remote Supabase project `wphpwrmonefzixozpppq`.

## Extension

- `pgcrypto` — provides `gen_random_uuid()` for UUID primary keys

## Tables

### stations

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| id | uuid | PK, default gen_random_uuid() | Station primary key |
| name_en | text | NOT NULL | English station name |
| name_bn | text | NOT NULL | Bengali station name |
| code | text | NOT NULL, UNIQUE | Station code (e.g., DHA, CTG) |
| district | text | NOT NULL | District name |
| lat | double precision | NOT NULL | Latitude |
| lng | double precision | NOT NULL | Longitude |
| created_at | timestamptz | default now() | Creation timestamp |
| updated_at | timestamptz | default now() | Last update timestamp |

### trains

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| id | uuid | PK, default gen_random_uuid() | Train primary key |
| train_no | text | NOT NULL | Train number (e.g., 726) |
| name_en | text | NOT NULL | English train name |
| name_bn | text | NOT NULL | Bengali train name |
| category | text | NOT NULL, CHECK | Intercity / Express / Mail / Local |
| from_station_id | uuid | FK → stations.id | Origin station |
| to_station_id | uuid | FK → stations.id | Destination station |
| departure_time | text | NOT NULL | Scheduled departure |
| arrival_time | text | NOT NULL | Scheduled arrival |
| duration | text | NOT NULL | Journey duration |
| operating_days | text[] | NOT NULL, default '{}' | Days of operation |
| status | text | NOT NULL, CHECK | ontime / delayed / early / unknown |
| delay_minutes | integer | default 0, CHECK >= 0 | Delay in minutes |
| created_at | timestamptz | default now() | Creation timestamp |
| updated_at | timestamptz | default now() | Last update timestamp |

### train_stops

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| id | uuid | PK, default gen_random_uuid() | Stop primary key |
| train_id | uuid | FK → trains.id, ON DELETE CASCADE | Train reference |
| station_id | uuid | FK → stations.id | Station reference |
| sequence_order | integer | NOT NULL | Stop order in route |
| arrival_time | text | | Scheduled arrival |
| departure_time | text | | Scheduled departure |
| platform | text | | Platform number |
| created_at | timestamptz | default now() | Creation timestamp |
| updated_at | timestamptz | default now() | Last update timestamp |

Unique constraints: (train_id, station_id), (train_id, sequence_order)

### live_positions

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| id | uuid | PK, default gen_random_uuid() | Position primary key |
| train_id | uuid | FK → trains.id, ON DELETE CASCADE | Train reference |
| lat | double precision | NOT NULL | Latitude |
| lng | double precision | NOT NULL | Longitude |
| speed_kmh | double precision | | Speed in km/h |
| heading | double precision | | Direction in degrees |
| confidence | text | NOT NULL, CHECK | operator / passenger / estimated |
| source | text | NOT NULL, CHECK | operator / passenger / demo |
| updated_at | timestamptz | default now() | Last update |
| recorded_at | timestamptz | default now() | Record timestamp |

### saved_journeys

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| id | uuid | PK, default gen_random_uuid() | Saved journey primary key |
| user_id | uuid | FK → auth.users.id | User reference |
| train_id | uuid | FK → trains.id, ON DELETE SET NULL | Train reference |
| route_key | text | | Route identifier |
| alert_enabled | boolean | default true | Alert toggle |
| created_at | timestamptz | default now() | Creation timestamp |

Unique constraint: (user_id, train_id)

### admin_audit_log

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| id | uuid | PK, default gen_random_uuid() | Audit entry primary key |
| admin_id | uuid | FK → auth.users.id | Admin who performed action |
| action | text | NOT NULL | Action performed |
| table_name | text | NOT NULL | Table affected |
| record_id | uuid | | Record affected |
| old_values | jsonb | | Previous values |
| new_values | jsonb | | New values |
| created_at | timestamptz | default now() | Action timestamp |

## Views

### trains_with_stops

Joins trains with from/to stations, next stop, and latest live position. Used by the frontend for train search and details.

## Functions

### track_admin_action(p_action, p_table_name, p_record_id, p_old_values, p_new_values)

Inserts a row into `admin_audit_log`. Security definer — runs with the function owner's privileges.

## Indexes

- `idx_trains_from_to` — trains(from_station_id, to_station_id)
- `idx_trains_status` — trains(status)
- `idx_train_stops_train` — train_stops(train_id)
- `idx_train_stops_station` — train_stops(station_id)
- `idx_live_positions_train` — live_positions(train_id)
- `idx_live_positions_updated` — live_positions(updated_at)
- `idx_saved_journeys_user` — saved_journeys(user_id)
- `idx_admin_audit_created` — admin_audit_log(created_at)

## Row Level Security (RLS)

All tables have RLS enabled.

### Policies

| Table | Policy | Condition |
|-------|--------|-----------|
| stations | Stations are publicly readable | true (SELECT) |
| trains | Trains are publicly readable | true (SELECT) |
| train_stops | Train stops are publicly readable | true (SELECT) |
| live_positions | Live positions are publicly readable | true (SELECT) |
| saved_journeys | Users can view their own saved journeys | auth.uid() = user_id (SELECT) |
| saved_journeys | Users can insert their own saved journeys | auth.uid() = user_id (INSERT) |
| saved_journeys | Users can update their own saved journeys | auth.uid() = user_id (UPDATE) |
| saved_journeys | Users can delete their own saved journeys | auth.uid() = user_id (DELETE) |
| admin_audit_log | Admins can view audit log | auth.jwt() ->> 'role' = 'admin' (SELECT) |
| admin_audit_log | Service role can insert audit log | auth.jwt() ->> 'role' = 'service_role' (INSERT) |

## Known Limitations

1. No PostGIS extension — spatial queries use lat/lng double precision
2. No triggers for updated_at auto-update
3. No soft-delete pattern — records are hard-deleted
4. RLS policies for INSERT/UPDATE/DELETE on stations, trains, train_stops, live_positions are not defined (only SELECT is public)
