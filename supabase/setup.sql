-- Rest For More: backup table and rules (run once in the SQL Editor)
create table public.backups (
  user_id text primary key default (auth.jwt() ->> 'sub'),
  data jsonb not null,
  app_version text,
  updated_at timestamptz not null default now()
);
alter table public.backups enable row level security;

create policy "own backup: read"   on public.backups for select to authenticated using (user_id = auth.jwt() ->> 'sub');
create policy "own backup: insert" on public.backups for insert to authenticated with check (user_id = auth.jwt() ->> 'sub');
create policy "own backup: update" on public.backups for update to authenticated using (user_id = auth.jwt() ->> 'sub') with check (user_id = auth.jwt() ->> 'sub');
create policy "own backup: delete" on public.backups for delete to authenticated using (user_id = auth.jwt() ->> 'sub');

grant select, insert, update, delete on public.backups to authenticated;
grant select, delete on public.backups to service_role;  -- for the delete-account function

-- Also needed (dashboard, not SQL):
-- * Authentication → Third-party auth: Clerk
-- * Edge Function secret CLERK_SECRET_KEY = Clerk secret key (sk_...)
-- * Function delete-account: "Verify JWT" OFF (it checks the Clerk token itself)