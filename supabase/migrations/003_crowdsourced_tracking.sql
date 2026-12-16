-- RailBondhu Crowdsourced GPS Reporting (§7)
-- Voluntary passenger-powered live tracking: opt-in sessions + validated GPS reports.

-- 1. Tracking sessions — one per journey a passenger chooses to share
create table public.tracking_sessions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete set null,
  train_id uuid references public.trains(id) on delete set null,
  route_key text, -- e.g. "dhaka-chittagong" when train unknown
  status text not null default 'active' check (status in ('active', 'stopped', 'expired')),
  started_at timestamptz default now(),
  stopped_at timestamptz,
  expires_at timestamptz,
  consent_version text not null default '1.0',
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

-- 2. GPS reports — voluntary passenger location reports
create table public.gps_reports (
  id uuid primary key default gen_random_uuid(),
  session_id uuid references public.tracking_sessions(id) on delete cascade,
  train_id uuid references public.trains(id) on delete set null,
  lat double precision not null,
  lng double precision not null,
  accuracy_meters double precision,
  speed_kmh double precision,
  heading_deg double precision,
  device_ts timestamptz not null, -- client-reported device timestamp
  received_at timestamptz default now(), -- server-received timestamp
  source text not null default 'passenger' check (source in ('passenger', 'operator', 'demo')),
  validation_status text not null default 'pending' check (validation_status in ('pending', 'accepted', 'rejected')),
  rejection_reason text,
  route_match_ok boolean default false,
  route_meters_off double precision,
  progress_estimate double precision check (progress_estimate >= 0 and progress_estimate <= 1),
  created_at timestamptz default now()
);

-- Indexes
create index idx_tracking_sessions_user on public.tracking_sessions(user_id);
create index idx_tracking_sessions_train on public.tracking_sessions(train_id);
create index idx_tracking_sessions_status on public.tracking_sessions(status);
create index idx_gps_reports_session on public.gps_reports(session_id);
create index idx_gps_reports_train on public.gps_reports(train_id);
create index idx_gps_reports_received on public.gps_reports(received_at);
create index idx_gps_reports_validation on public.gps_reports(validation_status);

-- Row Level Security
alter table public.tracking_sessions enable row level security;
alter table public.gps_reports enable row level security;

-- Sessions: users see their own; public read of active sessions (no precise trails)
create policy "Users can view their own tracking sessions"
  on public.tracking_sessions for select
  using (auth.uid() = user_id);

create policy "Users can insert their own tracking sessions"
  on public.tracking_sessions for insert
  with check (auth.uid() = user_id);

create policy "Users can update their own tracking sessions"
  on public.tracking_sessions for update
  using (auth.uid() = user_id);

create policy "Public can view active tracking sessions"
  on public.tracking_sessions for select
  using (status = 'active');

-- Reports: users see their own; service role writes validated reports; public read accepted reports only (aggregated, no individual trails)
create policy "Users can view their own GPS reports"
  on public.gps_reports for select
  using (auth.uid() = (select user_id from public.tracking_sessions ts where ts.id = session_id));

create policy "Authenticated can insert GPS reports"
  on public.gps_reports for insert
  with check (auth.uid() = (select user_id from public.tracking_sessions ts where ts.id = session_id));

create policy "Service role manages GPS reports"
  on public.gps_reports for all
  using (auth.jwt() ->> 'role' = 'service_role');

create policy "Public can view accepted GPS reports"
  on public.gps_reports for select
  using (validation_status = 'accepted');

grant all on public.tracking_sessions, public.gps_reports to authenticated;
grant select on public.tracking_sessions, public.gps_reports to anon;
