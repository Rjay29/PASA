-- The app now offers only BSCS and BSIT. Move every profile and item that uses
-- another course onto one of these two, so nothing shows a course that's not in the list.
-- BSIS is closest to BSIT; every other course becomes BSCS.
-- Safe to re-run.

update public.profiles
set course = case when upper(course) in ('BSIT', 'BSIS') then 'BSIT' else 'BSCS' end
where course not in ('BSCS', 'BSIT')
  and course <> '';  -- leave blank courses blank

update public.items
set course = case when upper(course) in ('BSIT', 'BSIS') then 'BSIT' else 'BSCS' end
where course not in ('BSCS', 'BSIT');
