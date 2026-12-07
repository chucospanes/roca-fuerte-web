-- Verificación de la migración 017. SOLO LECTURA: no cambia nada.
-- Se corre en el SQL Editor después de aplicar 017. Devuelve una fila por comprobación con
-- `ok` = true o false; todas deben salir en true. Pegar el resultado completo.

with funciones(firma) as (
  values ('public.admin_editar_avance(uuid, date, text, text, text, smallint)'),
         ('public.admin_archivar_avance(uuid)'),
         ('public.admin_restaurar_avance(uuid)'),
         ('public.admin_editar_modalidad(uuid, text, integer, text, boolean)'),
         ('public.admin_elegir_portada(uuid, text, integer, integer)'),
         ('public.admin_publicar_avance(uuid)')
),
tablas(nombre) as (
  values ('public.avances'), ('public.casas_venta_avances'), ('public.casas_venta_imagenes'),
         ('public.casas_venta_modalidades'), ('public.registro_admin')
)
select 'columna avances.archivado_at' as comprobacion,
       exists (select 1 from information_schema.columns
               where table_schema = 'public' and table_name = 'avances'
                 and column_name = 'archivado_at' and data_type = 'timestamp with time zone') as ok,
       null::text as detalle
union all
select 'columna casas_venta_imagenes.publicacion_id',
       exists (select 1 from information_schema.columns
               where table_schema = 'public' and table_name = 'casas_venta_imagenes'
                 and column_name = 'publicacion_id' and data_type = 'uuid'),
       null
union all
select 'llave casas_venta_imagenes_publicacion_fk (publicación de la misma casa)',
       exists (select 1 from pg_constraint
               where conrelid = 'public.casas_venta_imagenes'::regclass
                 and conname = 'casas_venta_imagenes_publicacion_fk' and contype = 'f'),
       (select pg_get_constraintdef(oid) from pg_constraint
         where conrelid = 'public.casas_venta_imagenes'::regclass and conname = 'casas_venta_imagenes_publicacion_fk')
union all
select 'CHECK avances_archivado_sin_publicar',
       exists (select 1 from pg_constraint
               where conrelid = 'public.avances'::regclass and conname = 'avances_archivado_sin_publicar'),
       null
union all
select 'relleno: toda foto de avance tiene publicacion_id',
       not exists (select 1 from public.casas_venta_imagenes i
                   where i.ruta like i.casa_id::text || '/avances/%' and i.publicacion_id is null),
       (select count(*)::text || ' fotos ligadas' from public.casas_venta_imagenes where publicacion_id is not null)
union all
select 'política avances_lee_miembro oculta los archivados',
       exists (select 1 from pg_policies
               where schemaname = 'public' and tablename = 'avances' and policyname = 'avances_lee_miembro'
                 and qual like '%archivado_at IS NULL%'),
       (select qual from pg_policies
         where schemaname = 'public' and tablename = 'avances' and policyname = 'avances_lee_miembro')
union all
select 'función ' || f.firma || ': security definer, search_path vacío',
       p.prosecdef and coalesce(array_to_string(p.proconfig, ','), '') like '%search_path=""%',
       array_to_string(p.proconfig, ',')
  from funciones f join pg_proc p on p.oid = f.firma::regprocedure
union all
select 'función ' || f.firma || ': authenticated ejecuta, anon y public no',
       has_function_privilege('authenticated', f.firma, 'EXECUTE')
         and not has_function_privilege('anon', f.firma, 'EXECUTE')
         and not exists (select 1 from pg_proc p, aclexplode(p.proacl) a
                         where p.oid = f.firma::regprocedure and a.grantee = 0 and a.privilege_type = 'EXECUTE'),
       null
  from funciones f
union all
select 'tabla ' || t.nombre || ': anon y authenticated sin INSERT, UPDATE, DELETE ni TRUNCATE',
       not (has_table_privilege('anon', t.nombre, 'INSERT') or has_table_privilege('anon', t.nombre, 'UPDATE')
            or has_table_privilege('anon', t.nombre, 'DELETE') or has_table_privilege('anon', t.nombre, 'TRUNCATE')
            or has_table_privilege('authenticated', t.nombre, 'INSERT') or has_table_privilege('authenticated', t.nombre, 'UPDATE')
            or has_table_privilege('authenticated', t.nombre, 'DELETE') or has_table_privilege('authenticated', t.nombre, 'TRUNCATE')),
       null
  from tablas t;
