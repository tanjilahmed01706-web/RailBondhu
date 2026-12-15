# Deployment and Operations: RailBondhu

## Build

```bash
npm run build
```

Outputs to `dist/` — static files deployable to any static host.

## Deployment Targets (Not Yet Deployed)

| Target | Status | Notes |
|--------|--------|-------|
| Vercel | Not deployed | Recommended for static SPA |
| Netlify | Not deployed | Alternative static host |
| Supabase Hosting | Not deployed | Integrated with Supabase backend |
| Docker | Not containerized | No Dockerfile exists |

## Environment Variables (Production)

| Variable | Required | Source |
|----------|----------|--------|
| `VITE_SUPABASE_URL` | Yes | Supabase project settings |
| `VITE_SUPABASE_ANON_KEY` | Yes | Supabase project settings |

## Operations

- **Monitoring:** Not configured
- **Logging:** Browser console only
- **Error tracking:** Not configured (no Sentry, LogRocket, etc.)
- **Uptime monitoring:** Not configured
- **Database backups:** Supabase managed (automatic)
- **Rollback procedure:** Not documented

## Known Limitations

1. No CI/CD pipeline
2. No Dockerfile
3. No monitoring/alerting
4. No error tracking
5. No rollback procedure
6. Not yet deployed to production
