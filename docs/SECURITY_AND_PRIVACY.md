# Security and Privacy: RailBondhu

## Security Measures Implemented

### Database
- Row Level Security (RLS) enabled on all 6 tables
- Public read access for stations, trains, train_stops, live_positions
- User-scoped access for saved_journeys (auth.uid() = user_id)
- Admin-scoped access for admin_audit_log (role = 'admin')
- Service role insert for audit log
- `pgcrypto` extension for `gen_random_uuid()` UUIDs
- Foreign key constraints on all relationships
- Check constraints on category, status, confidence, source fields

### Frontend
- Environment variables for Supabase URL and anon key (not hardcoded)
- No service-role key in client code
- localStorage persistence for app state (theme, language, saved IDs)
- No sensitive data in localStorage

## Security Measures Not Yet Implemented

| Measure | Status | Notes |
|---------|--------|-------|
| Supabase Auth integration | Not implemented | Guest user model only |
| Admin authentication gate | Not implemented | /admin route accessible to all |
| Rate limiting | Not implemented | No API rate limiting |
| Input validation | Partial | Supabase check constraints only |
| HTTPS enforcement | Depends on host | Supabase provides HTTPS |
| Dependency vulnerability checks | Not implemented | No `npm audit` run |
| Secret scanning | Not implemented | No pre-commit hooks |
| Database backups | Not implemented | Supabase managed backups |
| Audit log for all admin actions | Partial | `track_admin_action` exists but not wired |

## Privacy

### Data Collected
- App preferences (language, theme, notifications) — stored in localStorage
- Saved journeys — stored in Supabase `saved_journeys` table (requires auth)
- Recent searches — stored in localStorage
- No personal data collected (no accounts, no email, no phone)
- No location data collected (GPS not used for passenger tracking)

### Data Sharing
- No data shared with third parties
- No analytics integrated
- No advertising

### Data Retention
- localStorage: persists until cleared by user
- Supabase saved_journeys: persists until deleted by user
- No automatic deletion policy implemented

## Known Limitations

1. No user authentication — saved_journeys RLS references auth.users but no sign-in exists
2. No admin role verification — anyone can access /admin
3. No rate limiting on Supabase queries
4. No data export/deletion endpoint
5. No privacy policy page
6. No terms of service

## Compliance

- Bangladesh data protection: Not yet reviewed with local counsel
- GDPR: Not applicable (no EU users targeted)
- Platform policies: Not yet reviewed
