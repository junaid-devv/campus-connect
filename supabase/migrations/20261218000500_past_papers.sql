create table public.past_papers (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  subject_name text not null check (length(btrim(subject_name)) between 2 and 120),
  subject_code text not null check (length(btrim(subject_code)) between 2 and 24),
  semester smallint not null check (semester between 1 and 12),
  teacher_name text not null check (length(btrim(teacher_name)) between 2 and 100),
  exam_type text not null check (exam_type in ('Midterm', 'Final term', 'Quiz')),
  year smallint not null check (year between 1980 and 2100),
  description text not null default '' check (length(description) <= 1500),
  storage_path text not null unique
    check (storage_path = user_id::text || '/' || id::text || '.pdf'),
  is_published boolean not null default false,
  created_at timestamptz not null default now()
);
create index past_papers_feed_idx on public.past_papers(created_at desc) where is_published;
create index past_papers_user_idx on public.past_papers(user_id);
create index past_papers_filters_idx on public.past_papers(semester, exam_type)
  where is_published;

alter table public.past_papers enable row level security;
revoke all on public.past_papers from anon, authenticated;
grant select on public.past_papers to anon, authenticated;
grant insert, delete on public.past_papers to authenticated;
grant update (is_published) on public.past_papers to authenticated;
create policy "Browse published papers" on public.past_papers
  for select to anon, authenticated using (is_published);
create policy "Read own papers" on public.past_papers
  for select to authenticated using (user_id = (select auth.uid()));
create policy "Create own draft paper" on public.past_papers
  for insert to authenticated with check (user_id = (select auth.uid()) and not is_published);
create policy "Publish own paper" on public.past_papers
  for update to authenticated using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));
create policy "Delete own unpublished paper" on public.past_papers
  for delete to authenticated using (user_id = (select auth.uid()) and not is_published);
