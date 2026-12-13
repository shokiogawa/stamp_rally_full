-- Event catalog data is read-only for application clients.
alter table public.stamp_rally_events enable row level security;
alter table public.stamp_rally_spots enable row level security;
alter table public.worship_cards enable row level security;
alter table public.prizes enable row level security;

revoke all on public.stamp_rally_events, public.stamp_rally_spots,
  public.worship_cards, public.prizes from anon, authenticated;
grant select on public.stamp_rally_events, public.stamp_rally_spots,
  public.worship_cards, public.prizes to authenticated;

create policy authenticated_read_events on public.stamp_rally_events
  for select to authenticated using (true);
create policy authenticated_read_spots on public.stamp_rally_spots
  for select to authenticated using (true);
create policy authenticated_read_worship_cards on public.worship_cards
  for select to authenticated using (true);
create policy authenticated_read_prizes on public.prizes
  for select to authenticated using (true);
