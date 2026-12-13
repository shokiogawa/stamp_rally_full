create table public.company_event_progress (
 user_id uuid not null references auth.users(id) on delete cascade,
 event_code text not null check(length(event_code) between 1 and 200),
 completed_at timestamptz not null default now(),
 primary key(user_id,event_code)
);
alter table public.company_event_progress enable row level security;
grant select,insert on public.company_event_progress to authenticated;
create policy company_progress_read on public.company_event_progress for select to authenticated using ((select auth.uid())=user_id);
create policy company_progress_insert on public.company_event_progress for insert to authenticated with check ((select auth.uid())=user_id);
create table public.company_complete_cards (
 user_id uuid not null references auth.users(id) on delete cascade,
 event_code text not null,
 payload jsonb not null,
 primary key(user_id,event_code)
);
alter table public.company_complete_cards enable row level security;
grant select,insert,update on public.company_complete_cards to authenticated;
create policy company_card_read on public.company_complete_cards for select to authenticated using ((select auth.uid())=user_id);
create policy company_card_insert on public.company_complete_cards for insert to authenticated with check ((select auth.uid())=user_id);
create policy company_card_update on public.company_complete_cards for update to authenticated using ((select auth.uid())=user_id) with check ((select auth.uid())=user_id);
insert into storage.buckets(id,name,public) values ('company-user-cards','company-user-cards',false) on conflict (id) do nothing;
create policy company_image_read on storage.objects for select to authenticated using (bucket_id='company-user-cards' and (storage.foldername(name))[1]=(select auth.uid()::text));
create policy company_image_insert on storage.objects for insert to authenticated with check (bucket_id='company-user-cards' and (storage.foldername(name))[1]=(select auth.uid()::text));
create policy company_image_update on storage.objects for update to authenticated using (bucket_id='company-user-cards' and (storage.foldername(name))[1]=(select auth.uid()::text)) with check (bucket_id='company-user-cards' and (storage.foldername(name))[1]=(select auth.uid()::text));
create policy company_image_delete on storage.objects for delete to authenticated using (bucket_id='company-user-cards' and (storage.foldername(name))[1]=(select auth.uid()::text));
