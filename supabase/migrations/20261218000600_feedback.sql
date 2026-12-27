create table public.feedback (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  category text not null check (category in ('Bug Report', 'Suggestion', 'Question', 'Other')),
  subject text not null check (length(btrim(subject)) between 3 and 120),
  message text not null check (length(btrim(message)) between 5 and 3000),
  status text not null default 'Pending' check (status in ('Pending', 'Reviewed', 'Resolved')),
  created_at timestamptz not null default now()
);
create index feedback_user_history_idx on public.feedback(user_id, created_at desc);
alter table public.feedback enable row level security;
revoke all on public.feedback from anon, authenticated;
grant select on public.feedback to authenticated;
grant insert (category, subject, message) on public.feedback to authenticated;
create policy "Submit own feedback" on public.feedback for insert to authenticated
  with check (user_id = (select auth.uid()) and status = 'Pending');
create policy "Read own feedback" on public.feedback for select to authenticated
  using (user_id = (select auth.uid()));
