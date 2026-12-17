-- Wedding HQ private database setup
-- Run this entire script in Supabase > SQL Editor > New query.
-- It creates a private workspace with owner/viewer roles and row-level security.

create extension if not exists pgcrypto;

create table if not exists public.weddings (
  id uuid primary key default gen_random_uuid(),
  name text not null default 'Ruby & Omar',
  wedding_date date not null default '2027-07-24',
  location text not null default 'Chinacates, Durango, Mexico',
  created_at timestamptz not null default now()
);

create table if not exists public.wedding_members (
  wedding_id uuid not null references public.weddings(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null check (role in ('owner','viewer')),
  created_at timestamptz not null default now(),
  primary key (wedding_id, user_id)
);

create table if not exists public.wedding_items (
  id uuid primary key default gen_random_uuid(),
  wedding_id uuid not null references public.weddings(id) on delete cascade,
  section text not null check (section in ('task','vendor','payment','guest','padrino','note')),
  title text not null,
  details text not null default '',
  status text not null default 'not_started',
  amount numeric(12,2),
  currency text not null default 'MXN',
  due_date date,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists wedding_items_wedding_section_idx on public.wedding_items(wedding_id, section);

create or replace function public.is_wedding_member(target_wedding uuid)
returns boolean language sql stable security definer set search_path = public
as $$
  select exists (
    select 1 from public.wedding_members m
    where m.wedding_id = target_wedding and m.user_id = auth.uid()
  );
$$;

create or replace function public.is_wedding_owner(target_wedding uuid)
returns boolean language sql stable security definer set search_path = public
as $$
  select exists (
    select 1 from public.wedding_members m
    where m.wedding_id = target_wedding and m.user_id = auth.uid() and m.role = 'owner'
  );
$$;

create or replace function public.create_wedding_workspace()
returns uuid language plpgsql security definer set search_path = public
as $$
declare new_id uuid;
begin
  if auth.uid() is null then raise exception 'You must be signed in.'; end if;
  if exists (select 1 from public.wedding_members where user_id = auth.uid()) then
    raise exception 'This account already belongs to a wedding workspace.';
  end if;
  insert into public.weddings(name, wedding_date, location)
  values ('Ruby & Omar', '2027-07-24', 'Chinacates, Durango, Mexico')
  returning id into new_id;
  insert into public.wedding_members(wedding_id, user_id, role)
  values (new_id, auth.uid(), 'owner');
  return new_id;
end;
$$;

alter table public.weddings enable row level security;
alter table public.wedding_members enable row level security;
alter table public.wedding_items enable row level security;

drop policy if exists "Members can view their wedding" on public.weddings;
create policy "Members can view their wedding" on public.weddings
for select to authenticated using (public.is_wedding_member(id));

drop policy if exists "Owners can update their wedding" on public.weddings;
create policy "Owners can update their wedding" on public.weddings
for update to authenticated using (public.is_wedding_owner(id)) with check (public.is_wedding_owner(id));

drop policy if exists "Members can view workspace members" on public.wedding_members;
create policy "Members can view workspace members" on public.wedding_members
for select to authenticated using (public.is_wedding_member(wedding_id));

drop policy if exists "Owners can add workspace members" on public.wedding_members;
create policy "Owners can add workspace members" on public.wedding_members
for insert to authenticated with check (public.is_wedding_owner(wedding_id));

drop policy if exists "Owners can change workspace members" on public.wedding_members;
create policy "Owners can change workspace members" on public.wedding_members
for update to authenticated using (public.is_wedding_owner(wedding_id)) with check (public.is_wedding_owner(wedding_id));

drop policy if exists "Owners can remove workspace members" on public.wedding_members;
create policy "Owners can remove workspace members" on public.wedding_members
for delete to authenticated using (public.is_wedding_owner(wedding_id));

drop policy if exists "Members can view wedding items" on public.wedding_items;
create policy "Members can view wedding items" on public.wedding_items
for select to authenticated using (public.is_wedding_member(wedding_id));

drop policy if exists "Owners can add wedding items" on public.wedding_items;
create policy "Owners can add wedding items" on public.wedding_items
for insert to authenticated with check (public.is_wedding_owner(wedding_id));

drop policy if exists "Owners can update wedding items" on public.wedding_items;
create policy "Owners can update wedding items" on public.wedding_items
for update to authenticated using (public.is_wedding_owner(wedding_id)) with check (public.is_wedding_owner(wedding_id));

drop policy if exists "Owners can delete wedding items" on public.wedding_items;
create policy "Owners can delete wedding items" on public.wedding_items
for delete to authenticated using (public.is_wedding_owner(wedding_id));

grant usage on schema public to authenticated;
grant select, update on public.weddings to authenticated;
grant select, insert, update, delete on public.wedding_members to authenticated;
grant select, insert, update, delete on public.wedding_items to authenticated;
grant execute on function public.create_wedding_workspace() to authenticated;
grant execute on function public.is_wedding_member(uuid) to authenticated;
grant execute on function public.is_wedding_owner(uuid) to authenticated;

-- After Ruby signs up and creates the workspace, have Omar create his own account.
-- Then run the separate membership INSERT using his auth.users id and Ruby's wedding_id.
