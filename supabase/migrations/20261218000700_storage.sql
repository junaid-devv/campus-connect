insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values
  ('lost-found-images', 'lost-found-images', false, 5242880, array['image/jpeg','image/png','image/webp']),
  ('event-posters', 'event-posters', true, 5242880, array['image/jpeg','image/png','image/webp']),
  ('past-paper-pdfs', 'past-paper-pdfs', false, 10485760, array['application/pdf']);

create policy "Read images belonging to visible lost and found items" on storage.objects
  for select to anon, authenticated using (
    bucket_id = 'lost-found-images' and exists (
      select 1 from public.lost_found_items item where item.image_path = objects.name
    )
  );

create policy "Students upload images to their own folder" on storage.objects
  for insert to authenticated with check (
    bucket_id = 'lost-found-images' and (storage.foldername(name))[1] = (select auth.uid())::text
  );

create policy "Students read their own unlinked images" on storage.objects
  for select to authenticated using (
    bucket_id = 'lost-found-images' and (storage.foldername(name))[1] = (select auth.uid())::text
  );

create policy "Students remove their own unlinked images" on storage.objects
  for delete to authenticated using (
    bucket_id = 'lost-found-images' and (storage.foldername(name))[1] = (select auth.uid())::text
    and not exists (select 1 from public.lost_found_items item where item.image_path = objects.name)
  );

create policy "Students read published PDFs and their own drafts" on storage.objects
  for select to authenticated using (
    bucket_id = 'past-paper-pdfs' and exists (
      select 1 from public.past_papers paper where paper.storage_path = objects.name
    )
  );

create policy "Students upload PDFs for their own drafts" on storage.objects
  for insert to authenticated with check (
    bucket_id = 'past-paper-pdfs' and exists (
      select 1 from public.past_papers paper where paper.storage_path = objects.name
        and paper.user_id = (select auth.uid()) and not paper.is_published
    )
  );

create policy "Students remove PDFs for their own drafts" on storage.objects
  for delete to authenticated using (
    bucket_id = 'past-paper-pdfs' and exists (
      select 1 from public.past_papers paper where paper.storage_path = objects.name
        and paper.user_id = (select auth.uid()) and not paper.is_published
    )
  );

create function public.check_published_pdf() returns trigger
language plpgsql security definer set search_path = ''
as $$
begin
  if new.is_published and not exists (
    select 1 from storage.objects
    where bucket_id = 'past-paper-pdfs' and name = new.storage_path
  ) then
    raise exception 'Upload the PDF before publishing' using errcode = '23514';
  end if;
  return new;
end;
$$;
revoke all on function public.check_published_pdf() from public, anon, authenticated;
create trigger check_published_pdf before insert or update of is_published
  on public.past_papers for each row execute function public.check_published_pdf();
