-- 017_admin_edicion_p1.sql — Edición sin SQL en /admin, prioridad 1 (v2.2.0)
--
-- Plan aprobado: docs/ADMIN_EDICION_PLAN.md (2026-12-07). Esta migración:
--   1. Portada por referencia: `casas_venta_imagenes.publicacion_id` liga la foto de la tarjeta que
--      sale de un avance con su publicación (llave compuesta con la casa). El sitio arma el texto
--      alternativo (alt, og:image:alt, twitter:image:alt) con el título VIGENTE de la publicación:
--      corregir el título corrige todo (lo que hizo falta a mano con el SQL 18). La columna `alt`
--      se sigue guardando como respaldo. Se rellena para las fotos que ya existen.
--      La llave también impide en la base borrar una publicación cuya foto es la portada (además
--      del candado ALTO de admin_despublicar_avance). Es NO ACTION, no RESTRICT: al borrar una casa,
--      el borrado en cascada de sus fotos y publicaciones va en la misma sentencia y no se traba.
--   2. Avances archivados (borrado lógico): `avances.archivado_at`. Solo se archiva un avance que
--      NO está publicado (CHECK en la base); el portal de los clientes deja de mostrarlo; el
--      administrador lo sigue viendo y lo puede restaurar. Nada se borra (ni filas ni fotos).
--   3. Funciones nuevas:
--        admin_editar_avance(avance, fecha, título, descripción, video, orden de etapa)
--          cambia el avance del portal y, si está publicado, su copia pública en la MISMA
--          transacción (ligados por avances.publicacion_id, como hizo el SQL 17).
--        admin_archivar_avance(avance) / admin_restaurar_avance(avance)
--        admin_editar_modalidad(modalidad, nombre, precio, nota, disponible)
--          las modalidades nunca se borran: se retiran con disponible = false.
--      Funciones cambiadas: admin_elegir_portada (llena publicacion_id) y admin_publicar_avance
--      (no publica un avance archivado).
--   Todas: security definer, search_path vacío, es_admin() al inicio (42501 si no), candados ALTO,
--   registro en registro_admin con el antes y el después. Ejecución solo para `authenticated`.
-- Sin permisos nuevos de escritura en ninguna tabla para anon ni authenticated.
--
-- ANTES DE APLICAR: 004, 005, 009, 010, 011, 013 y 015 aplicadas.
-- Prueba con rollback: supabase/pruebas/017_admin_edicion_p1.sql.
-- Verificación de solo lectura: supabase/pruebas/017_verificacion.sql.
-- Ver docs/DECISIONES.md (2026-12-07).

begin;

-- ---------------------------------------------------------------------------------------
-- 1. Portada por referencia
-- ---------------------------------------------------------------------------------------

-- Para la llave compuesta (la publicación es de la MISMA casa que la foto)
alter table public.casas_venta_avances
  add constraint casas_venta_avances_id_casa unique (id, casa_id);

alter table public.casas_venta_imagenes add column publicacion_id uuid;

alter table public.casas_venta_imagenes
  add constraint casas_venta_imagenes_publicacion_fk
    foreign key (publicacion_id, casa_id)
    references public.casas_venta_avances (id, casa_id)
    on delete no action;

-- La ruta de una foto ligada es la de la copia pública de esa publicación
alter table public.casas_venta_imagenes
  add constraint casas_venta_imagenes_publicacion_ruta
    check (publicacion_id is null
           or ruta like casa_id::text || '/avances/' || publicacion_id::text || '/%');

comment on column public.casas_venta_imagenes.publicacion_id is
  'Publicación (casas_venta_avances) de la que sale la foto; el sitio arma el alt con su título vigente. Null en las fotos propias.';

-- Relleno: toda foto con ruta {casa}/avances/{publicación}/… queda ligada a su publicación
do $$
declare
  sueltas integer;
begin
  select count(*) into sueltas
    from public.casas_venta_imagenes i
   where i.ruta like i.casa_id::text || '/avances/%'
     and not exists (select 1 from public.casas_venta_avances x
                      where x.casa_id = i.casa_id
                        and i.ruta like i.casa_id::text || '/avances/' || x.id::text || '/%');
  if sueltas > 0 then
    raise exception 'ALTO: % fotos de casas_venta_imagenes tienen ruta de avance pero su publicación no existe. No se aplicó nada.', sueltas;
  end if;
end;
$$;

update public.casas_venta_imagenes i
   set publicacion_id = x.id
  from public.casas_venta_avances x
 where x.casa_id = i.casa_id
   and i.ruta like i.casa_id::text || '/avances/' || x.id::text || '/%';

do $$
declare
  sin_ligar integer;
begin
  select count(*) into sin_ligar
    from public.casas_venta_imagenes i
   where i.ruta like i.casa_id::text || '/avances/%' and i.publicacion_id is null;
  if sin_ligar > 0 then
    raise exception 'ALTO: % fotos de avance quedaron sin publicacion_id. No se aplicó nada.', sin_ligar;
  end if;
end;
$$;

-- ---------------------------------------------------------------------------------------
-- 2. Avances archivados (borrado lógico)
-- ---------------------------------------------------------------------------------------

alter table public.avances add column archivado_at timestamptz;

alter table public.avances
  add constraint avances_archivado_sin_publicar
    check (archivado_at is null or publicacion_id is null);

comment on column public.avances.archivado_at is
  'Borrado lógico: con fecha, el avance no se ve en el portal del cliente (el administrador lo ve y lo puede restaurar).';

-- El cliente deja de ver los archivados (el administrador sigue con avances_lee_admin, 009)
drop policy avances_lee_miembro on public.avances;
create policy avances_lee_miembro on public.avances
  for select to authenticated
  using (archivado_at is null
         and obra_id in (select m.obra_id from public.obra_miembros m
                         where m.user_id = (select auth.uid())));

-- ---------------------------------------------------------------------------------------
-- 3a. Elegir portada: igual que la 015, ahora con publicacion_id
-- ---------------------------------------------------------------------------------------

create or replace function public.admin_elegir_portada(
  p_publicacion_id uuid,
  p_foto text,
  p_ancho integer,
  p_alto integer
)
returns table (casa_id uuid, ruta text, fotos_casa integer)
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_pub      public.casas_venta_avances%rowtype;
  v_estado   text;
  v_ruta     text;
  v_anterior public.casas_venta_imagenes%rowtype;
  v_propias  int;
  v_total    int;
  v_obra     uuid;
begin
  if not public.es_admin() then
    raise exception 'no autorizado' using errcode = '42501';
  end if;

  select * into v_pub from public.casas_venta_avances x where x.id = p_publicacion_id;
  if not found then
    raise exception 'ALTO: no existe la publicación.';
  end if;
  select c.estado into v_estado from public.casas_venta c where c.id = v_pub.casa_id for update;
  if v_estado = 'vendida' then
    raise exception 'ALTO: la casa está vendida: no se ve en lo público.';
  end if;
  if not v_pub.visible then
    raise exception 'ALTO: la publicación todavía no se ve en la ficha; termínala primero.';
  end if;
  if p_foto is null or p_foto !~ '^[0-9]{2,3}\.jpg$' or not (p_foto = any (v_pub.fotos)) then
    raise exception 'ALTO: esa foto no está publicada en este avance.';
  end if;
  if p_ancho is null or p_alto is null
     or p_ancho not between 200 and 4000 or p_alto not between 200 and 4000 then
    raise exception 'ALTO: la foto debe medir entre 200 y 4000 px por lado.';
  end if;

  v_ruta := v_pub.casa_id::text || '/avances/' || v_pub.id::text || '/' || p_foto;
  if not exists (select 1 from storage.objects o where o.bucket_id = 'casas' and o.name = v_ruta) then
    raise exception 'ALTO: falta la foto en el bucket casas (%).', v_ruta;
  end if;
  if exists (select 1 from public.casas_venta_imagenes i where i.ruta = v_ruta and i.orden = 1 and i.tipo = 'foto') then
    raise exception 'ALTO: esa foto ya es la foto de la tarjeta.';
  end if;
  if exists (select 1 from public.casas_venta_imagenes i where i.ruta = v_ruta) then
    raise exception 'ALTO: esa foto ya está registrada como foto de la casa.';
  end if;

  select * into v_anterior from public.casas_venta_imagenes i
  where i.casa_id = v_pub.casa_id and i.tipo = 'foto' and i.orden = 1;
  if found and v_anterior.ruta like v_pub.casa_id::text || '/avances/%' then
    delete from public.casas_venta_imagenes i where i.id = v_anterior.id;
  end if;
  delete from public.casas_venta_imagenes i
  where i.casa_id = v_pub.casa_id and i.tipo = 'foto' and i.ruta like v_pub.casa_id::text || '/avances/%';

  select count(*) into v_propias from public.casas_venta_imagenes i
  where i.casa_id = v_pub.casa_id and i.tipo = 'foto';
  if v_propias > 48 or exists (select 1 from public.casas_venta_imagenes i
                               where i.casa_id = v_pub.casa_id and i.tipo = 'foto' and i.orden > 50) then
    raise exception 'ALTO: la casa tiene más de 48 fotos o alguna con orden mayor que 50; no se pueden renumerar.';
  end if;
  update public.casas_venta_imagenes i set orden = x.n + 50
  from (select y.id, row_number() over (order by y.orden, y.created_at) as n
        from public.casas_venta_imagenes y
        where y.casa_id = v_pub.casa_id and y.tipo = 'foto') x
  where i.id = x.id;
  update public.casas_venta_imagenes i set orden = i.orden - 49
  where i.casa_id = v_pub.casa_id and i.tipo = 'foto';

  -- El alt guardado es solo respaldo: el sitio lo arma con el título vigente de la publicación
  insert into public.casas_venta_imagenes (casa_id, tipo, orden, ruta, ancho, alto, alt, publicacion_id)
  values (v_pub.casa_id, 'foto', 1, v_ruta, p_ancho, p_alto,
          left('Foto de la obra: ' || v_pub.titulo, 300), v_pub.id);

  select count(*) into v_total from public.casas_venta_imagenes i
  where i.casa_id = v_pub.casa_id and i.tipo = 'foto';
  if v_total <> v_propias + 1
     or exists (select 1 from (select y.orden, row_number() over (order by y.orden) as n
                               from public.casas_venta_imagenes y
                               where y.casa_id = v_pub.casa_id and y.tipo = 'foto') z
                where z.orden <> z.n)
     or (select count(*) from public.casas_venta_imagenes i
         where i.casa_id = v_pub.casa_id and i.tipo = 'foto' and i.orden = 1 and i.ruta = v_ruta
           and i.publicacion_id = v_pub.id) <> 1 then
    raise exception 'ALTO: el orden de las fotos no quedó como se esperaba. No se cambió nada.';
  end if;

  select a.obra_id into v_obra from public.avances a where a.publicacion_id = v_pub.id;
  insert into public.registro_admin (user_id, accion, obra_id, detalle)
  values ((select auth.uid()), 'elegir_portada', v_obra,
          jsonb_build_object('casa_id', v_pub.casa_id, 'publicacion_id', v_pub.id, 'foto', p_foto,
                             'anterior', v_anterior.ruta));

  return query select v_pub.casa_id, v_ruta, v_total;
end;
$$;

-- ---------------------------------------------------------------------------------------
-- 3b. Publicar: igual que la 010, sin avances archivados
-- ---------------------------------------------------------------------------------------

create or replace function public.admin_publicar_avance(p_avance_id uuid)
returns table (publicacion_id uuid, casa_id uuid, carpeta text)
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_avance  public.avances%rowtype;
  v_casa    uuid;
  v_estado  text;
  v_id      uuid;
begin
  if not public.es_admin() then
    raise exception 'no autorizado' using errcode = '42501';
  end if;

  select * into v_avance from public.avances a where a.id = p_avance_id for update;
  if not found then
    raise exception 'ALTO: no existe el avance.';
  end if;
  if v_avance.archivado_at is not null then
    raise exception 'ALTO: el avance está archivado; restáuralo antes de publicarlo.';
  end if;
  if v_avance.publicacion_id is not null then
    raise exception 'ALTO: este avance ya está publicado en la ficha.';
  end if;
  select o.casa_id into v_casa from public.obras o where o.id = v_avance.obra_id;
  if v_casa is null then
    raise exception 'ALTO: la obra no está ligada a una casa del catálogo.';
  end if;
  select c.estado into v_estado from public.casas_venta c where c.id = v_casa;
  if v_estado = 'vendida' then
    raise exception 'ALTO: la casa está vendida: lo publicado quedó congelado.';
  end if;

  insert into public.casas_venta_avances (casa_id, fecha, titulo, descripcion, video_url)
  values (v_casa, v_avance.fecha, v_avance.titulo, v_avance.descripcion, v_avance.video_url)
  returning id into v_id;

  update public.avances a set publicacion_id = v_id where a.id = v_avance.id;

  insert into public.registro_admin (user_id, accion, obra_id, detalle)
  values ((select auth.uid()), 'publicar_avance', v_avance.obra_id,
          jsonb_build_object('avance_id', v_avance.id, 'publicacion_id', v_id, 'casa_id', v_casa));

  return query select v_id, v_casa, v_casa::text || '/avances/' || v_id::text || '/';
end;
$$;

-- ---------------------------------------------------------------------------------------
-- 3c. Editar un avance (portal y copia pública en una sola transacción)
-- ---------------------------------------------------------------------------------------

create function public.admin_editar_avance(
  p_avance_id    uuid,
  p_fecha        date,
  p_titulo       text,
  p_descripcion  text default null,
  p_video_url    text default null,
  p_etapa_orden  smallint default null
)
returns table (avance_id uuid, publicacion_id uuid, cambio boolean)
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_avance       public.avances%rowtype;
  v_titulo       text := nullif(trim(p_titulo), '');
  v_descripcion  text := nullif(trim(p_descripcion), '');
  v_video        text := nullif(trim(p_video_url), '');
  v_etapa        uuid;
  v_antes        jsonb;
  v_despues      jsonb;
begin
  if not public.es_admin() then
    raise exception 'no autorizado' using errcode = '42501';
  end if;

  select * into v_avance from public.avances a where a.id = p_avance_id for update;
  if not found then
    raise exception 'ALTO: no existe el avance.';
  end if;
  if v_avance.archivado_at is not null then
    raise exception 'ALTO: el avance está archivado; restáuralo antes de editarlo.';
  end if;
  if p_fecha is null or v_titulo is null then
    raise exception 'ALTO: la fecha y el título del avance son obligatorios.';
  end if;
  if char_length(v_titulo) not between 2 and 160 then
    raise exception 'ALTO: el título debe tener entre 2 y 160 caracteres.';
  end if;
  if v_descripcion is not null and char_length(v_descripcion) > 4000 then
    raise exception 'ALTO: la descripción no puede pasar de 4000 caracteres.';
  end if;
  if v_video is not null and (char_length(v_video) > 300 or v_video !~
      '^https://((www\.|m\.)?youtube\.com|youtu\.be|(www\.)?vimeo\.com)/') then
    raise exception 'ALTO: el video debe ser un enlace de YouTube o Vimeo.';
  end if;
  if p_etapa_orden is not null then
    select e.id into v_etapa from public.etapas e
    where e.obra_id = v_avance.obra_id and e.orden = p_etapa_orden;
    if v_etapa is null then
      raise exception 'ALTO: la obra no tiene etapa de orden %.', p_etapa_orden;
    end if;
  end if;
  if exists (select 1 from public.avances a
             where a.obra_id = v_avance.obra_id and a.id <> v_avance.id
               and a.fecha = p_fecha and lower(trim(a.titulo)) = lower(v_titulo)) then
    raise exception 'ALTO: esta obra ya tiene otro avance con esa fecha y ese título.';
  end if;

  v_antes := jsonb_build_object('fecha', v_avance.fecha, 'titulo', v_avance.titulo,
               'descripcion', v_avance.descripcion, 'video_url', v_avance.video_url,
               'etapa_id', v_avance.etapa_id);
  v_despues := jsonb_build_object('fecha', p_fecha, 'titulo', v_titulo,
               'descripcion', v_descripcion, 'video_url', v_video, 'etapa_id', v_etapa);
  if v_antes = v_despues then
    return query select v_avance.id, v_avance.publicacion_id, false;
    return;
  end if;

  update public.avances a
     set fecha = p_fecha, titulo = v_titulo, descripcion = v_descripcion,
         video_url = v_video, etapa_id = v_etapa
   where a.id = v_avance.id;

  -- La copia pública cambia en la misma transacción: nunca quedan distintas
  if v_avance.publicacion_id is not null then
    update public.casas_venta_avances x
       set fecha = p_fecha, titulo = v_titulo, descripcion = v_descripcion, video_url = v_video
     where x.id = v_avance.publicacion_id;
    if not found then
      raise exception 'ALTO: el avance dice estar publicado pero no existe su copia pública. No se cambió nada.';
    end if;
  end if;

  insert into public.registro_admin (user_id, accion, obra_id, detalle)
  values ((select auth.uid()), 'editar_avance', v_avance.obra_id,
          jsonb_build_object('avance_id', v_avance.id, 'publicacion_id', v_avance.publicacion_id,
                             'antes', v_antes, 'despues', v_despues));

  return query select v_avance.id, v_avance.publicacion_id, true;
end;
$$;

-- ---------------------------------------------------------------------------------------
-- 3d. Archivar y restaurar (borrado lógico)
-- ---------------------------------------------------------------------------------------

create function public.admin_archivar_avance(p_avance_id uuid)
returns table (avance_id uuid, archivado_at timestamptz)
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_avance public.avances%rowtype;
  v_fecha  timestamptz := now();
begin
  if not public.es_admin() then
    raise exception 'no autorizado' using errcode = '42501';
  end if;
  select * into v_avance from public.avances a where a.id = p_avance_id for update;
  if not found then
    raise exception 'ALTO: no existe el avance.';
  end if;
  if v_avance.archivado_at is not null then
    raise exception 'ALTO: el avance ya está archivado.';
  end if;
  if v_avance.publicacion_id is not null then
    raise exception 'ALTO: el avance está publicado en la ficha; quítalo de la ficha antes de archivarlo.';
  end if;

  update public.avances a set archivado_at = v_fecha where a.id = v_avance.id;

  insert into public.registro_admin (user_id, accion, obra_id, detalle)
  values ((select auth.uid()), 'archivar_avance', v_avance.obra_id,
          jsonb_build_object('avance_id', v_avance.id, 'fecha', v_avance.fecha, 'titulo', v_avance.titulo));

  return query select v_avance.id, v_fecha;
end;
$$;

create function public.admin_restaurar_avance(p_avance_id uuid)
returns table (avance_id uuid)
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_avance public.avances%rowtype;
begin
  if not public.es_admin() then
    raise exception 'no autorizado' using errcode = '42501';
  end if;
  select * into v_avance from public.avances a where a.id = p_avance_id for update;
  if not found then
    raise exception 'ALTO: no existe el avance.';
  end if;
  if v_avance.archivado_at is null then
    raise exception 'ALTO: el avance no está archivado.';
  end if;

  update public.avances a set archivado_at = null where a.id = v_avance.id;

  insert into public.registro_admin (user_id, accion, obra_id, detalle)
  values ((select auth.uid()), 'restaurar_avance', v_avance.obra_id,
          jsonb_build_object('avance_id', v_avance.id, 'archivado_at', v_avance.archivado_at));

  return query select v_avance.id;
end;
$$;

-- ---------------------------------------------------------------------------------------
-- 3e. Editar una modalidad (nombre, precio, nota, disponible). Nunca se borra.
-- ---------------------------------------------------------------------------------------

create function public.admin_editar_modalidad(
  p_modalidad_id  uuid,
  p_nombre        text,
  p_precio_usd    integer,
  p_nota          text,
  p_disponible    boolean
)
returns table (modalidad_id uuid, casa_id uuid, cambio boolean)
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_mod      public.casas_venta_modalidades%rowtype;
  v_estado   text;
  v_nombre   text := nullif(trim(p_nombre), '');
  v_nota     text := nullif(trim(p_nota), '');
  v_antes    jsonb;
  v_despues  jsonb;
begin
  if not public.es_admin() then
    raise exception 'no autorizado' using errcode = '42501';
  end if;

  select * into v_mod from public.casas_venta_modalidades m where m.id = p_modalidad_id;
  if not found then
    raise exception 'ALTO: no existe la modalidad.';
  end if;
  -- Un cambio a la vez por casa (bloquea la casa): la regla de "al menos una disponible" mira todas
  select c.estado into v_estado from public.casas_venta c where c.id = v_mod.casa_id for update;
  perform 1 from public.casas_venta_modalidades m where m.id = v_mod.id for update;

  if v_nombre is null or char_length(v_nombre) not between 2 and 80 then
    raise exception 'ALTO: el nombre debe tener entre 2 y 80 caracteres.';
  end if;
  if p_precio_usd is not null and p_precio_usd not between 1000 and 5000000 then
    raise exception 'ALTO: el precio debe estar entre $1,000 y $5,000,000 (o vacío: "Consultar").';
  end if;
  if v_nota is not null and char_length(v_nota) not between 2 and 200 then
    raise exception 'ALTO: la nota debe tener entre 2 y 200 caracteres.';
  end if;
  if p_disponible is null then
    raise exception 'ALTO: falta indicar si la modalidad está disponible.';
  end if;
  if exists (select 1 from public.casas_venta_modalidades m
             where m.casa_id = v_mod.casa_id and m.id <> v_mod.id
               and lower(trim(m.nombre)) = lower(v_nombre)) then
    raise exception 'ALTO: esta casa ya tiene otra modalidad con ese nombre.';
  end if;
  -- Una casa a la venta no se queda sin ninguna forma de comprarla
  if not p_disponible and v_mod.disponible and v_estado in ('en_construccion', 'terminada')
     and not exists (select 1 from public.casas_venta_modalidades m
                     where m.casa_id = v_mod.casa_id and m.id <> v_mod.id and m.disponible) then
    raise exception 'ALTO: es la única modalidad disponible de una casa a la venta; deja otra disponible antes de retirarla.';
  end if;

  v_antes := jsonb_build_object('nombre', v_mod.nombre, 'precio_usd', v_mod.precio_usd,
               'nota', v_mod.nota, 'disponible', v_mod.disponible);
  v_despues := jsonb_build_object('nombre', v_nombre, 'precio_usd', p_precio_usd,
               'nota', v_nota, 'disponible', p_disponible);
  if v_antes = v_despues then
    return query select v_mod.id, v_mod.casa_id, false;
    return;
  end if;

  update public.casas_venta_modalidades m
     set nombre = v_nombre, precio_usd = p_precio_usd, nota = v_nota, disponible = p_disponible
   where m.id = v_mod.id;

  insert into public.registro_admin (user_id, accion, obra_id, detalle)
  values ((select auth.uid()), 'editar_modalidad', null,
          jsonb_build_object('modalidad_id', v_mod.id, 'casa_id', v_mod.casa_id,
                             'antes', v_antes, 'despues', v_despues));

  return query select v_mod.id, v_mod.casa_id, true;
end;
$$;

-- ---------------------------------------------------------------------------------------
-- 4. Permisos: solo `authenticated` ejecuta (y cada función revisa es_admin())
-- ---------------------------------------------------------------------------------------

revoke all on function public.admin_editar_avance(uuid, date, text, text, text, smallint) from public, anon;
revoke all on function public.admin_archivar_avance(uuid) from public, anon;
revoke all on function public.admin_restaurar_avance(uuid) from public, anon;
revoke all on function public.admin_editar_modalidad(uuid, text, integer, text, boolean) from public, anon;
revoke all on function public.admin_elegir_portada(uuid, text, integer, integer) from public, anon;
revoke all on function public.admin_publicar_avance(uuid) from public, anon;
grant execute on function public.admin_editar_avance(uuid, date, text, text, text, smallint) to authenticated;
grant execute on function public.admin_archivar_avance(uuid) to authenticated;
grant execute on function public.admin_restaurar_avance(uuid) to authenticated;
grant execute on function public.admin_editar_modalidad(uuid, text, integer, text, boolean) to authenticated;
grant execute on function public.admin_elegir_portada(uuid, text, integer, integer) to authenticated;
grant execute on function public.admin_publicar_avance(uuid) to authenticated;

comment on function public.admin_editar_avance(uuid, date, text, text, text, smallint) is
  'Panel /admin: edita un avance del portal y, si está publicado, su copia pública, en una transacción.';
comment on function public.admin_archivar_avance(uuid) is
  'Panel /admin: archiva (borrado lógico) un avance no publicado; el portal deja de mostrarlo.';
comment on function public.admin_restaurar_avance(uuid) is
  'Panel /admin: restaura un avance archivado.';
comment on function public.admin_editar_modalidad(uuid, text, integer, text, boolean) is
  'Panel /admin: nombre, precio, nota y disponible de una modalidad. Las modalidades no se borran.';

-- ---------------------------------------------------------------------------------------
-- 5. Comprobaciones finales (si algo falla, no se aplica nada)
-- ---------------------------------------------------------------------------------------

do $$
declare
  rol      text;
  tabla    text;
  permiso  text;
  funcion  text;
begin
  -- Sin escritura directa para anon ni authenticated en las tablas tocadas
  foreach rol in array array['anon', 'authenticated'] loop
    foreach tabla in array array['public.avances', 'public.casas_venta_avances',
                                 'public.casas_venta_imagenes', 'public.casas_venta_modalidades',
                                 'public.registro_admin'] loop
      foreach permiso in array array['INSERT', 'UPDATE', 'DELETE', 'TRUNCATE'] loop
        if has_table_privilege(rol, tabla, permiso) then
          raise exception 'ALTO: % tiene % sobre %. No se aplicó nada.', rol, permiso, tabla;
        end if;
      end loop;
    end loop;
  end loop;

  -- Funciones: security definer, anon sin ejecución, authenticated con ejecución
  foreach funcion in array array[
    'public.admin_editar_avance(uuid, date, text, text, text, smallint)',
    'public.admin_archivar_avance(uuid)',
    'public.admin_restaurar_avance(uuid)',
    'public.admin_editar_modalidad(uuid, text, integer, text, boolean)',
    'public.admin_elegir_portada(uuid, text, integer, integer)',
    'public.admin_publicar_avance(uuid)'] loop
    if not (select p.prosecdef from pg_proc p where p.oid = funcion::regprocedure) then
      raise exception 'ALTO: % no es security definer. No se aplicó nada.', funcion;
    end if;
    if has_function_privilege('anon', funcion, 'EXECUTE') then
      raise exception 'ALTO: anon puede ejecutar %. No se aplicó nada.', funcion;
    end if;
    if not has_function_privilege('authenticated', funcion, 'EXECUTE') then
      raise exception 'ALTO: authenticated no puede ejecutar %. No se aplicó nada.', funcion;
    end if;
  end loop;
end;
$$;

commit;
