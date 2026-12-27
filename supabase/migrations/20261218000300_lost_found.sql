create table public.lost_found_items (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  title text not null check (length(btrim(title)) between 3 and 120),
  description text not null check (length(btrim(description)) between 5 and 2000),
  item_type text not null check (item_type in ('Lost', 'Found')),
  category text not null
    check (category in ('Student ID cards', 'Electronics', 'Books', 'Accessories', 'Other')),
  location text not null check (length(btrim(location)) between 2 and 150),
  item_date date not null,
  image_path text,
  status text not null default 'Open' check (status in ('Open', 'Resolved')),
  created_at timestamptz not null default now(),
  check (image_path is null or split_part(image_path, '/', 1) = user_id::text)
);

create table public.lost_found_contacts (
  item_id uuid primary key references public.lost_found_items(id) on delete cascade,
  contact text not null check (length(btrim(contact)) between 5 and 150)
);

create index lost_found_feed_idx on public.lost_found_items(created_at desc);
create index lost_found_user_idx on public.lost_found_items(user_id);
create index lost_found_image_idx on public.lost_found_items(image_path)
  where image_path is not null;

alter table public.lost_found_items enable row level security;
alter table public.lost_found_contacts enable row level security;
revoke all on public.lost_found_items, public.lost_found_contacts from anon, authenticated;
grant select on public.lost_found_items to anon, authenticated;
grant select on public.lost_found_contacts to authenticated;
grant delete on public.lost_found_items to authenticated;
grant update (status) on public.lost_found_items to authenticated;

create policy "Browse lost and found" on public.lost_found_items
  for select to anon, authenticated using (true);
create policy "Update status of own item" on public.lost_found_items
  for update to authenticated using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));
create policy "Delete own item" on public.lost_found_items
  for delete to authenticated using (user_id = (select auth.uid()));
create policy "Students can read private contacts" on public.lost_found_contacts
  for select to authenticated using ((select auth.uid()) is not null);

-- The item and its required contact are written in the same transaction.
create function public.save_lost_found_item(
  p_id uuid, p_title text, p_description text, p_type text, p_category text,
  p_location text, p_item_date date, p_image_path text, p_contact text
) returns uuid
language plpgsql security definer set search_path = ''
as $$
declare
  student_id uuid := auth.uid();
  saved_id uuid;
begin
  if student_id is null then
    raise exception 'Sign in required' using errcode = '42501';
  end if;
  insert into public.lost_found_items
    (id, user_id, title, description, item_type, category, location, item_date, image_path)
  values (p_id, student_id, btrim(p_title), btrim(p_description), p_type, p_category,
          btrim(p_location), p_item_date, p_image_path)
  on conflict (id) do update set
    title = excluded.title, description = excluded.description,
    item_type = excluded.item_type, category = excluded.category,
    location = excluded.location, item_date = excluded.item_date,
    image_path = excluded.image_path
  where lost_found_items.user_id = student_id
  returning id into saved_id;
  if saved_id is null then
    raise exception 'You do not own this item' using errcode = '42501';
  end if;
  insert into public.lost_found_contacts (item_id, contact)
  values (saved_id, btrim(p_contact))
  on conflict (item_id) do update set contact = excluded.contact;
  return saved_id;
end;
$$;
revoke all on function public.save_lost_found_item(uuid,text,text,text,text,text,date,text,text)
  from public, anon, authenticated;
grant execute on function public.save_lost_found_item(uuid,text,text,text,text,text,date,text,text)
  to authenticated;
