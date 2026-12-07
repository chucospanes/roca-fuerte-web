-- Prueba de la migración 017 (edición sin SQL en /admin, P1). NO es una migración.
--
-- Se corre en el SQL Editor de Supabase DESPUÉS de aplicar 017, con aprobación del usuario.
-- Todo corre en un solo bloque DO que SIEMPRE termina en error, y el error revierte todo:
--   "PRUEBA SUPERADA: ..."  → todo bien (y revertido).
--   "FALLA: ..."            → algo no cumple; también revertido.
--
-- Datos: administrador A; cliente C (miembro de la obra 1, NO administrador). Casa P publicada en
-- construcción con dos modalidades disponibles (m1, m2); casa R publicada con una sola (r1); casa Q
-- publicada (para probar el borrado en cascada). Obra 1 → P con los avances a1 (publicado en p1,
-- visible, 01–02.jpg), a2 y a3 (sin publicar). Obra 2 → Q con q_av (publicado en q1). Los archivos de
-- Storage se simulan con filas en storage.objects.
--
-- Comprueba:
--   1. Cliente C y anon: las 4 funciones nuevas dan 42501; C no puede escribir directo en avances,
--      casas_venta_avances, casas_venta_imagenes ni casas_venta_modalidades. Nada cambia.
--   2. Portada por referencia: elegir p1/01.jpg como portada deja publicacion_id = p1.
--   3. Editar a1 (publicado): título, descripción, fecha y video cambian en avances Y en
--      casas_venta_avances; el registro guarda antes y después. Repetir sin cambios: cambio = false
--      y sin fila nueva en el registro.
--   4. Candados de editar (sin cambios): título vacío, video que no es YouTube/Vimeo, etapa que no
--      existe, misma fecha y título que otro avance de la obra, avance inexistente.
--   5. Archivar: a1 (publicado) no se puede; a2 sí. El cliente C deja de ver a2 y el administrador lo
--      sigue viendo. a2 archivado no se edita ni se publica; restaurarlo lo devuelve al cliente.
--      La base rechaza archivar a mano un avance publicado (CHECK).
--   6. Llave de la portada: borrar a mano la publicación p1 (portada) falla; quitar de la ficha a1
--      sigue frenado por su candado. Borrar la casa Q (con portada de su avance) sí funciona en
--      cascada.
--   7. Modalidades: editar nombre, precio y nota de m1; retirar m1 (m2 sigue disponible); retirar m2
--      se frena (sería la única); nombre repetido, precio fuera de rango y retirar r1 (única de R) se
--      frenan; precio vacío ("Consultar") se acepta.
--   8. Registro: las filas esperadas de cada acción, ninguna de los candados.
-- Roles: `set_config('role', 'authenticated' | 'anon', true)` equivale a SET LOCAL ROLE, y
-- `set_config('role', 'none', true)` a RESET ROLE (vuelve al rol del editor SQL). Las tablas sin
-- SELECT para authenticated (registro_admin) se leen SIEMPRE después de volver al rol del editor.
-- Después de correrla se puede confirmar con lecturas que no quedó nada:
--   select count(*) from public.casas_venta where slug like 'prueba-017-%';  -- 0

do $prueba$
declare
  usuario_a  constant uuid := 'c0000000-0000-4000-8000-000000017a01';
  usuario_c  constant uuid := 'c0000000-0000-4000-8000-000000017a02';
  casa_p     constant uuid := 'c0000000-0000-4000-8000-000000017b01';
  casa_r     constant uuid := 'c0000000-0000-4000-8000-000000017b02';
  casa_q     constant uuid := 'c0000000-0000-4000-8000-000000017b03';
  m1         constant uuid := 'c0000000-0000-4000-8000-000000017f01';
  m2         constant uuid := 'c0000000-0000-4000-8000-000000017f02';
  r1         constant uuid := 'c0000000-0000-4000-8000-000000017f03';
  obra_1     constant uuid := 'c0000000-0000-4000-8000-000000017d01';
  obra_2     constant uuid := 'c0000000-0000-4000-8000-000000017d02';
  etapa_1    constant uuid := 'c0000000-0000-4000-8000-000000017e11';
  a1         constant uuid := 'c0000000-0000-4000-8000-000000017e01';
  a2         constant uuid := 'c0000000-0000-4000-8000-000000017e02';
  a3         constant uuid := 'c0000000-0000-4000-8000-000000017e03';
  q_av       constant uuid := 'c0000000-0000-4000-8000-000000017e04';
  p1         constant uuid := 'c0000000-0000-4000-8000-000000017c01';
  q1         constant uuid := 'c0000000-0000-4000-8000-000000017c02';
  nada       constant uuid := 'c0000000-0000-4000-8000-000000017fff';
  caso       record;
  sentencia  text;
  n          bigint;
  fila       record;
  registros  bigint;
begin
  -- -------------------------------------------------------------------------------------
  -- Datos de prueba (como el rol del SQL Editor, que salta RLS)
  -- -------------------------------------------------------------------------------------
  insert into auth.users (id, email, aud, role) values
    (usuario_a, 'prueba-admin-017@ejemplo.invalid',   'authenticated', 'authenticated'),
    (usuario_c, 'prueba-cliente-017@ejemplo.invalid', 'authenticated', 'authenticated');
  insert into public.administradores (user_id) values (usuario_a);

  insert into public.casas_venta
    (id, slug, publicada, nombre, distrito, municipio, departamento, estado, lote_frente_m, lote_fondo_m)
  values
    (casa_p, 'prueba-017-p', true, 'Casa de prueba P', 'Distrito P', 'Municipio P', 'La Libertad', 'en_construccion', 5, 20),
    (casa_r, 'prueba-017-r', true, 'Casa de prueba R', 'Distrito R', 'Municipio R', 'La Libertad', 'en_construccion', 5, 20),
    (casa_q, 'prueba-017-q', true, 'Casa de prueba Q', 'Distrito Q', 'Municipio Q', 'La Libertad', 'en_construccion', 5, 20);
  insert into public.casas_venta_modalidades
    (id, casa_id, orden, nombre, lote_frente_m, lote_fondo_m, estacionamientos, precio_usd, disponible)
  values
    (m1, casa_p, 1, 'Casa con lote chico',   5, 20, 1, 69000, true),
    (m2, casa_p, 2, 'Casa con lote grande', 10, 20, 2, 85000, true),
    (r1, casa_r, 1, 'Única forma de R',      5, 20, 1, 70000, true);

  insert into public.obras (id, nombre, modalidad, casa_id) values
    (obra_1, 'Obra de prueba 017 (1)', 'compra', casa_p),
    (obra_2, 'Obra de prueba 017 (2)', 'compra', casa_q);
  insert into public.obra_miembros (obra_id, user_id) values (obra_1, usuario_c);
  insert into public.etapas (id, obra_id, orden, nombre) values (etapa_1, obra_1, 1, 'Terracería');

  insert into public.casas_venta_avances (id, casa_id, fecha, titulo, fotos, visible) values
    (p1, casa_p, '2026-12-01', 'Titulo con erorr', '{01.jpg,02.jpg}', true),
    (q1, casa_q, '2026-12-01', 'Avance de Q',      '{01.jpg}',        true);
  insert into public.avances (id, obra_id, fecha, titulo, publicacion_id) values
    (a1, obra_1, '2026-12-01', 'Titulo con erorr', p1),
    (a2, obra_1, '2026-12-02', 'Segundo avance',   null),
    (a3, obra_1, '2026-12-03', 'Tercer avance',    null),
    (q_av, obra_2, '2026-12-01', 'Avance de Q',    q1);

  begin
    insert into storage.objects (bucket_id, name) values
      ('casas', casa_p::text || '/avances/' || p1::text || '/01.jpg'),
      ('casas', casa_p::text || '/avances/' || p1::text || '/02.jpg'),
      ('casas', casa_q::text || '/avances/' || q1::text || '/01.jpg');
  exception when others then
    raise exception 'FALLA preparación: no se pudieron simular los archivos en storage.objects: %', sqlerrm;
  end;

  -- -------------------------------------------------------------------------------------
  -- 1. Cliente C (autenticado, no administrador) y anon: rechazados
  -- -------------------------------------------------------------------------------------
  perform set_config('request.jwt.claims',
    json_build_object('sub', usuario_c, 'role', 'authenticated')::text, true);
  perform set_config('role', 'authenticated', true);
  foreach sentencia in array array[
    format('select * from public.admin_editar_avance(%L, %L, %L)', a1, '2026-12-01', 'Intruso'),
    format('select * from public.admin_archivar_avance(%L)', a2),
    format('select * from public.admin_restaurar_avance(%L)', a2),
    format('select * from public.admin_editar_modalidad(%L, %L, 1000, null, true)', m1, 'Intruso'),
    format('update public.avances set titulo = %L where id = %L', 'Intruso', a1),
    format('update public.avances set archivado_at = now() where id = %L', a2),
    format('update public.casas_venta_avances set titulo = %L where id = %L', 'Intruso', p1),
    format('update public.casas_venta_imagenes set alt = %L where casa_id = %L', 'Intruso', casa_p),
    format('update public.casas_venta_modalidades set precio_usd = 1000 where id = %L', m1)
  ] loop
    begin
      execute sentencia;
      raise exception 'FALLA 1: el cliente pudo: %', sentencia;
    exception when insufficient_privilege then null;
    end;
  end loop;
  perform set_config('role', 'none', true);

  perform set_config('request.jwt.claims', json_build_object('role', 'anon')::text, true);
  perform set_config('role', 'anon', true);
  foreach sentencia in array array[
    format('select * from public.admin_editar_avance(%L, %L, %L)', a1, '2026-12-01', 'Intruso'),
    format('select * from public.admin_archivar_avance(%L)', a2),
    format('select * from public.admin_restaurar_avance(%L)', a2),
    format('select * from public.admin_editar_modalidad(%L, %L, 1000, null, true)', m1, 'Intruso')
  ] loop
    begin
      execute sentencia;
      raise exception 'FALLA 1: anon pudo: %', sentencia;
    exception when insufficient_privilege then null;
    end;
  end loop;
  perform set_config('role', 'none', true);

  if exists (select 1 from public.avances where id in (a1, a2) and (titulo = 'Intruso' or archivado_at is not null))
     or exists (select 1 from public.casas_venta_avances where id = p1 and titulo <> 'Titulo con erorr')
     or exists (select 1 from public.casas_venta_modalidades where id = m1 and (precio_usd <> 69000 or nombre <> 'Casa con lote chico')) then
    raise exception 'FALLA 1: algo cambió tras los intentos rechazados';
  end if;

  -- -------------------------------------------------------------------------------------
  -- Desde aquí, administrador A
  -- -------------------------------------------------------------------------------------
  perform set_config('request.jwt.claims',
    json_build_object('sub', usuario_a, 'role', 'authenticated')::text, true);
  perform set_config('role', 'authenticated', true);

  -- 2. Portada por referencia
  perform * from public.admin_elegir_portada(p1, '01.jpg', 1600, 1200);
  select count(*) into n from public.casas_venta_imagenes
   where casa_id = casa_p and orden = 1 and tipo = 'foto' and publicacion_id = p1;
  if n <> 1 then raise exception 'FALLA 2: la portada no quedó ligada a su publicación (publicacion_id)'; end if;
  perform * from public.admin_elegir_portada(q1, '01.jpg', 1600, 1200);

  -- 3. Editar a1 (publicado): las dos tablas a la vez
  select * into fila from public.admin_editar_avance(a1, '2026-12-05', 'Título corregido',
    'Texto corregido', 'https://youtu.be/abc123', 1::smallint);
  if not fila.cambio or fila.publicacion_id is distinct from p1 then
    raise exception 'FALLA 3: editar_avance no informó el cambio (%)', fila;
  end if;
  if not exists (select 1 from public.avances where id = a1 and fecha = '2026-12-05'
                   and titulo = 'Título corregido' and descripcion = 'Texto corregido'
                   and video_url = 'https://youtu.be/abc123' and etapa_id = etapa_1)
     or not exists (select 1 from public.casas_venta_avances where id = p1 and fecha = '2026-12-05'
                   and titulo = 'Título corregido' and descripcion = 'Texto corregido'
                   and video_url = 'https://youtu.be/abc123') then
    raise exception 'FALLA 3: el avance y su copia pública no quedaron iguales';
  end if;
  -- registro_admin no tiene SELECT para authenticated (009, a propósito): se lee como el rol del
  -- editor SQL y se vuelve a authenticated para seguir llamando a las funciones.
  perform set_config('role', 'none', true);
  if not exists (select 1 from public.registro_admin where accion = 'editar_avance' and user_id = usuario_a
                   and detalle->'antes'->>'titulo' = 'Titulo con erorr'
                   and detalle->'despues'->>'titulo' = 'Título corregido') then
    raise exception 'FALLA 3: el registro no guardó el antes y el después';
  end if;
  select count(*) into registros from public.registro_admin where user_id = usuario_a;
  perform set_config('role', 'authenticated', true);
  select * into fila from public.admin_editar_avance(a1, '2026-12-05', '  Título corregido ',
    'Texto corregido', 'https://youtu.be/abc123', 1::smallint);
  if fila.cambio then raise exception 'FALLA 3: sin cambios reales informó cambio = true'; end if;
  perform set_config('role', 'none', true);
  select count(*) into n from public.registro_admin where user_id = usuario_a;
  if n <> registros then raise exception 'FALLA 3: sin cambios reales escribió en el registro'; end if;
  perform set_config('role', 'authenticated', true);

  -- 4. Candados de editar
  for caso in
    select * from (values
      (format('select * from public.admin_editar_avance(%L, %L, %L)', a1, '2026-12-05', '   '), 'ALTO: la fecha y el título%'),
      (format('select * from public.admin_editar_avance(%L, %L, %L, null, %L)', a1, '2026-12-05', 'Título corregido', 'https://tiktok.com/@x/1'), 'ALTO: el video debe ser%'),
      (format('select * from public.admin_editar_avance(%L, %L, %L, null, null, 9::smallint)', a1, '2026-12-05', 'Título corregido'), 'ALTO: la obra no tiene etapa%'),
      (format('select * from public.admin_editar_avance(%L, %L, %L)', a3, '2026-12-02', 'segundo AVANCE'), 'ALTO: esta obra ya tiene otro avance%'),
      (format('select * from public.admin_editar_avance(%L, %L, %L)', nada, '2026-12-05', 'Algo'), 'ALTO: no existe el avance%')
    ) as t(sentencia, patron)
  loop
    begin
      execute caso.sentencia;
      raise exception 'FALLA 4: no se detuvo: %', caso.sentencia;
    exception when raise_exception then
      if sqlerrm not like caso.patron then
        raise exception 'FALLA 4: % dio "%" (se esperaba %)', caso.sentencia, sqlerrm, caso.patron;
      end if;
    end;
  end loop;
  if not exists (select 1 from public.avances where id = a1 and titulo = 'Título corregido')
     or not exists (select 1 from public.avances where id = a3 and titulo = 'Tercer avance') then
    raise exception 'FALLA 4: un candado cambió algo';
  end if;

  -- 5. Archivar y restaurar
  begin
    perform * from public.admin_archivar_avance(a1);
    raise exception 'FALLA 5: archivó un avance publicado';
  exception when raise_exception then
    if sqlerrm not like 'ALTO: el avance está publicado%' then raise exception 'FALLA 5: %', sqlerrm; end if;
  end;
  perform * from public.admin_archivar_avance(a2);
  if not exists (select 1 from public.avances where id = a2 and archivado_at is not null) then
    raise exception 'FALLA 5: a2 no quedó archivado';
  end if;
  for caso in
    select * from (values
      (format('select * from public.admin_archivar_avance(%L)', a2), 'ALTO: el avance ya está archivado%'),
      (format('select * from public.admin_editar_avance(%L, %L, %L)', a2, '2026-12-02', 'Otro'), 'ALTO: el avance está archivado%'),
      (format('select * from public.admin_publicar_avance(%L)', a2), 'ALTO: el avance está archivado%'),
      (format('select * from public.admin_restaurar_avance(%L)', a3), 'ALTO: el avance no está archivado%')
    ) as t(sentencia, patron)
  loop
    begin
      execute caso.sentencia;
      raise exception 'FALLA 5: no se detuvo: %', caso.sentencia;
    exception when raise_exception then
      if sqlerrm not like caso.patron then
        raise exception 'FALLA 5: % dio "%" (se esperaba %)', caso.sentencia, sqlerrm, caso.patron;
      end if;
    end;
  end loop;
  -- El administrador sigue viendo el archivado
  select count(*) into n from public.avances where id = a2;
  if n <> 1 then raise exception 'FALLA 5: el administrador dejó de ver el avance archivado'; end if;
  perform set_config('role', 'none', true);

  -- El cliente C ya no lo ve (pero sí los demás de su obra)
  perform set_config('request.jwt.claims',
    json_build_object('sub', usuario_c, 'role', 'authenticated')::text, true);
  perform set_config('role', 'authenticated', true);
  select count(*) into n from public.avances where obra_id = obra_1;
  if n <> 2 or exists (select 1 from public.avances where id = a2) then
    raise exception 'FALLA 5: el cliente ve % avances (esperaba 2, sin el archivado)', n;
  end if;
  perform set_config('role', 'none', true);

  -- Restaurar como administrador: el cliente lo vuelve a ver
  perform set_config('request.jwt.claims',
    json_build_object('sub', usuario_a, 'role', 'authenticated')::text, true);
  perform set_config('role', 'authenticated', true);
  perform * from public.admin_restaurar_avance(a2);
  perform set_config('role', 'none', true);
  perform set_config('request.jwt.claims',
    json_build_object('sub', usuario_c, 'role', 'authenticated')::text, true);
  perform set_config('role', 'authenticated', true);
  select count(*) into n from public.avances where obra_id = obra_1;
  if n <> 3 then raise exception 'FALLA 5: tras restaurar, el cliente ve % avances (esperaba 3)', n; end if;
  perform set_config('role', 'none', true);

  -- La base rechaza archivar a mano un avance publicado
  begin
    update public.avances set archivado_at = now() where id = a1;
    raise exception 'FALLA 5: la base aceptó archivar un avance publicado';
  exception when check_violation then null;
  end;

  -- 6. Llave de la portada
  begin
    delete from public.casas_venta_avances where id = p1;
    raise exception 'FALLA 6: se pudo borrar la publicación de la portada';
  exception when foreign_key_violation then null;
  end;
  perform set_config('request.jwt.claims',
    json_build_object('sub', usuario_a, 'role', 'authenticated')::text, true);
  perform set_config('role', 'authenticated', true);
  begin
    perform * from public.admin_despublicar_avance(a1);
    raise exception 'FALLA 6: quitó de la ficha el avance de la portada';
  exception when raise_exception then
    if sqlerrm not like 'ALTO: una foto de este avance es la foto de la tarjeta%' then
      raise exception 'FALLA 6: %', sqlerrm;
    end if;
  end;
  perform set_config('role', 'none', true);
  -- Borrar la casa Q (portada de su avance) en cascada sí funciona
  begin
    delete from public.obras where id = obra_2;
    delete from public.casas_venta where id = casa_q;
  exception when others then
    raise exception 'FALLA 6: borrar una casa con portada de su avance falló: %', sqlerrm;
  end;
  if exists (select 1 from public.casas_venta_imagenes where casa_id = casa_q)
     or exists (select 1 from public.casas_venta_avances where casa_id = casa_q) then
    raise exception 'FALLA 6: el borrado en cascada de la casa Q dejó filas';
  end if;

  -- 7. Modalidades
  perform set_config('request.jwt.claims',
    json_build_object('sub', usuario_a, 'role', 'authenticated')::text, true);
  perform set_config('role', 'authenticated', true);
  select * into fila from public.admin_editar_modalidad(m1, 'Casa con lote de 5 × 20', 70000, 'Nota nueva', true);
  if not fila.cambio or not exists (select 1 from public.casas_venta_modalidades where id = m1
       and nombre = 'Casa con lote de 5 × 20' and precio_usd = 70000 and nota = 'Nota nueva' and disponible) then
    raise exception 'FALLA 7: no se editó m1';
  end if;
  perform * from public.admin_editar_modalidad(m1, 'Casa con lote de 5 × 20', 70000, 'Nota nueva', false);
  if not exists (select 1 from public.casas_venta_modalidades where id = m1 and not disponible) then
    raise exception 'FALLA 7: m1 no quedó retirada';
  end if;
  perform * from public.admin_editar_modalidad(m2, 'Casa con lote grande', null, null, true);
  if not exists (select 1 from public.casas_venta_modalidades where id = m2 and precio_usd is null and nota is null) then
    raise exception 'FALLA 7: no aceptó precio vacío ("Consultar")';
  end if;
  for caso in
    select * from (values
      (format('select * from public.admin_editar_modalidad(%L, %L, null, null, false)', m2, 'Casa con lote grande'), 'ALTO: es la única modalidad disponible%'),
      (format('select * from public.admin_editar_modalidad(%L, %L, null, null, false)', r1, 'Única forma de R'), 'ALTO: es la única modalidad disponible%'),
      (format('select * from public.admin_editar_modalidad(%L, %L, 70000, null, true)', m2, 'casa con lote de 5 × 20'), 'ALTO: esta casa ya tiene otra modalidad%'),
      (format('select * from public.admin_editar_modalidad(%L, %L, 500, null, true)', m2, 'Casa con lote grande'), 'ALTO: el precio debe estar%'),
      (format('select * from public.admin_editar_modalidad(%L, %L, null, null, true)', m2, 'X'), 'ALTO: el nombre debe tener%'),
      (format('select * from public.admin_editar_modalidad(%L, %L, null, %L, true)', m2, 'Casa con lote grande', 'x'), 'ALTO: la nota debe tener%'),
      (format('select * from public.admin_editar_modalidad(%L, %L, null, null, true)', nada, 'Algo'), 'ALTO: no existe la modalidad%')
    ) as t(sentencia, patron)
  loop
    begin
      execute caso.sentencia;
      raise exception 'FALLA 7: no se detuvo: %', caso.sentencia;
    exception when raise_exception then
      if sqlerrm not like caso.patron then
        raise exception 'FALLA 7: % dio "%" (se esperaba %)', caso.sentencia, sqlerrm, caso.patron;
      end if;
    end;
  end loop;
  if not exists (select 1 from public.casas_venta_modalidades where id = m2 and disponible and nombre = 'Casa con lote grande')
     or not exists (select 1 from public.casas_venta_modalidades where id = r1 and disponible) then
    raise exception 'FALLA 7: un candado cambió algo';
  end if;
  perform set_config('role', 'none', true);

  -- 8. Registro (sin filas de los candados)
  for caso in
    select * from (values ('editar_avance', 1), ('archivar_avance', 1), ('restaurar_avance', 1),
                          ('editar_modalidad', 3), ('elegir_portada', 2)) as t(accion, esperado)
  loop
    select count(*) into n from public.registro_admin where user_id = usuario_a and accion = caso.accion;
    if n <> caso.esperado then
      raise exception 'FALLA 8: % filas "%" en el registro (se esperaban %)', n, caso.accion, caso.esperado;
    end if;
  end loop;

  -- Siempre termina en error: así se revierte todo lo que hizo la prueba
  raise exception 'PRUEBA SUPERADA: cliente no administrador y anon rechazados (4 funciones y 5 escrituras directas); portada ligada a su publicación; editar avance cambia portal y ficha a la vez, sin registro si no hay cambios; 5 candados de editar; archivar y restaurar (el cliente deja de ver el archivado, la base rechaza archivar uno publicado); la llave protege la publicación de la portada y la casa se borra en cascada; modalidades con 7 candados y precio vacío; registro exacto. Todo revertido.';
end;
$prueba$;
