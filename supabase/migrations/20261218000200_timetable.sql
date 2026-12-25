create table public.timetable_entries (
  id uuid primary key default gen_random_uuid(),
  section_id uuid not null references public.sections(id) on delete cascade,
  weekday smallint not null check (weekday between 1 and 5),
  start_time time not null,
  end_time time not null check (end_time > start_time),
  subject_name text not null check (btrim(subject_name) <> ''),
  subject_code text not null check (btrim(subject_code) <> ''),
  teacher_name text not null check (btrim(teacher_name) <> ''),
  room text not null check (btrim(room) <> ''),
  is_demo boolean not null default false,
  unique (section_id, weekday, start_time)
);

alter table public.timetable_entries enable row level security;
revoke all on public.timetable_entries from anon, authenticated;
grant select on public.timetable_entries to anon, authenticated;
create policy "Timetables are readable" on public.timetable_entries
  for select to anon, authenticated using (true);
