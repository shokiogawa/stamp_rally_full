-- CSVで配信するイベント・スポットのコードを識別子として使用する。
-- ユーザーの氏名はSupabase Authのuser_metadata.user_nameに保存する。
create table public.event_participants (
  user_id uuid not null references auth.users(id) on delete cascade,
  event_code text not null check (length(event_code) between 1 and 200),
  joined_at timestamptz not null default now(),
  primary key (user_id, event_code)
);
create table public.stamp_holders (
  user_id uuid not null,
  event_code text not null,
  spot_code text not null check (length(spot_code) between 1 and 200),
  acquired_at timestamptz not null default now(),
  primary key (user_id, event_code, spot_code),
  foreign key (user_id, event_code) references public.event_participants(user_id, event_code) on delete cascade
);
create index event_participants_event_idx on public.event_participants(event_code);
create index stamp_holders_event_spot_idx on public.stamp_holders(event_code, spot_code);
alter table public.event_participants enable row level security;
alter table public.stamp_holders enable row level security;
grant select, insert on public.event_participants, public.stamp_holders to authenticated;
create policy own_participation_read on public.event_participants for select to authenticated using ((select auth.uid()) = user_id);
create policy own_participation_insert on public.event_participants for insert to authenticated with check ((select auth.uid()) = user_id);
create policy own_stamps_read on public.stamp_holders for select to authenticated using ((select auth.uid()) = user_id);
create policy own_stamps_insert on public.stamp_holders for insert to authenticated with check ((select auth.uid()) = user_id);

-- 個人情報や他人の取得履歴を公開せず、集計人数だけを返す。
create function public.event_participant_counts()
returns table(event_code text, total bigint)
language sql stable security definer set search_path = '' as $$
  select event_code, count(*) from public.event_participants group by event_code;
$$;
create function public.stamp_holder_counts(target_event text)
returns table(spot_code text, total bigint)
language sql stable security definer set search_path = '' as $$
  select spot_code, count(*) from public.stamp_holders
  where event_code = target_event group by spot_code;
$$;
revoke all on function public.event_participant_counts() from public, anon;
revoke all on function public.stamp_holder_counts(text) from public, anon;
grant execute on function public.event_participant_counts() to authenticated;
grant execute on function public.stamp_holder_counts(text) to authenticated;
