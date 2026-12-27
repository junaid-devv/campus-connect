create function public.browse_past_papers(p_search text, p_semester smallint, p_exam_type text)
returns setof public.past_papers
language sql stable security invoker set search_path = ''
as $$
  select paper.*
  from public.past_papers paper
  where paper.is_published
    and (p_semester is null or paper.semester = p_semester)
    and (p_exam_type is null or paper.exam_type = p_exam_type)
    and (
      strpos(lower(paper.subject_name), lower(coalesce(p_search, ''))) > 0
      or strpos(lower(paper.teacher_name), lower(coalesce(p_search, ''))) > 0
      or strpos(lower(paper.subject_code), lower(coalesce(p_search, ''))) > 0
    )
  order by paper.created_at desc, paper.id;
$$;
revoke all on function public.browse_past_papers(text,smallint,text) from public;
grant execute on function public.browse_past_papers(text,smallint,text) to anon, authenticated;
