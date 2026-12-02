-- Supabase SQL Editor: ejecutar DESPUÉS de supabase/setup.sql.
-- Importante: habilitar Authentication > Providers > Anonymous Sign-Ins.
create extension if not exists pgcrypto with schema extensions;

create table if not exists public.asc_offices (
  code text primary key,
  display_name text not null,
  password_hash text,
  enabled boolean not null default true
);

insert into public.asc_offices (code,display_name) values
('TIJ','Tijuana'),('CJS','Ciudad Juárez'),('NOG','Nogales'),
('NLD','Nuevo Laredo'),('MAM','Matamoros'),('MTY','Monterrey'),
('GDL','Guadalajara'),('HMO','Hermosillo'),('MID','Mérida'),('MEX','CDMX')
on conflict (code) do update set display_name = excluded.display_name;

-- Solo Nuevo Laredo tiene una contraseña inicial solicitada.
-- Las demás oficinas quedan BLOQUEADAS hasta establecer una contraseña individual.
update public.asc_offices
set password_hash=extensions.crypt('admin123',extensions.gen_salt('bf',10))
where code='NLD' and password_hash is null;

create table if not exists public.asc_office_sessions (
  user_id uuid primary key references auth.users(id) on delete cascade,
  office_code text not null references public.asc_offices(code),
  assigned_at timestamptz not null default now()
);

create table if not exists public.asc_office_data (
  office_code text primary key references public.asc_offices(code),
  payload jsonb not null default '{"employees":[],"schedule":{},"savedRoles":[]}'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.asc_offices enable row level security;
alter table public.asc_office_sessions enable row level security;
alter table public.asc_office_data enable row level security;

revoke all on public.asc_offices from anon, authenticated;
revoke all on public.asc_office_sessions from anon, authenticated;
revoke all on public.asc_office_data from anon;
grant select,insert,update on public.asc_office_data to authenticated;

drop policy if exists asc_office_read on public.asc_office_data;
drop policy if exists asc_office_insert on public.asc_office_data;
drop policy if exists asc_office_update on public.asc_office_data;

create policy asc_office_read on public.asc_office_data
for select to authenticated
using (exists(select 1 from public.asc_office_sessions s where s.user_id=(select auth.uid()) and s.office_code=asc_office_data.office_code));
create policy asc_office_insert on public.asc_office_data
for insert to authenticated
with check (exists(select 1 from public.asc_office_sessions s where s.user_id=(select auth.uid()) and s.office_code=asc_office_data.office_code));
create policy asc_office_update on public.asc_office_data
for update to authenticated
using (exists(select 1 from public.asc_office_sessions s where s.user_id=(select auth.uid()) and s.office_code=asc_office_data.office_code))
with check (exists(select 1 from public.asc_office_sessions s where s.user_id=(select auth.uid()) and s.office_code=asc_office_data.office_code));

-- Function ejecutada con permisos de su propietario y búsqueda de esquema controlada.
create or replace function public.asc_enter_office(p_office text,p_password text)
returns text language plpgsql security definer
set search_path='' as $$
declare v_office text;
begin
  if auth.uid() is null then raise exception 'Sesión anónima no disponible'; end if;
  select code into v_office
  from public.asc_offices
  where code=upper(trim(p_office)) and enabled=true
    and password_hash is not null
    and password_hash=extensions.crypt(p_password,password_hash);

  if v_office is null then raise exception 'Oficina no habilitada o contraseña incorrecta'; end if;
  insert into public.asc_office_sessions(user_id,office_code,assigned_at)
  values(auth.uid(),v_office,now())
  on conflict(user_id) do update set office_code=excluded.office_code,assigned_at=now();
  return v_office;
end $$;

revoke all on function public.asc_enter_office(text,text) from public,anon;
grant execute on function public.asc_enter_office(text,text) to authenticated;

create or replace function public.asc_current_office()
returns text language sql security definer set search_path='' stable as $$
  select s.office_code from public.asc_office_sessions s where s.user_id=(select auth.uid()) limit 1
$$;
revoke all on function public.asc_current_office() from public,anon;
grant execute on function public.asc_current_office() to authenticated;

-- Contraseñas individuales (ejecutar desde SQL Editor con los valores elegidos):
-- update public.asc_offices set password_hash=extensions.crypt('TU_CLAVE_TIJI',extensions.gen_salt('bf',10)) where code='TIJ';
-- update public.asc_offices set password_hash=extensions.crypt('TU_CLAVE_JUAREZ',extensions.gen_salt('bf',10)) where code='CJS';
-- Evitar claves compartidas y utilizar contraseñas robustas para producción.
