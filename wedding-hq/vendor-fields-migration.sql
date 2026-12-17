-- Wedding HQ vendor directory fields
-- Run once in Supabase > SQL Editor > New query.
-- Safe to re-run: each column is added only if it does not already exist.
alter table public.wedding_items
  add column if not exists vendor_category text not null default '',
  add column if not exists contact_name text not null default '',
  add column if not exists contact_phone text not null default '',
  add column if not exists contact_email text not null default '',
  add column if not exists contract_status text not null default 'not_started',
  add column if not exists contract_url text not null default '';
