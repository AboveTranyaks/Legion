create table public.legion_saves (
 user_id uuid primary key references auth.users(id) on delete cascade,
 revision bigint not null check (revision>0),
 payload jsonb not null check(jsonb_typeof(payload)='object' and octet_length(payload::text)<2000000)
);
alter table public.legion_saves enable row level security;
revoke all on public.legion_saves from public, anon, authenticated;
grant select,insert,update on public.legion_saves to authenticated;
create policy own_progress on public.legion_saves for all to authenticated
using ((select auth.uid())=user_id) with check ((select auth.uid())=user_id);
