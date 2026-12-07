-- 016_clics_construir.sql — Ubicación "construir" en el conteo de clics
--
-- La página /construir (construir en el terreno del cliente, v2.1.0) tiene sus propios botones de
-- WhatsApp: "Pedir cotización por WhatsApp" y "Preguntar por mi zona". `clics_venta` acepta solo
-- listas cerradas (CHECK), así que se agrega la ubicación `construir`. La opción de esos botones es
-- `construir` (ya existe): no cambia el CHECK de opciones.
--
-- Lista anterior (012): hero, precios, contacto, flotante, pie, inversionistas, casa, catalogo,
-- hermanos. `contacto` ya no la usa ningún botón (la sección salió en la v2.0.0), pero se queda
-- para no invalidar filas viejas.
-- Sin "if exists" a propósito (como la 003, la 006 y la 012): si el nombre del CHECK no coincide,
-- la transacción falla y no cambia nada. Ver docs/DECISIONES.md (2026-12-07).

begin;

-- Antes de cambiar el CHECK: ninguna fila existente debe quedar fuera de la lista nueva
do $$
declare
  fuera integer;
begin
  select count(*) into fuera
    from public.clics_venta
   where ubicacion not in ('hero', 'precios', 'contacto', 'flotante', 'pie', 'inversionistas',
                           'casa', 'catalogo', 'hermanos', 'construir');
  if fuera > 0 then
    raise exception 'ALTO: % filas de clics_venta tienen una ubicación fuera de la lista. No se aplicó nada.', fuera;
  end if;
end;
$$;

alter table public.clics_venta drop constraint clics_venta_ubicacion_check;

alter table public.clics_venta
  add constraint clics_venta_ubicacion_check
    check (ubicacion in ('hero', 'precios', 'contacto', 'flotante', 'pie', 'inversionistas',
                         'casa', 'catalogo', 'hermanos', 'construir'));

-- Comprobación: el CHECK nuevo acepta `construir` y sigue rechazando un valor fuera de la lista
do $$
declare
  definicion text;
begin
  select pg_get_constraintdef(oid) into definicion
    from pg_constraint
   where conrelid = 'public.clics_venta'::regclass
     and conname = 'clics_venta_ubicacion_check';
  if definicion is null or position('''construir''' in definicion) = 0 then
    raise exception 'ALTO: el CHECK nuevo no incluye construir. No se aplicó nada.';
  end if;
end;
$$;

-- Comprobación: anon y authenticated siguen sin ningún permiso sobre la tabla ni la vista
do $$
declare
  rol     text;
  objeto  text;
  permiso text;
begin
  foreach rol in array array['anon', 'authenticated'] loop
    foreach objeto in array array['public.clics_venta', 'public.clics_venta_resumen'] loop
      foreach permiso in array array['SELECT', 'INSERT', 'UPDATE', 'DELETE', 'TRUNCATE'] loop
        if has_table_privilege(rol, objeto, permiso) then
          raise exception 'ALTO: % tiene % sobre %. No se aplicó nada.', rol, permiso, objeto;
        end if;
      end loop;
    end loop;
  end loop;
end;
$$;

commit;
