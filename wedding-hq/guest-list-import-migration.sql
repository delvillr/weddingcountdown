-- Wedding HQ: guest list fields for household-level records.
-- Run once in Supabase > SQL Editor > New query.
alter table public.wedding_items
  add column if not exists guest_count integer not null default 1
    check (guest_count >= 1),
  add column if not exists wedding_side text,
  add column if not exists relationship text;

