-- company stamp history; separate from existing shared holder counts.
create table public.company_stamp_histories (
  user_id uuid not null references auth.users(id) on delete cascade,
  event_code text not null check (length(event_code) between 1 and 200),
  spot_code text not null check (length(spot_code) between 1 and 200),
  place_name text not null default '',
  acquired_at timestamptz not null,
  primary key (user_id,event_code,spot_code,acquired_at)
);
alter table public.company_stamp_histories enable row level security;
grant select, insert on public.company_stamp_histories to authenticated;
create policy company_history_read on public.company_stamp_histories for select to authenticated using ((select auth.uid())=user_id);
create policy company_history_insert on public.company_stamp_histories for insert to authenticated with check ((select auth.uid())=user_id);

create function public.company_record_stamp(p_user uuid,p_event text,p_spot text,p_name text,p_at timestamptz default null)
returns void language plpgsql security invoker set search_path = '' as $$
declare v_at timestamptz := coalesce(p_at,now());
begin
  if auth.uid() is null or auth.uid() <> p_user then raise exception 'account mismatch'; end if;
  if v_at > now() + interval '5 minutes' then raise exception 'invalid acquisition date'; end if;
  insert into public.event_participants(user_id,event_code,joined_at) values(p_user,p_event,v_at) on conflict do nothing;
  insert into public.stamp_holders(user_id,event_code,spot_code,acquired_at) values(p_user,p_event,p_spot,v_at) on conflict do nothing;
  insert into public.company_stamp_histories(user_id,event_code,spot_code,place_name,acquired_at)
    values(p_user,p_event,p_spot,p_name,v_at) on conflict do nothing;
end;
$$;
revoke all on function public.company_record_stamp(uuid,text,text,text,timestamptz) from public,anon;
grant execute on function public.company_record_stamp(uuid,text,text,text,timestamptz) to authenticated;
-- Recover first acquisition for existing authenticated users.
insert into public.company_stamp_histories(user_id,event_code,spot_code,acquired_at)
select user_id,event_code,spot_code,acquired_at from public.stamp_holders on conflict do nothing;
