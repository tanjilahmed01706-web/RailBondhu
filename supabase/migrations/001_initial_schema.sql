-- RailBondhu Database Schema
-- Enables multi-language stations, trains, live positions, saved journeys, and admin audit

-- Enable UUID extension
create extension if not exists "pgcrypto";

-- 1. Stations table
create table public.stations (
  id uuid primary key default gen_random_uuid(),
  name_en text not null,
  name_bn text not null,
  code text not null unique,
  district text not null,
  lat double precision not null,
  lng double precision not null,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

-- 2. Trains table
create table public.trains (
  id uuid primary key default gen_random_uuid(),
  train_no text not null,
  name_en text not null,
  name_bn text not null,
  category text not null check (category in ('Intercity', 'Express', 'Mail', 'Local')),
  from_station_id uuid references public.stations(id),
  to_station_id uuid references public.stations(id),
  departure_time text not null,
  arrival_time text not null,
  duration text not null,
  operating_days text[] not null default '{}',
  status text not null default 'ontime' check (status in ('ontime', 'delayed', 'early', 'unknown')),
  delay_minutes integer default 0 check (delay_minutes >= 0),
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

-- 3. Train stops table
create table public.train_stops (
  id uuid primary key default uuid_generate_v4(),
  train_id uuid references public.trains(id) on delete cascade,
  station_id uuid references public.stations(id),
  sequence_order integer not null,
  arrival_time text,
  departure_time text,
  platform text,
  created_at timestamptz default now(),
  updated_at timestamptz default now(),
  unique (train_id, station_id),
  unique (train_id, sequence_order)
);

-- 4. Live positions table
create table public.live_positions (
  id uuid primary key default uuid_generate_v4(),
  train_id uuid references public.trains(id) on delete cascade,
  lat double precision not null,
  lng double precision not null,
  speed_kmh double precision,
  heading double precision,
  confidence text not null default 'estimated' check (confidence in ('operator', 'passenger', 'estimated')),
  source text not null default 'demo' check (source in ('operator', 'passenger', 'demo')),
  updated_at timestamptz default now(),
  recorded_at timestamptz default now()
);

-- 5. Saved journeys table
create table public.saved_journeys (
  id uuid primary key default uuid_generate_v4(),
  user_id uuid references auth.users(id) on delete cascade,
  train_id uuid references public.trains(id) on delete set null,
  route_key text,
  alert_enabled boolean default true,
  created_at timestamptz default now(),
  unique (user_id, train_id)
);

-- 6. Admin audit log table
create table public.admin_audit_log (
  id uuid primary key default uuid_generate_v4(),
  admin_id uuid references auth.users(id),
  action text not null,
  table_name text not null,
  record_id uuid,
  old_values jsonb,
  new_values jsonb,
  created_at timestamptz default now()
);

-- 7. Indexes for common queries
create index idx_trains_from_to on public.trains(from_station_id, to_station_id);
create index idx_trains_status on public.trains(status);
create index idx_train_stops_train on public.train_stops(train_id);
create index idx_train_stops_station on public.train_stops(station_id);
create index idx_live_positions_train on public.live_positions(train_id);
create index idx_live_positions_updated on public.live_positions(updated_at);
create index idx_saved_journeys_user on public.saved_journeys(user_id);
create index idx_admin_audit_created on public.admin_audit_log(created_at);

-- 8. Row Level Security
alter table public.stations enable row level security;
alter table public.trains enable row level security;
alter table public.train_stops enable row level security;
alter table public.live_positions enable row level security;
alter table public.saved_journeys enable row level security;
alter table public.admin_audit_log enable row level security;

-- Public read access for stations, trains, train_stops, live_positions
create policy "Stations are publicly readable"
  on public.stations for select
  using (true);

create policy "Trains are publicly readable"
  on public.trains for select
  using (true);

create policy "Train stops are publicly readable"
  on public.train_stops for select
  using (true);

create policy "Live positions are publicly readable"
  on public.live_positions for select
  using (true);

-- Saved journeys: users can only see their own
create policy "Users can view their own saved journeys"
  on public.saved_journeys for select
  using (auth.uid() = user_id);

create policy "Users can insert their own saved journeys"
  on public.saved_journeys for insert
  with check (auth.uid() = user_id);

create policy "Users can update their own saved journeys"
  on public.saved_journeys for update
  using (auth.uid() = user_id);

create policy "Users can delete their own saved journeys"
  on public.saved_journeys for delete
  using (auth.uid() = user_id);

-- Admin audit log: only admins can read, service role can insert
create policy "Admins can view audit log"
  on public.admin_audit_log for select
  using (auth.jwt() ->> 'role' = 'admin');

create policy "Service role can insert audit log"
  on public.admin_audit_log for insert
  with check (auth.jwt() ->> 'role' = 'service_role');

-- 9. View: trains with next stop and live info
create or replace view public.trains_with_stops as
select
  t.id as train_id,
  t.train_no,
  t.name_en,
  t.name_bn,
  t.category,
  fs.name_en as from_station_en,
  ts.name_en as to_station_en,
  t.departure_time,
  t.arrival_time,
  t.status,
  t.delay_minutes,
  s.name_en as next_station_en,
  lp.speed_kmh,
  lp.confidence,
  lp.source,
  lp.updated_at as live_updated_at
from public.trains t
join public.stations fs on t.from_station_id = fs.id
join public.stations ts on t.to_station_id = ts.id
left join lateral (
  select s.name_en
  from public.train_stops ts2
  join public.stations s on ts2.station_id = s.id
  where ts2.train_id = t.id
  order by ts2.sequence_order asc
  limit 1
) s on true
left join public.live_positions lp on lp.train_id = t.id;

-- 10. Function: track admin actions
create or replace function public.track_admin_action(
  p_action text,
  p_table_name text,
  p_record_id uuid,
  p_old_values jsonb,
  p_new_values jsonb
)
returns void
language plpgsql
security definer
as $$
begin
  insert into public.admin_audit_log (admin_id, action, table_name, record_id, old_values, new_values)
  values (auth.uid(), p_action, p_table_name, p_record_id, p_old_values, p_new_values);
end;
$$;

-- 11. Grant access to authenticated and anon roles
grant usage on schema public to anon, authenticated;
grant select on public.stations, public.trains, public.train_stops, public.live_positions, public.trains_with_stops to anon, authenticated;
grant all on public.saved_journeys to authenticated;
grant select, insert on public.admin_audit_log to authenticated;
