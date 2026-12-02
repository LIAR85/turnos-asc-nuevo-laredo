-- Ejecutar una sola vez en Supabase > SQL Editor.
-- Cada usuario autenticado solo puede consultar y editar su espacio de trabajo.
create table if not exists public.asc_workspaces (
  user_id uuid primary key references auth.users(id) on delete cascade,
  payload jsonb not null default '{"employees":[],"schedule":{},"savedRoles":[]}'::jsonb,
  updated_at timestamptz not null default now()
);
alter table public.asc_workspaces enable row level security;
revoke all on table public.asc_workspaces from anon;
grant select, insert, update, delete on table public.asc_workspaces to authenticated;
drop policy if exists "asc_own_select" on public.asc_workspaces;
drop policy if exists "asc_own_insert" on public.asc_workspaces;
drop policy if exists "asc_own_update" on public.asc_workspaces;
drop policy if exists "asc_own_delete" on public.asc_workspaces;
create policy "asc_own_select" on public.asc_workspaces for select to authenticated using ((select auth.uid()) = user_id);
create policy "asc_own_insert" on public.asc_workspaces for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "asc_own_update" on public.asc_workspaces for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy "asc_own_delete" on public.asc_workspaces for delete to authenticated using ((select auth.uid()) = user_id);
comment on table public.asc_workspaces is 'Programaciones y roles guardados por usuario, protegidos con RLS.';
