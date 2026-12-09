-- ════════════════════════════════════════════════════════════════════════
--  Vincular · Ajustes a las funciones de permisos y a usuarios_app
--  Se puede correr más de una vez. Si falla, no aplica nada.
-- ════════════════════════════════════════════════════════════════════════
begin;

-- 1) Fijar el search_path de las funciones SECURITY DEFINER.
--    Sin esto, Postgres resuelve "usuarios_app" según el contexto de quien llama;
--    es la advertencia "function_search_path_mutable" del Security Advisor de Supabase.
alter function public.is_admin()      set search_path = public;
alter function public.get_user_sede() set search_path = public;

-- 2) Un email = un solo usuario de la app.
--    get_user_sede() toma "el primero" que encuentra: si un email estuviera repetido
--    con dos centros distintos, el usuario podría caer en cualquiera de los dos.
--    Si este paso falla con "could not create unique index", hay emails repetidos:
--    corré la consulta de abajo, pasame el resultado y no se aplica nada.
create unique index if not exists usuarios_app_email_unico
  on public.usuarios_app (lower(email));

commit;

-- (Solo si el paso 2 falló) ¿Qué emails están repetidos?
-- select lower(email) as email, count(*), array_agg(rol), array_agg(sede_id)
-- from public.usuarios_app group by 1 having count(*) > 1;
