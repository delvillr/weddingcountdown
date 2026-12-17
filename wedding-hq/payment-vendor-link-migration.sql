-- Wedding HQ payment-to-vendor link
-- Safe to run once; existing payment records remain unchanged.
alter table public.wedding_items
  add column if not exists vendor_id uuid references public.wedding_items(id) on delete set null;

create index if not exists wedding_items_vendor_id_idx
  on public.wedding_items(vendor_id);
