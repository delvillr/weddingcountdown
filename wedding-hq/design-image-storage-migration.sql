-- Wedding HQ: private design inspiration image storage
-- Run once in Supabase SQL Editor after the original Wedding HQ setup.

alter table public.wedding_items
  add column if not exists image_paths jsonb not null default '[]'::jsonb;

do $$
begin
  if not exists (
    select 1 from pg_constraint
    where conname = 'wedding_items_image_paths_is_array'
      and conrelid = 'public.wedding_items'::regclass
  ) then
    alter table public.wedding_items
      add constraint wedding_items_image_paths_is_array
      check (jsonb_typeof(image_paths) = 'array');
  end if;
end $$;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'wedding-design-images',
  'wedding-design-images',
  false,
  10485760,
  array['image/jpeg','image/png','image/webp','image/gif']
)
on conflict (id) do update
set public = false,
    file_size_limit = 10485760,
    allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "Wedding members can view design images" on storage.objects;
create policy "Wedding members can view design images"
on storage.objects for select to authenticated
using (
  bucket_id = 'wedding-design-images'
  and public.is_wedding_member((storage.foldername(name))[1]::uuid)
);

drop policy if exists "Wedding owners can upload design images" on storage.objects;
create policy "Wedding owners can upload design images"
on storage.objects for insert to authenticated
with check (
  bucket_id = 'wedding-design-images'
  and public.is_wedding_owner((storage.foldername(name))[1]::uuid)
);

drop policy if exists "Wedding owners can update design images" on storage.objects;
create policy "Wedding owners can update design images"
on storage.objects for update to authenticated
using (
  bucket_id = 'wedding-design-images'
  and public.is_wedding_owner((storage.foldername(name))[1]::uuid)
)
with check (
  bucket_id = 'wedding-design-images'
  and public.is_wedding_owner((storage.foldername(name))[1]::uuid)
);

drop policy if exists "Wedding owners can delete design images" on storage.objects;
create policy "Wedding owners can delete design images"
on storage.objects for delete to authenticated
using (
  bucket_id = 'wedding-design-images'
  and public.is_wedding_owner((storage.foldername(name))[1]::uuid)
);
