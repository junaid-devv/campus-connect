create table public.events (
  id uuid primary key default gen_random_uuid(),
  title text not null check (btrim(title) <> ''),
  description text not null check (btrim(description) <> ''),
  category text not null check (category in
    ('Workshops', 'Seminars', 'Competitions', 'Sports', 'Society events', 'Other')),
  organiser text not null check (btrim(organiser) <> ''),
  starts_at timestamptz not null,
  venue text not null check (btrim(venue) <> ''),
  poster_path text,
  is_demo boolean not null default false,
  created_at timestamptz not null default now()
);
create index events_start_idx on public.events(starts_at);
alter table public.events enable row level security;
revoke all on public.events from anon, authenticated;
grant select on public.events to anon, authenticated;
create policy "Browse events" on public.events
  for select to anon, authenticated using (true);
