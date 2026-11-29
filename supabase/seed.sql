-- Pasa demo data. Run AFTER schema.sql.
--
-- First create these users in the Supabase dashboard
-- (Authentication > Users > Add user > Create new user, tick "Auto Confirm User"):
--   lloyd@pasa.edu.ph
--   rjay@pasa.edu.ph
--   dhan@pasa.edu.ph
-- handle_new_user() normally creates their profiles; this script creates any that are
-- missing, fills in the details and adds demo items.
-- Safe to re-run: it replaces these users' items.

do $$
declare
  u1 uuid := (select id from auth.users where email = 'lloyd@pasa.edu.ph');
  u2 uuid := (select id from auth.users where email = 'rjay@pasa.edu.ph');
  u3 uuid := (select id from auth.users where email = 'dhan@pasa.edu.ph');
begin
  if u1 is null or u2 is null or u3 is null then
    raise exception 'Create lloyd, rjay and dhan@pasa.edu.ph in Authentication > Users first';
  end if;

  -- Profiles: create if missing, otherwise update
  insert into public.profiles (id, email, full_name, course, year_level, campus)
  values
    (u1, 'lloyd@pasa.edu.ph', 'Lloyd', 'BSCE', '4th year', 'Main campus'),
    (u2, 'rjay@pasa.edu.ph',  'Rjay',  'BSIT', '4th year', 'Main campus'),
    (u3, 'dhan@pasa.edu.ph',  'Dhan',  'BSIS', '3rd year', 'Main campus')
  on conflict (id) do update set
    full_name  = excluded.full_name,
    course     = excluded.course,
    year_level = excluded.year_level,
    campus     = excluded.campus;

  -- Items (replace any earlier demo items)
  delete from public.items where owner_id in (u1, u2, u3);

  insert into public.items
    (owner_id, title, description, category, course, year_level, condition, listing_type, price, estimated_value, swap_for)
  values
    (u1, 'Engineering drafting set', 'Complete set: T-square, triangles, compass, scale. Used for one semester.',
         'Drafting tools', 'BSCE', '1st year', 'Like new', 'free', 0, 1200, null),
    (u1, 'Lab gown (size M)', 'Washed and ironed. Name tag area is clean.',
         'Lab gowns', 'BSCE', '2nd year', 'Good', 'swap', 0, 400,
         'Lab gown size L, or a scientific calculator'),
    (u1, 'Surveying field book', 'Unused pages left, cover a bit worn.',
         'Textbooks', 'BSCE', '3rd year', 'Fair', 'sell', 80, 150, null),
    (u2, 'Calculus textbook (Stewart)', 'Few highlights in chapters 1 to 3. No torn pages.',
         'Textbooks', 'BSIT', '1st year', 'Good', 'sell', 350, 900, null),
    (u2, 'Casio fx-991EX', 'Works perfectly. Includes cover.',
         'Calculators', 'BSIT', '3rd year', 'Like new', 'sell', 600, 1300, null),
    (u2, 'Data Structures book', 'Latest edition, clean copy.',
         'Textbooks', 'BSCS', '2nd year', 'New', 'swap', 0, 1100,
         'Database Systems or Operating Systems textbook'),
    (u3, 'PE uniform set', 'Shirt and jogging pants, size L.',
         'Uniforms', 'BSBA', '1st year', 'Fair', 'free', 0, 500, null),
    (u3, 'Systems Analysis reviewer', 'Printed and bound, with answer keys.',
         'Textbooks', 'BSIS', '3rd year', 'Good', 'sell', 120, 250, null);
end $$;
