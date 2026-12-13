create table public.company_worship_cards (
 user_id uuid not null references auth.users(id) on delete cascade,
 event_code text not null check(length(event_code) between 1 and 200),
 spot_code text not null check(length(spot_code) between 1 and 200),
 acquired_at timestamptz not null,
 primary key(user_id,event_code,spot_code,acquired_at)
);
alter table public.company_worship_cards enable row level security;
grant select,insert on public.company_worship_cards to authenticated;
create policy company_worship_read on public.company_worship_cards for select to authenticated using ((select auth.uid())=user_id);
create policy company_worship_insert on public.company_worship_cards for insert to authenticated with check ((select auth.uid())=user_id);
