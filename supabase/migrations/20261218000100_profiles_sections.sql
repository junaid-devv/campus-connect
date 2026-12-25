create table public.sections (
  id uuid primary key default gen_random_uuid(),
  batch text not null check (batch ~ '^(FA|SP)[0-9]{2}$'),
  programme text not null check (programme ~ '^[A-Z]{2,8}$'),
  code text not null check (length(btrim(code)) between 2 and 24),
  unique (batch, programme, code),
  unique (id, batch, programme)
);

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null check (length(btrim(full_name)) between 2 and 100),
  registration_number text not null unique
    check (registration_number ~ '^(FA|SP)[0-9]{2}-[A-Z]{2,8}-[0-9]{2,6}$'),
  batch text generated always as (split_part(registration_number, '-', 1)) stored,
  programme text generated always as (split_part(registration_number, '-', 2)) stored,
  section_id uuid,
  created_at timestamptz not null default now(),
  foreign key (section_id, batch, programme)
    references public.sections(id, batch, programme)
);

create index profiles_section_idx on public.profiles(section_id);

alter table public.sections enable row level security;
alter table public.profiles enable row level security;
revoke all on public.sections, public.profiles from anon, authenticated;
grant select on public.sections to anon, authenticated;
grant select, insert on public.profiles to authenticated;
grant update (full_name, section_id) on public.profiles to authenticated;

create policy "Sections are readable" on public.sections
  for select to anon, authenticated using (true);
create policy "Read own profile" on public.profiles
  for select to authenticated using (id = (select auth.uid()));
create policy "Create own profile" on public.profiles
  for insert to authenticated with check (id = (select auth.uid()));
create policy "Edit own profile" on public.profiles
  for update to authenticated using (id = (select auth.uid()))
  with check (id = (select auth.uid()));

create function public.create_student_profile() returns trigger
language plpgsql security definer set search_path = ''
as $$
begin
  if new.raw_user_meta_data ? 'registration_number' then
    insert into public.profiles (id, full_name, registration_number)
    values (
      new.id,
      btrim(new.raw_user_meta_data ->> 'full_name'),
      upper(btrim(new.raw_user_meta_data ->> 'registration_number'))
    );
  end if;
  return new;
end;
$$;

revoke all on function public.create_student_profile() from public, anon, authenticated;

create trigger create_student_profile_after_signup
after insert on auth.users
for each row execute function public.create_student_profile();
