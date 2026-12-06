-- 未適用。イベントコードは既存のCSVとstamp_rally_eventsで一致させること。
create table public.stamp_rally_event_participants (
  event_code varchar(50) not null references public.stamp_rally_events(code),
  user_id uuid not null references auth.users(id) on delete cascade,
  joined_at timestamptz not null default now(),
  primary key (event_code, user_id)
);
alter table public.stamp_rally_event_participants enable row level security;
-- 個人別の参加情報は公開せず、認証済みRPCから登録・人数取得のみ許可。
revoke all on public.stamp_rally_event_participants from anon, authenticated;

create function public.join_stamp_rally_event(event_code text)
returns void language plpgsql security definer set search_path = '' as $$
begin
  if auth.uid() is null then
    raise exception 'Authentication required' using errcode = '42501';
  end if;
  if not exists (select 1 from public.stamp_rally_events e
      where e.code = event_code) then
    raise exception 'Unknown event' using errcode = '22023';
  end if;
  insert into public.stamp_rally_event_participants(event_code, user_id)
    values (event_code, auth.uid()) on conflict do nothing;
end;
$$;

create function public.stamp_rally_participant_count(event_code text)
returns bigint language plpgsql stable security definer set search_path = '' as $$
begin
  if auth.uid() is null then
    raise exception 'Authentication required' using errcode = '42501';
  end if;
  if not exists (select 1 from public.stamp_rally_events e
      where e.code = event_code) then
    raise exception 'Unknown event' using errcode = '22023';
  end if;
  return (select count(*) from public.stamp_rally_event_participants p
    where p.event_code = stamp_rally_participant_count.event_code);
end;
$$;
revoke all on function public.join_stamp_rally_event(text) from public, anon;
revoke all on function public.stamp_rally_participant_count(text) from public, anon;
grant execute on function public.join_stamp_rally_event(text) to authenticated;
grant execute on function public.stamp_rally_participant_count(text) to authenticated;
