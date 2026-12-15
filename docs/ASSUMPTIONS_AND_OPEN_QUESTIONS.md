# Assumptions and Open Questions

## Assumptions

### Data Assumptions
1. **No verified live Bangladesh Railway API** — All train/station data is demo sample data, clearly labelled "Demo data — not live" in the UI
2. **Station coordinates** from TrainKothai's `stations_v1.json` are accurate enough for RailBondhu's map display
3. **Rail line polylines** from TrainKothai's `rail_lines_v1.json` can be decoded and used for route visualization
4. **Train categories** (Intercity, Express, Mail, Local) match Bangladesh Railway's official classification
5. **Operating days** follow a weekly pattern (Sat–Fri)

### Technical Assumptions
1. **Supabase project** `wphpwrmonefzixozpppq` is accessible with the provided anon key
2. **pgcrypto extension** is available on the Supabase project for `gen_random_uuid()`
3. **React 18 + Vite 6** stack is appropriate for the target audience (web-first, mobile-responsive)
4. **Leaflet v1.9.4** is sufficient for map rendering with train markers
5. **localStorage** is acceptable for persisting theme, language, and saved journeys (no auth yet)

### Design Assumptions
1. **Phone frame UI** (375px width) matches the target mobile experience
2. **Navy/teal color scheme** is appropriate for a Bangladesh railway app
3. **Poppins + Noto Sans Bengali + Inter** fonts cover en/bn typography needs

## Open Questions

### Data & API
1. **Live train data source**: What is the authoritative source for real-time Bangladesh Railway train positions? (Bangladesh Railway API? Third-party? Crowdsourced?)
2. **Station code mapping**: Do TrainKothai's station codes (DA, DAZ, JBP, etc.) match official Bangladesh Railway codes?
3. **Train numbering**: Are TrainKothai's train numbers (726, 709, 753, etc.) official Bangladesh Railway numbers?
4. **Data freshness**: How often should live positions be updated? (Every minute? Every 5 minutes?)
5. **Offline mode**: Should the app work completely offline with cached data?

### Supabase & Backend
6. **Authentication**: Will users need accounts? (Currently no auth in screens, but `saved_journeys` table references `auth.users`)
7. **RLS policies**: Are the current RLS policies sufficient for production use?
8. **Realtime**: Should live positions use Supabase Realtime channels or polling?
9. **Admin roles**: How are admin users identified? (JWT role claim = 'admin'?)
10. **Migration push**: Has the Supabase migration been pushed to the remote project? (Currently local only)

### Features
11. **Admin dashboard**: What specific CRUD operations does the admin need? (Stations, trains, stops, live positions, audit log?)
12. **Notifications**: Push notifications for delays? In-app only?
13. **Saved journeys**: Are these tied to authenticated users or localStorage?
14. **Search filters**: Filter by category, status, departure time range?
15. **Route favorites**: Save favorite routes vs. save individual trains?

### i18n
16. **Bengali completeness**: Are all UI strings translated to Bengali?
17. **RTL support**: Bengali is not RTL, but are there any layout considerations?
18. **Date formatting**: Bengali vs. English date formats?

### Deployment
19. **Hosting**: Where will the Vite build be deployed? (Vercel? Netlify? Supabase Hosting?)
20. **Domain**: Custom domain for railbondhu.app?
21. **Analytics**: What analytics should be tracked? (User flows, search patterns, errors?)