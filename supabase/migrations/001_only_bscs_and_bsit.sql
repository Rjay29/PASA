-- The app now offers only BSCS, BSIT and Other (and "All courses" for items).
-- Move every profile and item that uses another course onto BSCS or BSIT,
-- so nothing shows a course that's not in the list.
-- BSIS is closest to BSIT; every other old course becomes BSCS.
-- Safe to re-run.

update public.profiles
set course = case when upper(course) in ('BSIT', 'BSIS') then 'BSIT' else 'BSCS' end
where course not in ('BSCS', 'BSIT', 'Other')
  and course <> '';  -- leave blank courses blank

update public.items
set course = case when upper(course) in ('BSIT', 'BSIS') then 'BSIT' else 'BSCS' end
where course not in ('BSCS', 'BSIT', 'Other', 'All courses');
