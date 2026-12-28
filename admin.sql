create table if not exists public.legion_admins (user_id uuid primary key references auth.users(id) on delete cascade);
alter table public.legion_admins enable row level security;
revoke all on public.legion_admins from public, anon, authenticated;

create table if not exists public.legion_grant_log (
 id bigint generated always as identity primary key,
 admin_id uuid not null references auth.users(id),
 player_id uuid not null references auth.users(id),
 kind text not null check (kind in ('chest','coins','bucks','xp','hero')),
 amount integer,
 hero_id integer,
 chest_rarity integer,
 created_at timestamptz not null default now()
);
alter table public.legion_grant_log enable row level security;
revoke all on public.legion_grant_log from public, anon, authenticated;
do $$ begin
  alter table public.legion_grant_log drop constraint if exists legion_grant_log_kind_check;
  alter table public.legion_grant_log add constraint legion_grant_log_kind_check check (kind in ('chest','coins','bucks','xp','hero'));
exception when duplicate_object then null; end $$;

create or replace function public.legion_admin_players()
returns table(player_id uuid,email text,nickname text,floor int,revision bigint)
language plpgsql security definer set search_path = '' as $$
begin
 if not exists(select 1 from public.legion_admins where user_id=auth.uid()) then raise exception 'Administrator access required'; end if;
 return query select s.user_id,u.email::text,coalesce(s.payload->>'nick',''),coalesce((s.payload->>'limit')::int,1),s.revision
 from public.legion_saves s join auth.users u on u.id=s.user_id order by u.email;
end $$;

create or replace function public.legion_admin_grant(p_player uuid,p_kind text,p_amount int default null,p_hero int default null,p_rarity int default null)
returns bigint language plpgsql security definer set search_path = '' as $$
declare v_payload jsonb;v_rev bigint;v_id bigint;v_open jsonb;v_boxes jsonb;
begin
 if not exists(select 1 from public.legion_admins where user_id=auth.uid()) then raise exception 'Administrator access required'; end if;
 if p_kind not in ('coins','bucks','xp','hero','chest') then raise exception 'Unknown reward'; end if;
 if p_kind in ('coins','bucks','xp') and (p_amount is null or p_amount<1 or p_amount>1000000) then raise exception 'Invalid amount'; end if;
 if p_kind='hero' and (p_hero is null or p_hero<0 or p_hero>60) then raise exception 'Invalid hero'; end if;
 if p_kind='chest' and (p_amount is null or p_amount<1 or p_amount>20 or p_rarity is null or p_rarity<0 or p_rarity>3) then raise exception 'Invalid chest'; end if;
 select payload,revision into v_payload,v_rev from public.legion_saves where user_id=p_player for update;
 if not found then raise exception 'Player has no cloud save'; end if;
 if p_kind in ('coins','bucks','xp') then v_payload=jsonb_set(v_payload,array[p_kind],to_jsonb(coalesce((v_payload->>p_kind)::bigint,0)+p_amount),true); end if;
 if p_kind='xp' then
   v_payload=jsonb_set(v_payload,'{total}',to_jsonb(coalesce((v_payload->>'total')::bigint,0)+p_amount),true);
 end if;
 if p_kind='hero' then
   v_open=coalesce(v_payload->'open','[]'::jsonb);
   if not v_open @> jsonb_build_array(p_hero) then v_payload=jsonb_set(v_payload,'{open}',v_open||jsonb_build_array(p_hero),true); end if;
 end if;
 if p_kind='chest' then
   v_boxes=coalesce(v_payload->'box','[]'::jsonb);
   for i in 1..p_amount loop v_boxes=v_boxes||jsonb_build_array(jsonb_build_object('f',greatest(1,coalesce((v_payload->>'floor')::int,1)),'q',p_rarity)); end loop;
   v_payload=jsonb_set(v_payload,'{box}',v_boxes,true);
 end if;
 update public.legion_saves set payload=v_payload,revision=v_rev+1 where user_id=p_player;
 insert into public.legion_grant_log(admin_id,player_id,kind,amount,hero_id,chest_rarity)
 values(auth.uid(),p_player,p_kind,p_amount,p_hero,p_rarity) returning id into v_id;
 return v_id;
end $$;
revoke all on function public.legion_admin_players() from public,anon;
revoke all on function public.legion_admin_grant(uuid,text,int,int,int) from public,anon;
grant execute on function public.legion_admin_players() to authenticated;
grant execute on function public.legion_admin_grant(uuid,text,int,int,int) to authenticated;
