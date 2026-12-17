-- Wedding HQ cost confidence tracking
-- Run once in Supabase SQL Editor. Existing vendor amounts default to pending review.
alter table public.wedding_items
  add column if not exists cost_status text not null default 'pending'
  check (cost_status in ('pending', 'estimated', 'confirmed'));
