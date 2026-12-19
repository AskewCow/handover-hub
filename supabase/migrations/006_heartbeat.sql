-- Migration 006: make the daily keep-alive a real database write.
-- Supabase pauses free projects with too little *database* activity; a bare `select 1` may not count.
-- The daily Vercel cron already calls public.ping(); after this, each call also updates a heartbeat row.
-- Safe to re-run; keeps existing data. No app code changes are needed.

create table if not exists public.heartbeat (
  id int primary key default 1 check (id = 1), -- a single row
  pinged_at timestamptz not null default now(),
  ping_count bigint not null default 0
);
insert into public.heartbeat (id) values (1) on conflict (id) do nothing;

alter table public.heartbeat enable row level security; -- no policies: only ping() can touch it
grant all on public.heartbeat to service_role;

-- Replaces the old read-only ping. security definer lets the anonymous caller update the row
-- without any direct access to the table.
create or replace function public.ping() returns int
language sql volatile security definer set search_path = '' as $$
  update public.heartbeat set pinged_at = now(), ping_count = ping_count + 1 where id = 1;
  select 1;
$$;
grant execute on function public.ping() to anon, authenticated;
