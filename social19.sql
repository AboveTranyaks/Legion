-- Legion 1.9. Execute once in Supabase SQL Editor after cloud.sql.
begin;
create table if not exists public.legion_guild19(
 name text primary key, vault int default 0, hp int default 1000, attacks int default 0, week date default date_trunc('week',now())::date);
create table if not exists public.legion_rank19(
 uid uuid primary key references auth.users(id) on delete cascade,
 tag bigint generated always as identity unique, nick text, squad int[], levels int[], score int default 1000,
 guild text references public.legion_guild19(name), credits int default 0, week date default date_trunc('week',now())::date,
 battles int default 0, last_hit date, last_help date, duel timestamptz, daily date, tries int default 0, log text default '');
alter table public.legion_rank19 enable row level security;
alter table public.legion_guild19 enable row level security;
revoke all on public.legion_rank19,public.legion_guild19 from public,anon,authenticated;
create or replace function public.legion_social19(op text default 'view',arg text default '')
returns jsonb language plpgsql security definer set search_path='' as $$
declare
 u uuid:=auth.uid(); wk date:=date_trunc('week',now())::date;
 p jsonb; ids int[]; lv int[]; m public.legion_rank19; r public.legion_rank19; g public.legion_guild19;
 i int; j int; wins int:=0; hit int; prize int:=0; msg text:=''; rounds jsonb:='[]'; opponent text;
begin
 if u is null then raise exception 'Нужен вход';end if;
 select payload into p from public.legion_saves where user_id=u;
 if p is null then raise exception 'Сначала сохрани игру в облаке';end if;
 select array_agg(x::int order by ord),array_agg(least(100,greatest(0,(p->'stars'->> (x::int))::int))+1 order by ord)
 into ids,lv from jsonb_array_elements_text(p->'team') with ordinality a(x,ord);
 if array_length(ids,1) is distinct from 5 or (select count(distinct v) from unnest(ids) v where v between 0 and 60)<>5 then raise exception 'Некорректный отряд';end if;
 insert into public.legion_rank19(uid,nick,squad,levels) values(u,left(p->>'nick',22),ids,lv)
 on conflict(uid) do update set nick=excluded.nick,squad=excluded.squad,levels=excluded.levels returning * into m;
 if m.week<wk then
 update public.legion_rank19 set credits=credits+case when battles>0 then 20+least(80,greatest(0,(score-1000)/5)) else 0 end,week=wk,battles=0 where uid=u;
 end if;
 if op='duel' then
 if m.duel>now()-interval '5 seconds' or (m.daily=current_date and m.tries>=10) then raise exception 'Подожди 5 секунд. Лимит 10 боёв в день';end if;
 select * into r from public.legion_rank19 where uid<>u order by abs(score-m.score),random() limit 1;
 if not found then raise exception 'Пока нет соперника. Другой игрок должен открыть арену';end if;
 opponent:=r.nick;
 for i in 1..5 loop
 j:=1+((i+extract(doy from now())::int)%5);
 hit:=case when (12+lv[i])*(1+ids[i]/600.0)*(.8+random()*.4) >= (12+r.levels[j])*(1+r.squad[j]/600.0)*(.8+random()*.4) then 1 else 0 end;
 wins:=wins+hit;rounds:=rounds||jsonb_build_array(jsonb_build_array(ids[i],r.squad[j],hit));
 end loop;
 msg:=wins||' — '||(5-wins);
 update public.legion_rank19 set battles=battles+1,score=greatest(0,score+case when wins>=3 then 20 else -10 end),duel=now(),tries=case when daily=current_date then tries+1 else 1 end,daily=current_date where uid=u;
 elsif op='join' then
 if m.guild is not null or arg!~'^[а-яА-ЯёЁa-zA-Z0-9_]{3,18}$' then raise exception 'Название от 3 до 18 букв, цифр или _';end if;
 insert into public.legion_guild19(name) values(arg) on conflict do nothing;
 update public.legion_rank19 set guild=arg where uid=u;m.guild:=arg;
 elsif op='leave' then update public.legion_rank19 set guild=null where uid=u;m.guild:=null;
 end if;
 if m.guild is not null then
 select * into g from public.legion_guild19 where name=m.guild for update;
 if g.week<wk then update public.legion_guild19 set hp=1000,week=wk,attacks=0 where name=m.guild returning * into g;end if;
 if op='hit' then
 if m.last_hit=current_date or g.hp=0 then raise exception 'Атака уже использована или босс побеждён';end if;
 hit:=least(g.hp,100+(select sum(v) from unnest(lv) v));
 update public.legion_guild19 set hp=hp-hit,attacks=attacks+1,vault=vault+10+case when hp=hit then 150 else 0 end+case when attacks=4 then 50 else 0 end where name=m.guild;
 update public.legion_rank19 set last_hit=current_date,credits=credits+15 where uid=u;
 msg:='Урон '||hit||' · +15 знаков';
 elsif op='help' then
 if m.last_help=current_date then raise exception 'Помощь доступна завтра';end if;
 update public.legion_rank19 set credits=credits+10 where guild=m.guild and uid<>u and tag=arg::bigint;
 if not found then raise exception 'Выбери соклановца';end if;
 update public.legion_rank19 set last_help=current_date where uid=u;
 msg:='Союзник получил 10 знаков';
 elsif op='shop' then
 update public.legion_guild19 set vault=vault-10 where name=m.guild and vault>=10;
 if not found then raise exception 'В казне мало знаков';end if;
 prize:=2;
 end if;
 end if;
 if op in ('shop','buy') then
 if op='buy' then prize:=1;end if;
 update public.legion_rank19 set credits=credits-20 where uid=u and credits>=20;
 if not found then raise exception 'Нужно 20 личных знаков';end if;
 end if;
 select * into m from public.legion_rank19 where uid=u;
 select * into g from public.legion_guild19 where name=m.guild;
 return jsonb_build_object('score',m.score,'tries',case when m.daily=current_date then m.tries else 0 end,'credits',m.credits,'guild',m.guild,'vault',g.vault,'hp',g.hp,'attacks',g.attacks,'msg',msg,'prize',prize,'rounds',rounds,'opponent',opponent,
 'top',(select jsonb_agg(z) from (select nick,score from public.legion_rank19 order by score desc limit 10)z),
 'members',(select jsonb_agg(jsonb_build_array(nick,tag)) from public.legion_rank19 where guild=m.guild and uid<>u),
 'list',(select jsonb_agg(name) from (select name from public.legion_guild19 order by attacks desc limit 12)z));
end $$;
revoke all on function public.legion_social19(text,text) from public,anon;
grant execute on function public.legion_social19(text,text) to authenticated;
commit;
