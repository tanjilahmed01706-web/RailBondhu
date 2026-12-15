# Admin Dashboard: RailBondhu

## Status

**Implemented.** The `AdminDashboardScreen` component exists in `src/screens.tsx` and is routed at `screen === 'admin'` in `src/main.tsx`.

## Tabs

| Tab | Description | Data Source |
|-----|-------------|-------------|
| Stations | View all stations | `supabase.from('stations')` |
| Trains | View all trains | `supabase.from('trains')` |
| Live | View active train positions | `supabase.from('live_positions')` |
| Audit | View admin audit log | `supabase.from('admin_audit_log')` |

## Features Implemented

- View stations with bilingual names, codes, districts
- View trains with numbers, categories, status
- View live positions with coordinates, speed, confidence
- View audit log with actions, tables, timestamps
- `track_admin_action` RPC for recording admin actions

## Features Not Yet Implemented

| Feature | Status | Notes |
|---------|--------|-------|
| Create station | Not implemented | No insert UI |
| Edit station | Not implemented | No update UI |
| Delete station | Not implemented | No delete UI |
| Create train | Not implemented | No insert UI |
| Edit train status/delay | Not implemented | No update UI |
| Archive train | Not implemented | No archive UI |
| Route management | Not implemented | No route CRUD |
| Timetable management | Not implemented | No import/publish workflow |
| User management | Not implemented | No user CRUD |
| Role management | Not implemented | No role CRUD |
| System monitoring | Not implemented | No health/queue views |
| Admin authentication gate | Not implemented | No role check on /admin route |

## Security

- RLS policy: `auth.jwt() ->> 'role' = 'admin'` for SELECT on `admin_audit_log`
- No admin authentication gate on the frontend route — anyone can navigate to `/admin`
- `track_admin_action` is security definer — runs with function owner privileges

## Known Limitations

1. No admin login or role verification
2. No CRUD operations (read-only view only)
3. No route/timetable management
4. No system monitoring
5. No audit log filtering or search
