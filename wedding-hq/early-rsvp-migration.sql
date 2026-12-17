-- Wedding HQ: store preliminary Canva responses separately from formal RSVP tracking.
-- Run once in Supabase > SQL Editor > New query.
alter table public.wedding_items
  add column if not exists early_rsvp_status text
    check (early_rsvp_status is null or early_rsvp_status in ('yes','no','unsure')),
  add column if not exists early_rsvp_party_size integer
    check (early_rsvp_party_size is null or early_rsvp_party_size >= 1),
  add column if not exists early_rsvp_source text,
  add column if not exists early_rsvp_submitted_at text,
  add column if not exists early_rsvp_notes text;

