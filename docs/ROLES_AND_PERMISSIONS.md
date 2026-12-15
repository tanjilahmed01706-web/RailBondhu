# Roles and Permissions: RailBondhu

## Current Roles

| Role | Description | Source |
|------|-------------|--------|
| `anon` | Unauthenticated user | Supabase Auth |
| `authenticated` | Logged-in user | Supabase Auth |
| `service_role` | Service account (bypasses RLS) | Supabase |
| `admin` | Application admin | Custom (JWT claim) |

## Role Hierarchy

```
service_role (bypasses all RLS)
    ↑
admin (can view audit log, manage data via RPC)
    ↑
authenticated (can manage own saved journeys)
    ↑
anon (public read access to stations, trains, stops, positions)
```

## Permissions by Table

| Table | anon | authenticated | admin | service_role |
|-------|------|---------------|-------|--------------|
| stations | SELECT | SELECT | SELECT | ALL |
| trains | SELECT | SELECT | SELECT | ALL |
| train_stops | SELECT | SELECT | SELECT | ALL |
| live_positions | SELECT | SELECT | SELECT | ALL |
| saved_journeys | — | SELECT/INSERT/UPDATE/DELETE (own) | — | ALL |
| admin_audit_log | — | — | SELECT | INSERT |

## Missing Permissions

1. **No INSERT/UPDATE/DELETE on stations, trains, train_stops, live_positions** for any role except service_role
2. **No admin role assignment mechanism** — no way to designate a user as admin
3. **No role-based UI** — admin screen is accessible without role verification
4. **No permission groups** — all-or-nothing access

## Known Limitations

1. Admin role is not enforced on the frontend
2. No user management interface
3. No role assignment workflow
4. No permission audit beyond admin_audit_log
