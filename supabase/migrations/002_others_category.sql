-- Adds 'Others' as an item category, for things that fit none of the five.
-- The old category check may have a different name in your database,
-- so drop every check on items that mentions category, then add the new one.
-- Safe to re-run.

do $$
declare c record;
begin
  for c in
    select conname from pg_constraint
    where conrelid = 'public.items'::regclass
      and contype = 'c'
      and pg_get_constraintdef(oid) ilike '%category%'
  loop
    execute format('alter table public.items drop constraint %I', c.conname);
  end loop;
end $$;

alter table public.items add constraint items_category_check
  check (category in ('Textbooks', 'Uniforms', 'Lab gowns', 'Calculators', 'Drafting tools', 'Others'));
