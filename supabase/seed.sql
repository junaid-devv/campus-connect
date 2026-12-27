-- Fictional demonstration records. Apply to a development project only.
insert into public.sections (batch, programme, code)
values ('FA24','BCS','BCS-5A'), ('FA24','BCS','BCS-5B'), ('FA24','BCS','BCS-5C')
on conflict (batch, programme, code) do nothing;

insert into public.timetable_entries
  (section_id, weekday, start_time, end_time, subject_name, subject_code, teacher_name, room, is_demo)
select section.id, sample.weekday, sample.starts_at, sample.ends_at,
       sample.subject, sample.code, sample.teacher, sample.room, true
from (values
  ('BCS-5A', 1, time '10:00', time '11:30', 'Mobile App Development', 'CSC350', 'Sample Instructor A', 'Lab 3'),
  ('BCS-5A', 1, time '11:45', time '13:15', 'Database Systems', 'CSC321', 'Sample Instructor B', 'B-204'),
  ('BCS-5A', 3, time '09:00', time '10:30', 'Operating Systems', 'CSC310', 'Sample Instructor C', 'B-105'),
  ('BCS-5B', 1, time '08:30', time '10:00', 'Data Structures', 'CSC210', 'Sample Instructor D', 'B-102'),
  ('BCS-5B', 1, time '10:00', time '11:30', 'Database Systems', 'CSC321', 'Sample Instructor B', 'B-204'),
  ('BCS-5B', 1, time '12:00', time '13:30', 'Operating Systems', 'CSC310', 'Sample Instructor C', 'B-105'),
  ('BCS-5B', 5, time '09:00', time '10:30', 'Mobile App Development', 'CSC350', 'Sample Instructor A', 'Lab 3')
) as sample(section_code, weekday, starts_at, ends_at, subject, code, teacher, room)
join public.sections section
  on section.batch = 'FA24' and section.programme = 'BCS' and section.code = sample.section_code
on conflict (section_id, weekday, start_time) do nothing;

insert into public.events (title, description, category, organiser, starts_at, venue, is_demo)
select demo.title, demo.description, demo.category, 'Sample Computing Society',
       now() + demo.offset_time, demo.venue, true
from (values
  ('Flutter Workshop', 'Practice building a campus app screen in a hands-on session.', 'Workshops', interval '5 days', 'Lab 3'),
  ('Career Talk', 'Discuss internship preparation and technical interview skills.', 'Seminars', interval '10 days', 'Seminar Hall')
) demo(title, description, category, offset_time, venue)
where not exists (
  select 1 from public.events event where event.title = demo.title and event.is_demo
);
