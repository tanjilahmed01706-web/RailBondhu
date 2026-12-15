# Threat Model: RailBondhu

## Assets

1. User saved journeys and preferences
2. Train and station data (public)
3. Live train positions (public/demo)
4. Admin audit log
5. Supabase anon key (client-side, public by design)

## Threats

### T1: Unauthorized access to admin functions
- **Threat:** Any user can navigate to /admin and view railway data
- **Impact:** Low (data is public), but admin actions could be abused
- **Mitigation:** Add admin authentication gate, role verification on frontend
- **Status:** Not implemented

### T2: Data tampering via Supabase client
- **Threat:** Malicious client could attempt INSERT/UPDATE/DELETE on public tables
- **Impact:** Medium (could corrupt train/station data)
- **Mitigation:** RLS policies restrict writes; only service_role can write
- **Status:** Partially implemented (READ policies only)

### T3: Saved journey data exposure
- **Threat:** User A could access User B's saved journeys
- **Impact:** Low (no personal data in saved journeys)
- **Mitigation:** RLS policy `auth.uid() = user_id`
- **Status:** Implemented (but auth not integrated)

### T4: Live position spoofing
- **Threat:** Fake live position reports could mislead users
- **Impact:** Medium (incorrect train tracking)
- **Mitigation:** Source field tracks demo/operator/passenger; confidence indicator
- **Status:** Partially implemented (source/confidence fields exist)

### T5: Secret exposure
- **Threat:** Supabase anon key committed to Git
- **Impact:** Low (anon key is public by design in Supabase)
- **Mitigation:** .env file, .env.example with placeholders
- **Status:** Implemented

### T6: Location privacy
- **Threat:** Passenger location collected without consent
- **Impact:** High (privacy violation)
- **Mitigation:** No location collection implemented; GPS not used
- **Status:** Not applicable (no location collection)

## Risk Matrix

| Threat | Likelihood | Impact | Risk Level | Status |
|--------|------------|--------|------------|--------|
| T1 Admin access | Medium | Low | Low | Not mitigated |
| T2 Data tampering | Low | Medium | Low | Partially mitigated |
| T3 Data exposure | Low | Low | Low | Mitigated (RLS) |
| T4 Position spoofing | Medium | Medium | Medium | Partially mitigated |
| T5 Secret exposure | Low | Low | Low | Mitigated |
| T6 Location privacy | Low | High | Low | Not applicable |

## Known Limitations

1. No threat monitoring or alerting
2. No penetration testing performed
3. No security audit completed
4. No incident response plan
