create function public.browse_lost_found(p_search text, p_type text, p_category text)
returns setof public.lost_found_items
language sql stable security invoker set search_path = ''
as $$
  select item.*
  from public.lost_found_items item
  where (p_type is null or item.item_type = p_type)
    and (p_category is null or item.category = p_category)
    and (
      strpos(lower(item.title), lower(coalesce(p_search, ''))) > 0
      or strpos(lower(item.description), lower(coalesce(p_search, ''))) > 0
    )
  order by item.created_at desc, item.id;
$$;
revoke all on function public.browse_lost_found(text,text,text) from public;
grant execute on function public.browse_lost_found(text,text,text) to anon, authenticated;
