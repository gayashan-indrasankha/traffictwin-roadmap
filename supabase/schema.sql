-- TrafficTwin roadmap: shared live ticks.
-- Run once in Supabase: Dashboard -> SQL Editor -> New query -> paste -> Run.
-- BEFORE running, replace CHANGE-ME-TEAM-PASSCODE (near the end) with the team passcode.
-- Do not commit the real passcode anywhere.

-- 1. The ticks table: one row per step or "Done when" item, e.g. key = 'TT-001:s0'.
create table if not exists public.ticks (
  key      text primary key check (key ~ '^TT-[0-9]{3}:[sd][0-9]{1,2}$'),
  done     boolean not null default false,
  by_name  text check (by_name in ('Gayashan','Lasal','Yasith','Hesara','Pasindu')),
  at       timestamptz not null default now()
);

-- 2. Anyone with the page can READ ticks; nobody can write the table directly.
alter table public.ticks enable row level security;
grant select on public.ticks to anon, authenticated;
revoke insert, update, delete on public.ticks from anon, authenticated;
drop policy if exists "ticks are readable" on public.ticks;
create policy "ticks are readable" on public.ticks for select to anon, authenticated using (true);

-- 3. Live updates.
do $$ begin
  alter publication supabase_realtime add table public.ticks;
exception when duplicate_object then null;
end $$;

-- 4. Team passcode, stored only as a bcrypt hash in a schema the API cannot see.
create extension if not exists pgcrypto with schema extensions;
create schema if not exists private;
revoke all on schema private from anon, authenticated;
create table if not exists private.team_code (
  id int primary key default 1 check (id = 1),
  code_hash text not null
);

-- 5. Writes go only through this function, which checks the passcode.
create or replace function public.set_tick(p_key text, p_done boolean, p_by text, p_code text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if not exists (select 1 from private.team_code c
                 where c.code_hash = extensions.crypt(p_code, c.code_hash)) then
    raise exception 'wrong team passcode' using errcode = '28P01';
  end if;
  insert into public.ticks (key, done, by_name, at)
  values (p_key, p_done, p_by, now())
  on conflict (key) do update
    set done = excluded.done, by_name = excluded.by_name, at = now();
end;
$$;

create or replace function public.check_team_code(p_code text)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (select 1 from private.team_code c
                 where c.code_hash = extensions.crypt(p_code, c.code_hash));
$$;

revoke all on function public.set_tick(text, boolean, text, text) from public;
revoke all on function public.check_team_code(text) from public;
grant execute on function public.set_tick(text, boolean, text, text) to anon, authenticated;
grant execute on function public.check_team_code(text) to anon, authenticated;

-- 6. Set (or change) the passcode. Re-run just this statement to change it later.
insert into private.team_code (id, code_hash)
values (1, extensions.crypt('CHANGE-ME-TEAM-PASSCODE', extensions.gen_salt('bf')))
on conflict (id) do update set code_hash = excluded.code_hash;
