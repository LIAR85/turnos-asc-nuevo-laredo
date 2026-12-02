-- Reparación RLS: acceso a datos por oficina.
-- NO borra datos ni contraseñas.
-- Ejecutar en Supabase SQL Editor como administrador.
BEGIN;
ALTER TABLE public.asc_office_data ENABLE ROW LEVEL SECURITY;

-- Conservamos la tabla de sesiones privada: nunca dar SELECT directo a authenticated.
REVOKE ALL ON public.asc_office_sessions FROM anon, authenticated;
GRANT SELECT, INSERT, UPDATE ON public.asc_office_data TO authenticated;

-- La función existente asc_current_office() es SECURITY DEFINER y devuelve
-- únicamente la oficina asociada con auth.uid().
REVOKE ALL ON FUNCTION public.asc_current_office() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.asc_current_office() TO authenticated;

DROP POLICY IF EXISTS asc_office_read ON public.asc_office_data;
DROP POLICY IF EXISTS asc_office_insert ON public.asc_office_data;
DROP POLICY IF EXISTS asc_office_update ON public.asc_office_data;

CREATE POLICY asc_office_read
ON public.asc_office_data FOR SELECT TO authenticated
USING (office_code = (SELECT public.asc_current_office()));

CREATE POLICY asc_office_insert
ON public.asc_office_data FOR INSERT TO authenticated
WITH CHECK (office_code = (SELECT public.asc_current_office()));

CREATE POLICY asc_office_update
ON public.asc_office_data FOR UPDATE TO authenticated
USING (office_code = (SELECT public.asc_current_office()))
WITH CHECK (office_code = (SELECT public.asc_current_office()));

COMMIT;
NOTIFY pgrst, 'reload schema';

SELECT policyname, cmd
FROM pg_policies
WHERE schemaname='public' AND tablename='asc_office_data'
ORDER BY policyname;