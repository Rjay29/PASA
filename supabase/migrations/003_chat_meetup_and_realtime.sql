alter table public.conversations
  add column if not exists meetup_by uuid references public.profiles (id) on delete set null;

do $$ begin
  alter publication supabase_realtime add table public.conversations;
exception when duplicate_object then null; end $$;