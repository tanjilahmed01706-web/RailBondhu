# Backup and Recovery: RailBondhu

## Database Backups

Supabase provides automated backups for the project `wphpwrmonefzixozpppq`. Backup frequency and retention depend on the Supabase plan.

## Frontend Backups

The frontend is a static Vite build. Source code is in the Git repository. `dist/` is generated on build and not backed up separately.

## Recovery Procedures

### Database Recovery
1. Contact Supabase support for point-in-time recovery (if on paid plan)
2. Or restore from a manual `pg_dump` if one was taken
3. Re-run migrations: `supabase db push --remote --yes`

### Frontend Recovery
1. Clone the repository
2. Run `npm install`
3. Run `npm run build`
4. Deploy `dist/` to hosting

## Known Limitations

1. No manual `pg_dump` schedule
2. No point-in-time recovery tested
3. No disaster recovery runbook
4. No backup verification tests
5. No RTO/RPO defined
