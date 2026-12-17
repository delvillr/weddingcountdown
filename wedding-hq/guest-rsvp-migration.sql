-- Wedding HQ: household invitation, RSVP, and seating tracking.
-- Run once in Supabase > SQL Editor > New query.
alter table public.wedding_items
  add column if not exists invitation_status text not null default 'not_sent'
    check (invitation_status in ('not_sent','save_the_date_sent','invitation_sent')),
  add column if not exists rsvp_status text not null default 'not_requested'
    check (rsvp_status in ('not_requested','pending','yes','no','unsure')),
  add column if not exists confirmed_guest_count integer
    check (confirmed_guest_count is null or confirmed_guest_count >= 0),
  add column if not exists rsvp_date date,
  add column if not exists table_assignment text;
