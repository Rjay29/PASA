-- Pasa database schema (Supabase / Postgres)
-- Run in the Supabase dashboard: SQL Editor > New query > paste > Run.
-- Safe to re-run: objects are created only if missing and policies are recreated.

-- =========================================================================
-- Types
-- =========================================================================
do $$ begin
  create type public.listing_type as enum ('sell', 'swap', 'free');
exception when duplicate_object then null; end $$;

do $$ begin
  create type public.item_status as enum ('active', 'given', 'swapped', 'sold');
exception when duplicate_object then null; end $$;

-- =========================================================================
-- Shared trigger: keep updated_at current
-- =========================================================================
create or replace function public.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- =========================================================================
-- Profiles: one per user, made automatically at sign-up.
-- course and campus are plain text; the app's dropdowns decide the choices
-- (lib/core/constants/app_constants.dart).
-- =========================================================================
create table if not exists public.profiles (
  id          uuid primary key references auth.users (id) on delete cascade,
  email       text not null unique,
  full_name   text not null default '',
  course      text not null default '',
  year_level  text not null default '',
  campus      text not null default '',
  avatar_url  text,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

drop trigger if exists profiles_set_updated_at on public.profiles;
create trigger profiles_set_updated_at
  before update on public.profiles
  for each row execute function public.set_updated_at();

-- Creates the profile when a user signs up, and rejects non-school emails.
-- An error here cancels the whole sign-up.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  meta jsonb := coalesce(new.raw_user_meta_data, '{}'::jsonb);
begin
  if new.email is null
     or not (lower(new.email) like '%.edu' or lower(new.email) like '%.edu.ph') then
    raise exception 'Sign-up requires a school email ending in .edu or .edu.ph'
      using errcode = 'check_violation';
  end if;

  insert into public.profiles (id, email, full_name, course, year_level, campus)
  values (
    new.id,
    lower(new.email),
    coalesce(nullif(meta ->> 'full_name', ''), split_part(new.email, '@', 1)),
    coalesce(meta ->> 'course', ''),
    coalesce(meta ->> 'year_level', ''),
    coalesce(meta ->> 'campus', '')
  );
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- =========================================================================
-- Items
-- =========================================================================
create table if not exists public.items (
  id               uuid primary key default gen_random_uuid(),
  owner_id         uuid not null references public.profiles (id) on delete cascade,
  title            text not null check (char_length(trim(title)) between 1 and 120),
  description      text not null default '' check (char_length(description) <= 2000),
  category         text not null
                   check (category in ('Textbooks', 'Uniforms', 'Lab gowns', 'Calculators', 'Drafting tools', 'Others')),
  course           text not null,
  year_level       text not null,
  condition        text not null check (condition in ('New', 'Like new', 'Good', 'Fair')),
  listing_type     public.listing_type not null,
  price            numeric(10, 2) not null default 0 check (price >= 0),
  estimated_value  numeric(10, 2) not null default 0 check (estimated_value >= 0),
  -- What the owner wants in return. Only used when listing_type = 'swap'.
  swap_for         text check (char_length(swap_for) <= 200),
  status           public.item_status not null default 'active',
  photo_url        text,
  created_at       timestamptz not null default now(),
  updated_at       timestamptz not null default now(),
  constraint items_price_only_when_selling check (listing_type = 'sell' or price = 0),
  constraint items_swap_for_only_when_swapping check (swap_for is null or listing_type = 'swap')
);

create index if not exists items_status_created_idx on public.items (status, created_at desc);
create index if not exists items_owner_idx on public.items (owner_id);
create index if not exists items_course_year_idx on public.items (course, year_level);

drop trigger if exists items_set_updated_at on public.items;
create trigger items_set_updated_at
  before update on public.items
  for each row execute function public.set_updated_at();

-- =========================================================================
-- Saved items (the heart button)
-- =========================================================================
create table if not exists public.saved_items (
  user_id     uuid not null references public.profiles (id) on delete cascade,
  item_id     uuid not null references public.items (id) on delete cascade,
  created_at  timestamptz not null default now(),
  primary key (user_id, item_id)
);

create index if not exists saved_items_item_idx on public.saved_items (item_id);

-- =========================================================================
-- Conversations: one per item and buyer. The seller is the item's owner.
-- =========================================================================
create table if not exists public.conversations (
  id             uuid primary key default gen_random_uuid(),
  item_id        uuid not null references public.items (id) on delete cascade,
  buyer_id       uuid not null references public.profiles (id) on delete cascade,
  seller_id      uuid not null references public.profiles (id) on delete cascade,
  meetup         text,
  meetup_agreed  boolean not null default false,
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now(),
  unique (item_id, buyer_id),
  check (buyer_id <> seller_id)
);

create index if not exists conversations_buyer_idx on public.conversations (buyer_id);
create index if not exists conversations_seller_idx on public.conversations (seller_id);

drop trigger if exists conversations_set_updated_at on public.conversations;
create trigger conversations_set_updated_at
  before update on public.conversations
  for each row execute function public.set_updated_at();

-- =========================================================================
-- Messages
-- =========================================================================
create table if not exists public.messages (
  id               uuid primary key default gen_random_uuid(),
  conversation_id  uuid not null references public.conversations (id) on delete cascade,
  sender_id        uuid not null references public.profiles (id) on delete cascade,
  body             text not null check (char_length(trim(body)) between 1 and 2000),
  created_at       timestamptz not null default now()
);

create index if not exists messages_conversation_created_idx
  on public.messages (conversation_id, created_at);

-- Bump the conversation so chat lists can sort by latest activity.
create or replace function public.touch_conversation()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  update public.conversations set updated_at = now() where id = new.conversation_id;
  return new;
end;
$$;

drop trigger if exists messages_touch_conversation on public.messages;
create trigger messages_touch_conversation
  after insert on public.messages
  for each row execute function public.touch_conversation();

-- True if the current user is the buyer or seller in this chat.
-- Runs with owner rights so the messages rules don't loop back through the chat rules.
create or replace function public.is_conversation_participant(conv_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.conversations c
    where c.id = conv_id
      and (select auth.uid()) in (c.buyer_id, c.seller_id)
  );
$$;

-- =========================================================================
-- Row Level Security
-- Only signed-in users can read anything; users can only change their own rows.
-- =========================================================================
alter table public.profiles      enable row level security;
alter table public.items         enable row level security;
alter table public.saved_items   enable row level security;
alter table public.conversations enable row level security;
alter table public.messages      enable row level security;

-- profiles
drop policy if exists "profiles: signed-in users can read" on public.profiles;
create policy "profiles: signed-in users can read" on public.profiles
  for select to authenticated using (true);

drop policy if exists "profiles: users update their own" on public.profiles;
create policy "profiles: users update their own" on public.profiles
  for update to authenticated
  using ((select auth.uid()) = id)
  with check ((select auth.uid()) = id);

-- items (all signed-in users can read, so chats keep working after an item is sold)
drop policy if exists "items: signed-in users can read" on public.items;
create policy "items: signed-in users can read" on public.items
  for select to authenticated using (true);

drop policy if exists "items: users post as themselves" on public.items;
create policy "items: users post as themselves" on public.items
  for insert to authenticated with check ((select auth.uid()) = owner_id);

drop policy if exists "items: owners update" on public.items;
create policy "items: owners update" on public.items
  for update to authenticated
  using ((select auth.uid()) = owner_id)
  with check ((select auth.uid()) = owner_id);

drop policy if exists "items: owners delete" on public.items;
create policy "items: owners delete" on public.items
  for delete to authenticated using ((select auth.uid()) = owner_id);

-- saved_items
drop policy if exists "saved_items: users manage their own" on public.saved_items;
create policy "saved_items: users manage their own" on public.saved_items
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

-- conversations
drop policy if exists "conversations: participants read" on public.conversations;
create policy "conversations: participants read" on public.conversations
  for select to authenticated
  using ((select auth.uid()) in (buyer_id, seller_id));

drop policy if exists "conversations: buyers start with the owner" on public.conversations;
create policy "conversations: buyers start with the owner" on public.conversations
  for insert to authenticated
  with check (
    (select auth.uid()) = buyer_id
    and seller_id = (select i.owner_id from public.items i where i.id = item_id)
  );

drop policy if exists "conversations: participants update meetup" on public.conversations;
create policy "conversations: participants update meetup" on public.conversations
  for update to authenticated
  using ((select auth.uid()) in (buyer_id, seller_id))
  with check ((select auth.uid()) in (buyer_id, seller_id));

-- messages
drop policy if exists "messages: participants read" on public.messages;
create policy "messages: participants read" on public.messages
  for select to authenticated
  using (public.is_conversation_participant(conversation_id));

drop policy if exists "messages: participants send as themselves" on public.messages;
create policy "messages: participants send as themselves" on public.messages
  for insert to authenticated
  with check (
    (select auth.uid()) = sender_id
    and public.is_conversation_participant(conversation_id)
  );

-- =========================================================================
-- Storage: item photos. Anyone can view; users upload only to their own folder:
-- item-photos/<user id>/<file name>
-- =========================================================================
insert into storage.buckets (id, name, public)
values ('item-photos', 'item-photos', true)
on conflict (id) do nothing;

drop policy if exists "item-photos: public read" on storage.objects;
create policy "item-photos: public read" on storage.objects
  for select using (bucket_id = 'item-photos');

drop policy if exists "item-photos: users upload to own folder" on storage.objects;
create policy "item-photos: users upload to own folder" on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'item-photos'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

drop policy if exists "item-photos: users delete own files" on storage.objects;
create policy "item-photos: users delete own files" on storage.objects
  for delete to authenticated
  using (
    bucket_id = 'item-photos'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

-- =========================================================================
-- Realtime: push new chat messages to the app
-- =========================================================================
do $$ begin
  alter publication supabase_realtime add table public.messages;
exception when duplicate_object then null; end $$;

alter table public.conversations
  add column if not exists meetup_by uuid references public.profiles (id) on delete set null;

do $$ begin
  alter publication supabase_realtime add table public.conversations;
exception when duplicate_object then null; end $$;