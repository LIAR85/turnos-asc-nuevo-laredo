-- REPARACIÓN DEL ACCESO POR OFICINA
-- Ejecuta este script COMPLETO en SQL Editor del proyecto cvndxncrxewkooglownu.
-- No borra las programaciones o los registros existentes.
-- No modifica una contraseña que ya estuviera configurada.
CREATE SCHEMA IF NOT EXISTS extensions;
CREATE EXTENSION IF NOT EXISTS pgcrypto WITH SCHEMA extensions;

CREATE TABLE IF NOT EXISTS public.asc_offices (
  code text PRIMARY KEY,
  display_name text NOT NULL,
  password_hash text,
  enabled boolean NOT NULL DEFAULT true
);

INSERT INTO public.asc_offices (code, display_name)
VALUES
('TIJ','Tijuana'),('CJS','Ciudad Juárez'),('NOG','Nogales'),
('NLD','Nuevo Laredo'),('MAM','Matamoros'),('MTY','Monterrey'),
('GDL','Guadalajara'),('HMO','Hermosillo'),('MID','Mérida'),('MEX','CDMX')
ON CONFLICT (code) DO UPDATE SET display_name = excluded.display_name;

CREATE TABLE IF NOT EXISTS public.asc_office_sessions (
  user_id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  office_code text NOT NULL REFERENCES public.asc_offices(code),
  assigned_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public.asc_office_data (
  office_code text PRIMARY KEY REFERENCES public.asc_offices(code),
  payload jsonb NOT NULL DEFAULT '{"employees":[],"schedule":{},"savedRoles":[]}'::jsonb,
  updated_at timestamptz NOT NULL DEFAULT now()
);

ALTER TABLE public.asc_offices ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.asc_office_sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.asc_office_data ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON public.asc_offices FROM anon, authenticated;
REVOKE ALL ON public.asc_office_sessions FROM anon, authenticated;
REVOKE ALL ON public.asc_office_data FROM anon;
GRANT SELECT, INSERT, UPDATE ON public.asc_office_data TO authenticated;

DROP POLICY IF EXISTS asc_office_read ON public.asc_office_data;
DROP POLICY IF EXISTS asc_office_insert ON public.asc_office_data;
DROP POLICY IF EXISTS asc_office_update ON public.asc_office_data;

CREATE POLICY asc_office_read ON public.asc_office_data
FOR SELECT TO authenticated
USING (EXISTS (
  SELECT 1 FROM public.asc_office_sessions s
  WHERE s.user_id = (SELECT auth.uid())
    AND s.office_code = asc_office_data.office_code
));
CREATE POLICY asc_office_insert ON public.asc_office_data
FOR INSERT TO authenticated
WITH CHECK (EXISTS (
  SELECT 1 FROM public.asc_office_sessions s
  WHERE s.user_id = (SELECT auth.uid())
    AND s.office_code = asc_office_data.office_code
));
CREATE POLICY asc_office_update ON public.asc_office_data
FOR UPDATE TO authenticated
USING (EXISTS (
  SELECT 1 FROM public.asc_office_sessions s
  WHERE s.user_id = (SELECT auth.uid())
    AND s.office_code = asc_office_data.office_code
))
WITH CHECK (EXISTS (
  SELECT 1 FROM public.asc_office_sessions s
  WHERE s.user_id = (SELECT auth.uid())
    AND s.office_code = asc_office_data.office_code
));

-- Configura la clave inicial solo si no existe una contraseña para NLD.
-- pgcrypto se instaló en extensions; se busca ahí de forma explícita.
UPDATE public.asc_offices
SET password_hash = extensions.crypt('admin123', extensions.gen_salt('bf',10))
WHERE code = 'NLD' AND password_hash IS NULL;

CREATE OR REPLACE FUNCTION public.asc_enter_office(
  p_office text, p_password text
) RETURNS text
LANGUAGE plpgsql SECURITY DEFINER SET search_path = ''
AS $body$
DECLARE v_code text;
BEGIN
  IF (SELECT auth.uid()) IS NULL THEN
    RAISE EXCEPTION 'Sesión de Supabase no disponible';
  END IF;
  SELECT o.code INTO v_code
  FROM public.asc_offices AS o
  WHERE o.code = upper(trim(p_office))
    AND o.enabled
    AND o.password_hash IS NOT NULL
    AND o.password_hash = extensions.crypt(p_password, o.password_hash);
  IF v_code IS NULL THEN
    RAISE EXCEPTION 'Oficina deshabilitada o contraseña incorrecta';
  END IF;
  INSERT INTO public.asc_office_sessions(user_id,office_code,assigned_at)
  VALUES (auth.uid(),v_code,now())
  ON CONFLICT (user_id) DO UPDATE
  SET office_code = excluded.office_code,
      assigned_at = excluded.assigned_at;
  RETURN v_code;
END
$body$;

REVOKE ALL ON FUNCTION public.asc_enter_office(text,text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.asc_enter_office(text,text) TO authenticated;

CREATE OR REPLACE FUNCTION public.asc_current_office()
RETURNS text LANGUAGE sql SECURITY DEFINER SET search_path = '' STABLE
AS $body$
  SELECT s.office_code
  FROM public.asc_office_sessions s
  WHERE s.user_id = (SELECT auth.uid())
  LIMIT 1
$body$;
REVOKE ALL ON FUNCTION public.asc_current_office() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.asc_current_office() TO authenticated;

NOTIFY pgrst, 'reload schema';

-- Confirmación del lado de PostgreSQL, deben aparecer DOS filas:
SELECT n.nspname AS esquema, p.proname AS funcion,
       pg_get_function_identity_arguments(p.oid) AS parametros
FROM pg_proc AS p
JOIN pg_namespace AS n ON n.oid = p.pronamespace
WHERE n.nspname = 'public'
  AND p.proname IN ('asc_enter_office','asc_current_office')
ORDER BY p.proname;
