-- Wedding HQ: load the planning details already discussed.
-- Run this once in Supabase > SQL Editor > New query.
-- The function only seeds a workspace that currently has no planning items.
create or replace function public.seed_initial_wedding_data()
returns integer
language plpgsql
security definer
set search_path = public
as $$
declare
  wid uuid;
  inserted_count integer := 0;
begin
  select m.wedding_id into wid
  from public.wedding_members m
  where m.user_id = auth.uid() and m.role = 'owner'
  limit 1;

  if wid is null then
    raise exception 'Only the wedding workspace owner can load the starter data.';
  end if;

  if exists (select 1 from public.wedding_items where wedding_id = wid) then
    return 0;
  end if;

  insert into public.wedding_items
    (wedding_id, section, title, details, status, amount, currency, sort_order)
  values
  (wid,'vendor','Mariachi','Booked · 3 hours · Travel to Chinacates included. Total MXN $20,400; deposit paid MXN $10,200 (50%); balance MXN $10,200.','booked',20400,'MXN',10),
  (wid,'payment','Mariachi deposit','Paid · 50% deposit on total MXN $20,400. Remaining balance MXN $10,200.','paid',10200,'MXN',10),
  (wid,'vendor','Banda','Booked. Deposit paid MXN $15,000; remaining balance MXN $27,500. Total MXN $42,500.','booked',42500,'MXN',20),
  (wid,'payment','Banda deposit','Paid deposit MXN $15,000. Remaining balance MXN $27,500.','paid',15000,'MXN',20),
  (wid,'vendor','Hair & makeup · Artist 1','Booked for bride and bridal group. MXN $1,000 deposit paid for bride only. Additional people/pricing to confirm in January 2027.','booked',1000,'MXN',30),
  (wid,'payment','Artist 1 deposit','Paid for bride’s service only. Total package and remaining balance TBD.','paid',1000,'MXN',30),
  (wid,'vendor','Hair & makeup · Artist 2','Booked for July 24, 2027. Nine spaces reserved (bridesmaids and two additional spots).','booked',4500,'MXN',40),
  (wid,'payment','Artist 2 deposit','Deposit paid MXN $4,500. Total price and remaining balance TBD.','paid',4500,'MXN',40),
  (wid,'vendor','Wedding venue','Booked.','booked',null,'MXN',50),
  (wid,'vendor','Photographer / videographer','Booked.','booked',null,'MXN',60),
  (wid,'vendor','Dinner catering','Booked. Servers for dinner and cocktail hour still need to be arranged.','booked',null,'MXN',70),
  (wid,'vendor','Decor','Booked. Rental selections and final details still being confirmed.','booked',null,'MXN',80),
  (wid,'vendor','Portable restroom trailer','Booked. Total MXN $7,500; deposit paid MXN $3,000; remaining balance MXN $4,500.','booked',7500,'MXN',90),
  (wid,'payment','Portable restroom deposit','Paid deposit MXN $3,000; remaining MXN $4,500.','paid',3000,'MXN',90),
  (wid,'vendor','Musician stage','Confirmed, not yet deposited. Total MXN $40,000.','booked',40000,'MXN',100),
  (wid,'payment','Musician stage balance','No deposit recorded; full MXN $40,000 outstanding.','not_started',40000,'MXN',100),
  (wid,'vendor','Tornaboda venue','Confirmed for July 25, 2027. Deposit paid MXN $4,000; total and remaining balance TBD.','booked',4000,'MXN',110),
  (wid,'payment','Tornaboda venue deposit','Paid deposit MXN $4,000. Total cost and remaining balance TBD.','paid',4000,'MXN',110),
  (wid,'vendor','Barbacoa cook','Selected. Total MXN $5,000; no deposit paid yet.','not_started',5000,'MXN',120),
  (wid,'payment','Barbacoa cook','Total MXN $5,000; unpaid.','not_started',5000,'MXN',120),
  (wid,'vendor','Roof decor','Estimate approximately MXN $48,000 including setup, installation, and removal. Not fully confirmed; no deposit recorded.','not_started',48000,'MXN',130),
  (wid,'task','Confirm church and Mass time','Two church options. Mass times expected to become available January/February 2027.','not_started',null,'MXN',10),
  (wid,'task','Find a church choir (coro)','Find a proper coro for the Mass; violinist desired for the bridal entrance. Confirm church requirements.','not_started',null,'MXN',20),
  (wid,'task','Arrange dinner and cocktail-hour servers','Ask caterer whether servers are included or recommended; confirm staffing and cost for approximately 200 guests.','not_started',null,'MXN',30),
  (wid,'task','Book DJ / sound','Decide whether to hire a DJ or purchase a music mix; ensure someone operates sound and handles microphones and transitions.','not_started',null,'MXN',40),
  (wid,'task','Decide on rentals','Compare decor-vendor rentals with alternatives; confirm delivery, setup, and pickup.','not_started',null,'MXN',50),
  (wid,'task','Decide on bar and bartenders','Confirm bar plan, beverage service, and staffing.','not_started',null,'MXN',60),
  (wid,'task','Book cake and desserts','Choose cake/dessert plan and vendor.','not_started',null,'MXN',70),
  (wid,'task','Prepare invitations','Invitation design, wording, printing, and distribution are not started.','not_started',null,'MXN',80),
  (wid,'task','Confirm decor details and final quote','Roof decor estimate is approximately MXN $48,000; confirm scope, rentals, and final pricing.','not_started',null,'MXN',90),
  (wid,'task','Plan cocktail-hour setup','Plan cocktail-hour furniture and layout in the opposite court.','not_started',null,'MXN',100),
  (wid,'padrino','Padrinos · Arras','Choose padrinos; names and invitation status not yet assigned.','not_started',null,'MXN',10),
  (wid,'padrino','Padrinos · Lazo','Choose padrinos; names and invitation status not yet assigned.','not_started',null,'MXN',20),
  (wid,'padrino','Padrinos · Biblia y rosario','Choose padrinos; names and invitation status not yet assigned.','not_started',null,'MXN',30),
  (wid,'padrino','Padrinos · Ramo','Choose padrinos; names and invitation status not yet assigned.','not_started',null,'MXN',40),
  (wid,'padrino','Padrinos · Anillos','Choose padrinos; names and invitation status not yet assigned.','not_started',null,'MXN',50),
  (wid,'padrino','Padrinos · Velación','Choose a married Catholic couple; confirm the church’s requirements.','not_started',null,'MXN',60),
  (wid,'note','Wedding layout','Expected approximately 200 guests. Covered area: 32.10 m × 19.10 m. Dance floor: 6 × 5 m. Musician stage: 15 × 9 m. Plaza/courts are used for separate event areas.','not_started',null,'MXN',10),
  (wid,'note','Wedding aesthetic','Classic elegance + charro. Burgundy, ivory/white, pink accents, and soft green. Avoid chartreuse and a Valentine’s Day look.','not_started',null,'MXN',20),
  (wid,'note','Cancún joint bach','March 4–7, 2027 · “All I Sea Is Love.” Flights and Airbnb reported arranged. Still plan airport transfers, activities, dinners, outfits, and shared expenses.','in_progress',null,'MXN',30);

  get diagnostics inserted_count = row_count;
  return inserted_count;
end;
$$;

grant execute on function public.seed_initial_wedding_data() to authenticated;
