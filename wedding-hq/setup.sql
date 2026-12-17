-- Wedding HQ: secure Supabase setup
-- Run this entire script in Supabase -> SQL Editor -> New query.

create table if not exists public.weddings (
  id uuid primary key default gen_random_uuid(),
  name text not null default 'Ruby & Omar',
  wedding_date date not null default '2027-07-24',
  location text not null default 'Chinacates, Durango, Mexico',
  owner_id uuid not null references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);

create table if not exists public.wedding_members (
  wedding_id uuid not null references public.weddings(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null check (role in ('owner','viewer')),
  created_at timestamptz not null default now(),
  primary key (wedding_id, user_id)
);

create or replace function public.is_wedding_member(wid uuid)
returns boolean language sql stable security definer set search_path = public
as $$ select exists (select 1 from public.wedding_members m where m.wedding_id = wid and m.user_id = auth.uid()); $$;

create or replace function public.is_wedding_owner(wid uuid)
returns boolean language sql stable security definer set search_path = public
as $$ select exists (select 1 from public.wedding_members m where m.wedding_id = wid and m.user_id = auth.uid() and m.role = 'owner'); $$;

create or replace function public.add_wedding_owner()
returns trigger language plpgsql security definer set search_path = public
as $$ begin
  insert into public.wedding_members(wedding_id,user_id,role) values (new.id,new.owner_id,'owner');
  return new;
end; $$;

drop trigger if exists wedding_owner_membership on public.weddings;
create trigger wedding_owner_membership after insert on public.weddings
for each row execute function public.add_wedding_owner();

create table if not exists public.planner_items (
  id uuid primary key default gen_random_uuid(), wedding_id uuid not null references public.weddings(id) on delete cascade,
  title text not null, category text not null default 'General', status text not null default 'not_started',
  priority text not null default 'medium', due_date date, assigned_to text, notes text,
  created_at timestamptz not null default now()
);
create table if not exists public.vendors (
  id uuid primary key default gen_random_uuid(), wedding_id uuid not null references public.weddings(id) on delete cascade,
  name text not null, category text, status text not null default 'not_started', contact_name text,
  phone text, email text, quoted_total numeric(12,2), currency text not null default 'MXN',
  notes text, created_at timestamptz not null default now()
);
create table if not exists public.payments (
  id uuid primary key default gen_random_uuid(), wedding_id uuid not null references public.weddings(id) on delete cascade,
  vendor_id uuid references public.vendors(id) on delete set null, description text not null,
  amount numeric(12,2) not null, currency text not null default 'MXN', payment_date date,
  status text not null default 'planned', due_date date, notes text,
  created_at timestamptz not null default now()
);
create table if not exists public.guests (
  id uuid primary key default gen_random_uuid(), wedding_id uuid not null references public.weddings(id) on delete cascade,
  full_name text not null, household text, invited boolean not null default false,
  rsvp_status text not null default 'pending', party_size integer not null default 1,
  table_number text, notes text, created_at timestamptz not null default now()
);
create table if not exists public.padrinos (
  id uuid primary key default gen_random_uuid(), wedding_id uuid not null references public.weddings(id) on delete cascade,
  role_name text not null, names text, invited_by text, invitation_status text not null default 'not_asked',
  confirmation_status text not null default 'pending', notes text, created_at timestamptz not null default now()
);
create table if not exists public.wedding_notes (
  id uuid primary key default gen_random_uuid(), wedding_id uuid not null references public.weddings(id) on delete cascade,
  section text not null, title text not null, content text, created_at timestamptz not null default now()
);

alter table public.weddings enable row level security;
alter table public.wedding_members enable row level security;
alter table public.planner_items enable row level security;
alter table public.vendors enable row level security;
alter table public.payments enable row level security;
alter table public.guests enable row level security;
alter table public.padrinos enable row level security;
alter table public.wedding_notes enable row level security;

drop policy if exists "members can read weddings" on public.weddings;
create policy "members can read weddings" on public.weddings for select to authenticated using (public.is_wedding_member(id));
drop policy if exists "authenticated users can create own wedding" on public.weddings;
create policy "authenticated users can create own wedding" on public.weddings for insert to authenticated with check (owner_id = auth.uid());
drop policy if exists "owners can update wedding" on public.weddings;
create policy "owners can update wedding" on public.weddings for update to authenticated using (public.is_wedding_owner(id)) with check (public.is_wedding_owner(id));
drop policy if exists "owners can delete wedding" on public.weddings;
create policy "owners can delete wedding" on public.weddings for delete to authenticated using (public.is_wedding_owner(id));

drop policy if exists "members can read membership" on public.wedding_members;
create policy "members can read membership" on public.wedding_members for select to authenticated using (public.is_wedding_member(wedding_id));
drop policy if exists "owners can add members" on public.wedding_members;
create policy "owners can add members" on public.wedding_members for insert to authenticated with check (public.is_wedding_owner(wedding_id) and role = 'viewer');

-- All wedding records are visible to both members. Only the owner can change them.
do $$
declare t text;
begin
  foreach t in array array['planner_items','vendors','payments','guests','padrinos','wedding_notes'] loop
    execute format('drop policy if exists "members read %1$s" on public.%1$I', t);
    execute format('create policy "members read %1$s" on public.%1$I for select to authenticated using (public.is_wedding_member(wedding_id))', t);
    execute format('drop policy if exists "owner insert %1$s" on public.%1$I', t);
    execute format('create policy "owner insert %1$s" on public.%1$I for insert to authenticated with check (public.is_wedding_owner(wedding_id))', t);
    execute format('drop policy if exists "owner update %1$s" on public.%1$I', t);
    execute format('create policy "owner update %1$s" on public.%1$I for update to authenticated using (public.is_wedding_owner(wedding_id)) with check (public.is_wedding_owner(wedding_id))', t);
    execute format('drop policy if exists "owner delete %1$s" on public.%1$I', t);
    execute format('create policy "owner delete %1$s" on public.%1$I for delete to authenticated using (public.is_wedding_owner(wedding_id))', t);
  end loop;
end $$;

grant usage on schema public to authenticated;
grant select, insert, update, delete on public.weddings, public.wedding_members,
  public.planner_items, public.vendors, public.payments, public.guests, public.padrinos, public.wedding_notes to authenticated;
