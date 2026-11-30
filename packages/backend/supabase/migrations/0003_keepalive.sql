-- Civius Maximus: a keep-alive the database can feel (docs/guides/supabase.md, step 8).
-- Run after 0002, in the Supabase SQL editor. Safe to run again.
--
-- A free project pauses after a week of "inactivity", and reading a table through the API
-- (what the keep-alive first did) did not stop it. This gives the workflow something that
-- really writes: one row, rewritten on every call. Nobody can read the table; the function
-- touches nothing else and returns nothing.

create table if not exists public.keepalive (
  id integer primary key default 1 check (id = 1),
  pinged_at timestamptz not null default now(),
  pings bigint not null default 0
);
alter table public.keepalive enable row level security;
-- No policies on purpose: only the function below (security definer) can touch the row.

create or replace function public.keepalive()
returns void
language sql
security definer set search_path = ''
as $$
  insert into public.keepalive as k (id, pinged_at, pings) values (1, now(), 1)
  on conflict (id) do update set pinged_at = now(), pings = k.pings + 1;
$$;
revoke all on function public.keepalive() from public;
grant execute on function public.keepalive() to anon, authenticated;
