create table if not exists public.legion_signup_attempts (
  hour_start timestamptz not null,
  client_hash text not null,
  attempts integer not null default 0,
  primary key (hour_start, client_hash)
);
alter table public.legion_signup_attempts enable row level security;
revoke all on public.legion_signup_attempts from public, anon, authenticated;

create or replace function public.legion_allow_registration(p_client_hash text)
returns boolean language plpgsql security definer set search_path = '' as $$
declare n integer;
begin
  if length(p_client_hash) <> 64 then return false; end if;
  insert into public.legion_signup_attempts(hour_start, client_hash, attempts)
  values(date_trunc('hour', now()), p_client_hash, 1)
  on conflict (hour_start, client_hash) do update
    set attempts = public.legion_signup_attempts.attempts + 1
  returning attempts into n;
  delete from public.legion_signup_attempts where hour_start < now() - interval '2 days';
  return n <= 5;
end $$;
revoke all on function public.legion_allow_registration(text) from public, anon, authenticated;
grant execute on function public.legion_allow_registration(text) to service_role;

create or replace function public.legion_admin_players()
returns table(player_id uuid,email text,nickname text,floor int,revision bigint)
language plpgsql security definer set search_path = '' as $$
begin
  if not exists(select 1 from public.legion_admins where user_id=auth.uid()) then
    raise exception 'Administrator access required';
  end if;
  return query select s.user_id,
    coalesce(u.raw_user_meta_data->>'legion_login', u.email)::text,
    coalesce(s.payload->>'nick',''),
    coalesce((s.payload->>'limit')::int,1),s.revision
  from public.legion_saves s join auth.users u on u.id=s.user_id
  order by coalesce(u.raw_user_meta_data->>'legion_login', u.email);
end $$;
