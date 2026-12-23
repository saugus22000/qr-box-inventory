-- QR Box Inventory: run once in Supabase > SQL Editor. Safe to run again.
-- If you change the family code in the app, change it in the three places below too.

create table if not exists public.boxes (
  family_code text        not null,
  box_id      text        not null,
  payload     jsonb       not null,
  updated_at  timestamptz not null default now(),
  primary key (family_code, box_id)
);

alter table public.boxes enable row level security;

-- The app may read, add and change boxes. It may not delete them.
revoke all on public.boxes from anon, authenticated;
grant select, insert, update on public.boxes to anon;

drop policy if exists "family can read"   on public.boxes;
drop policy if exists "family can add"    on public.boxes;
drop policy if exists "family can change" on public.boxes;

create policy "family can read" on public.boxes
  for select to anon
  using (family_code = 'vega-family-boxes');

create policy "family can add" on public.boxes
  for insert to anon
  with check (family_code = 'vega-family-boxes');

create policy "family can change" on public.boxes
  for update to anon
  using (family_code = 'vega-family-boxes')
  with check (family_code = 'vega-family-boxes');

-- Any older, broader policy on this table still applies. This lists them all;
-- only the three above should appear.
select policyname, cmd, roles from pg_policies
where schemaname = 'public' and tablename = 'boxes';
