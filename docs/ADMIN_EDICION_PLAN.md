# Panel `/admin`: edición sin SQL — auditoría y plan (fase 1)

Rama `feat/admin-edicion`, 2026-12-07. Solo auditoría y diseño: no hay código ni migraciones
aplicadas. Todo lo que propone este documento espera la aprobación del usuario.

Base de la auditoría: migraciones 001–016 del repo, `src/app/admin/`, `src/components/admin/`,
`src/lib/casas.ts`, `src/lib/portal.ts` y `src/content/`. Las funciones de la base se leyeron en su
última definición (`admin_despublicar_avance` y `admin_fijar_fotos_publicacion` se redefinieron en
la 011 y la 015).

## 1. Inventario

### a) Ya editable desde `/admin`

| Dato | Acción en el panel | Función de la base |
|---|---|---|
| Etapa de una obra (portal) y su espejo público (`casas_venta_etapas`, mismo orden) | Iniciar, terminar y "Corregir" el estado; fecha de inicio | `admin_cambiar_etapa` (009) |
| Avance del portal (`avances`): fecha, título, texto, video, etapa | **Solo crear** | `admin_crear_avance` (009) |
| Fotos de un avance (bucket privado `obras`) | **Solo agregar** (subida directa con la sesión; sin borrar ni sobrescribir) | Política de Storage (009) |
| Publicar un avance en la ficha (`casas_venta_avances` + copias en el bucket `casas`) | Publicar, terminar publicación a medias, quitar de la ficha | `admin_publicar_avance`, `admin_fijar_fotos_publicacion`, `admin_despublicar_avance` (010, 011, 015) |
| Foto de la tarjeta (portada, orden 1 de `casas_venta_imagenes`) | Elegirla entre las fotos de un avance publicado | `admin_elegir_portada` (015) |

Todas revisan `es_admin()`, escriben en `registro_admin` y el panel refresca la caché pública
(`revalidateTag`; `updateTag` en elegir portada).

### b) En la base, sin edición en `/admin` (hoy solo con SQL)

**Avances y Diario de obra**
- Editar un avance ya creado: fecha, título, descripción, video, etapa (`avances`).
- La copia pública (`casas_venta_avances`): se crea con una **copia** del texto; si el avance se
  corrige después, la copia no se entera (por eso hicieron falta los SQL 17 y 19).
- Quitar una foto de un avance (bucket `obras`) o de su copia pública (bucket `casas`).
- Borrar o archivar un avance.

**Textos copiados (el caso del SQL 18)**
- `casas_venta_imagenes.alt` de la portada: `admin_elegir_portada` lo arma **copiando** el título del
  avance en ese momento ("Foto de la obra: {título}"). Ese mismo texto sale en el `alt` de la foto y
  en `og:image:alt` / `twitter:image:alt` (`/casas` y la ficha). Si el título se corrige, el alt queda
  viejo.

**Casas en venta (`casas_venta`)**
- Nombre, descripción, distrito, municipio, departamento, estado (en construcción / terminada /
  reservada / vendida), publicada, orden, servicios (agua, electricidad, aguas negras), "qué incluye",
  video, datos de planta propia (m², dormitorios, baños).
- Columnas viejas sin uso desde la 013: `precio_usd`, `lote_frente_m`, `lote_fondo_m`, `parqueos`
  (y `etapa_actual`, que solo se usa si la casa no tiene etapas). Pendiente desde el 2026-11-12:
  migración que las borre.

**Modalidades (`casas_venta_modalidades`)**
- Nombre del plan, precio, frente y fondo del lote, estacionamientos, detalles, nota, disponible,
  orden; crear una modalidad nueva.

**Fotos y plano de cada casa (`casas_venta_imagenes`, bucket `casas`)**
- Subir una foto propia (no de un avance), cambiar su texto alternativo, reordenar, quitar; el plano
  (`tipo = 'plano'`). Volver la portada a una foto propia (hoy, solo con SQL).

**Etapas**
- Fecha de fin, descripción y video de una etapa (`etapas` y `casas_venta_etapas`); renombrar o
  agregar etapas. `admin_cambiar_etapa` solo cambia estado y fecha de inicio.

**Portal de clientes**
- Obras (`obras`): nombre, estado, ubicación, fechas, casa ligada.
- Miembros (`obra_miembros`): agregar al comprador o al cliente (hoy, plantilla SQL).
- Materiales (`obra_materiales`) y documentos/facturas (`documentos` + archivo en `obras`): plantillas
  SQL 8 y 9 de la guía de obras. Ya estaban anotados como v2 del panel (DECISIONES.md, 2026-11-05).

**Fuera del alcance (no se editan, se consultan o se gestionan en Supabase)**
- `leads` y cuentas de Auth (datos personales; el borrado a 6 meses sigue pendiente).
- `clics_venta` (conteo; solo lectura, podría mostrarse en el panel más adelante).
- `administradores` (dar de alta un administrador debe seguir siendo con SQL, a propósito).

### c) Texto fijo en el código

| Dónde | Qué |
|---|---|
| `src/config/site.ts` | Marca, URL, WhatsApp, lema, "A consultar" (construir a pedido), condiciones del terreno, redes, titular del aviso, interruptores (`lanzado`, `accesoPremium`, `portalClientes`) |
| `src/content/esparta.ts` | Modelo Esparta: áreas, ambientes, muros, techo, lote, planos y **tabla de materiales** (2 confirmados, 9 "Por confirmar") |
| `src/content/landing.ts` | Preguntas frecuentes (5), permisos, plazo, compra desde el exterior; `calidadConIngeniero` (oculto) |
| `src/content/portada.ts`, `hermanos.ts`, `construir.ts`, `inversionistas.ts`, `casas.ts` | Textos de la portada, `/construir`, `/inversionistas` y el catálogo |
| `src/lib/whatsapp.ts` | Mensajes prellenados de WhatsApp |
| `docs/AVISO_PRIVACIDAD.md` | Aviso de privacidad (se publica en `/privacidad`) |
| `public/`, `assets/` | Logos, planos, fachada, ilustración, foto del hero |

## 2. Acción de admin que falta para cada dato de (b)

Prioridad: **P1** = errores que hoy obligan a usar SQL en el día a día (lo que pasó con los SQL
17–19); **P2** = catálogo de casas; **P3** = portal de clientes.

| # | Prioridad | Acción | Qué hace |
|---|---|---|---|
| 1 | P1 | **Editar avance** | Fecha, título, descripción, video y etapa en `avances`; si está publicado, lo mismo en `casas_venta_avances` en la **misma transacción** (ligados por `avances.publicacion_id`), como el SQL 17. |
| 2 | P1 | **Texto de la portada por referencia** | La foto de la tarjeta que sale de un avance deja de copiar el título: guarda a qué publicación pertenece y el sitio arma el alt al leer ("Foto de la obra: {título actual}"). Corregir el título corrige el alt y el `og:image:alt` sin más pasos. Ver 4.1. |
| 3 | P1 | **Quitar una foto de la ficha** | Sacar una foto de una publicación (la lista `fotos` y su copia en `casas`); ya existe `admin_fijar_fotos_publicacion`, falta la pantalla. No puede ser la foto de la tarjeta. |
| 4 | P1 | **Archivar avance** (borrado lógico) | Oculta el avance del portal y del panel sin borrar nada; solo si **no** está publicado (primero se quita de la ficha). Se puede restaurar. |
| 5 | P2 | **Editar etapa** | Fecha de inicio y de fin, descripción y video, sincronizado con la etapa pública del mismo orden (como `admin_cambiar_etapa`). |
| 6 | P2 | **Editar casa** | Nombre, descripción, ubicación (distrito, municipio, departamento), servicios, "qué incluye", video y orden. **Estado** y **publicada** con su propia acción y confirmación (ver riesgos). |
| 7 | P2 | **Modalidades** | Editar nombre, precio, lote, estacionamientos, detalles, nota y disponible; crear una; reordenar. Retirar = `disponible = false` (no se borra: hay clics que la referencian). |
| 8 | P2 | **Fotos propias de la casa** | Subir (bucket `casas`, carpeta de la casa), editar texto alternativo, reordenar y quitar; elegir una foto propia como portada (completa `admin_elegir_portada`). |
| 9 | P3 | **Documentos y facturas** | Subir el archivo a `obras/{obra}/documentos/` y registrarlo. |
| 10 | P3 | **Materiales de la obra** | Crear, editar, ordenar y quitar filas de `obra_materiales`. |
| 11 | P3 | **Obra y miembros** | Estado y fechas de la obra; agregar al comprador o cliente como miembro (por correo existente en Auth). |
| 12 | P3 | **Quitar fotos del portal** | Borrar una foto del bucket `obras`. Lo dejo al final a propósito: hoy nadie puede borrar ahí, y abrir ese permiso es el cambio más delicado del plan. |

## 3. Qué pasar a la base y qué dejar en el código

| Contenido | Recomendación | Razón |
|---|---|---|
| Tabla de materiales del modelo (`esparta.materiales`) | **Pasar a la base** (tabla nueva, editable en el panel) | Cambia conforme se compran materiales (9 "Por confirmar"); hoy cada especificación exige un commit. |
| "A consultar" y condiciones del terreno (`site.ts`) | **Pasar a la base** si el precio de construir a pedido va a cambiar seguido; si no, dejar | Es un dato comercial, pero cambia poco; decidir según cuándo se publique un precio. |
| Preguntas frecuentes | **Dejar en el código** | Respuestas con alcance legal (pagos, permisos, plazos) que conviene revisar en un commit, y se reutilizan literalmente en dos páginas. |
| Aviso de privacidad | **Dejar en el código** | Texto legal versionado que revisa el abogado sobre el mismo archivo que se publica. |
| Marca, lema, WhatsApp, redes, interruptores (`site.ts`) | **Dejar en el código** | Identidad y decisiones de lanzamiento: deben pasar por un commit revisado (regla ya decidida para `lanzado` y `accesoPremium`). |
| Textos de portada, `/construir`, `/inversionistas`, mensajes de WhatsApp | **Dejar en el código** | Son diseño y copy aprobados por brief; un cambio rompe fácil el diseño y el conteo de clics. |
| Datos del modelo Esparta (áreas, ambientes, planos) | **Dejar en el código** | Salen del plano firmado; cambian con una nueva versión del plano, no en el día a día. |

## 4. Diseño propuesto

### 4.1 Migraciones (solo diseño; las aplica el usuario)

La siguiente migración libre es **017** (la 016 es la última del repo; los archivos 16–19 de
`C:\Proyectos\roca-fuerte-sql\` son cargas de datos, no migraciones). Propongo partirlo en tres para
aplicar y probar por etapas:

**017 — Avances editables y texto de portada por referencia (P1)**
- `avances`: columna `archivado_at timestamptz` (null = vivo). La política de lectura de los miembros
  del portal pasa a exigir `archivado_at is null` (el administrador sigue viendo todo).
- `casas_venta_imagenes`: columna `publicacion_id uuid references casas_venta_avances (id) on delete
  restrict`, con relleno de las filas existentes que salen de un avance (`ruta like
  '{casa}/avances/{publicación}/%'`). Con la llave, **la base impide** borrar una publicación cuya
  foto es la portada (hoy lo impide un candado ALTO en `admin_despublicar_avance`; se quedan los dos).
- `alt` sigue obligatorio en la tabla (para fotos propias y como respaldo), pero para las fotos con
  `publicacion_id` el sitio arma el texto con el título actual al leer. Sin copia que se desactualice.
- `admin_elegir_portada` (reemplazo): llena `publicacion_id` y deja el `alt` como respaldo.
- Funciones nuevas: `admin_editar_avance(p_avance_id, p_fecha, p_titulo, p_descripcion,
  p_video_url, p_etapa_orden)` (actualiza `avances` y, si tiene `publicacion_id`, la copia pública,
  en una transacción), `admin_archivar_avance(p_avance_id)` y `admin_restaurar_avance(p_avance_id)`.
- Prueba con rollback (`supabase/pruebas/017_…`), con un cliente no administrador rechazado (42501),
  como las anteriores.

**018 — Catálogo: casas, modalidades, etapas y fotos propias (P2)**
- Funciones: `admin_editar_casa`, `admin_cambiar_estado_casa` (con candados: vendida exige
  confirmación y congela lo público, como hoy), `admin_publicar_casa`, `admin_editar_modalidad`,
  `admin_crear_modalidad`, `admin_ordenar_modalidades`, `admin_editar_etapa`,
  `admin_registrar_foto_casa`, `admin_editar_foto_casa` (alt y orden), `admin_quitar_foto_casa`.
- Storage: política de subida para administradores solo en `casas/{casa_id}/fotos/` (hoy solo pueden
  subir copias de avances).
- Borrar las columnas viejas de `casas_venta` (`precio_usd`, lote, `parqueos`), pendiente desde la
  013, y ajustar la plantilla 1 de la guía.

**019 — Portal: documentos, materiales, obra y miembros (P3)**
- Funciones `admin_registrar_documento`, `admin_editar_material` / `crear` / `quitar`,
  `admin_editar_obra`, `admin_agregar_miembro`. Storage: subida de administradores en
  `obras/{obra}/documentos/`.
- Borrado de fotos del portal: diseño aparte cuando se llegue (ver riesgos).

Reglas de todas las funciones nuevas: `security definer`, `set search_path = ''`, `es_admin()` al
inicio (42501 si no), candados ALTO con mensaje claro, `for update` sobre la fila, `grant execute` solo
a `authenticated`, revocado de `public` y `anon`, y comprobación al final de la migración de que
`anon` y `authenticated` siguen sin permisos directos de escritura en las tablas.

### 4.2 Pantallas de `/admin`

- **Avance** (`/admin/obras/[id]/avances/[avanceId]`): botón "Editar" con el mismo formulario de
  "Avance nuevo" precargado; aviso "también cambia en la ficha de la casa" si está publicado; quitar
  una foto de la ficha; "Archivar" (solo si no está publicado).
- **Etapas** (`/admin/obras/[id]`): "Editar" en cada etapa (fechas, descripción, video).
- **Casas** (nuevo, `/admin/casas` y `/admin/casas/[id]`): datos de la casa, modalidades (tarjetas
  editables), fotos con su alt y orden, estado y publicada en un bloque aparte con confirmación.
- **Obra del portal** (P3): documentos, materiales y miembros.

### 4.3 Validación, caché y registro

- **Validación:** un esquema zod por acción en `src/lib/validacion.ts`, con los mismos límites que los
  CHECK de la base (largos, fechas, URL de video solo YouTube/Vimeo, precio 1000–5 000 000, lote 0–200
  m, etc.). La base sigue siendo la barrera final.
- **Caché:** toda acción que toca lo público llama `updateTag(TAG_CASAS)` (vence de inmediato: el
  cambio sale en la siguiente visita), como `elegirPortada`. Las demás acciones del panel pueden
  pasar de `revalidateTag` a `updateTag` en el mismo cambio.
- **Registro:** `registro_admin` ya existe (quién, qué, cuándo, obra, detalle). Las funciones nuevas
  guardan en `detalle` el **antes y el después** de los campos que cambian (`{"antes": {...},
  "despues": {...}}`), así se puede ver qué se corrigió y deshacerlo a mano. Una pantalla de solo
  lectura "Últimos cambios" en el panel es opcional (P3).

## 5. Riesgos y cómo se evitan

| Riesgo | Cómo se evita |
|---|---|
| Editar el título de un avance publicado y que la ficha quede distinta | Una sola función actualiza las dos tablas en la misma transacción; si una falla, no cambia ninguna. |
| El alt de la portada queda con el texto viejo (SQL 18) | Texto por referencia (`publicacion_id`): no hay copia que actualizar. |
| Despublicar o archivar el avance cuya foto es la portada | Ya hay un candado ALTO; la 017 agrega la llave con `on delete restrict`. El panel muestra "es la foto de la tarjeta: elige otra antes". |
| Borrar un avance con fotos en el bucket `obras` | No se borra: se **archiva** (borrado lógico, restaurable). Los archivos se quedan. |
| Quitar de la ficha borra las copias del bucket `casas` | Ya pasa hoy y es intencional; se mantiene la confirmación. |
| Marcar una casa como vendida por error (oculta casa, fotos, etapas y diario) | Acción separada con confirmación escrita ("escribe VENDIDA"); nada se borra, se puede revertir. |
| Despublicar la única casa disponible (la portada pierde "Proyecto actual") | Confirmación que dice qué desaparece de la portada. |
| Cambiar el precio o el nombre de una modalidad con clics registrados | Los clics guardan `modalidad_id`, no el nombre: no se rompen. Retirar = `disponible = false`, nunca borrar. |
| Cambiar el orden de una etapa y desligar portal y ficha (se emparejan por `orden`) | Renombrar y reordenar etapas no entra en el plan; solo fechas, descripción y video. |
| Un cliente no administrador llama a una función nueva | `es_admin()` en cada función (42501), probado en la prueba con rollback de cada migración. |
| Abrir el borrado de fotos del portal (bucket `obras`) | Último en el plan (P3, #12) y con diseño propio: política solo para administradores, solo en la carpeta de un avance, nunca documentos. |

## 6. Orden de trabajo propuesto

1. **017** + pantallas de P1 (editar avance, texto de portada por referencia, quitar foto de la ficha,
   archivar). Es lo que hoy obliga a usar SQL.
2. **018** + pantalla de casas y modalidades (P2), incluido el borrado de las columnas viejas.
3. **019** + portal (P3).
4. Opcional: materiales del modelo a la base (sección 3) y "Últimos cambios" en el panel.

Cada paso: migración y prueba con rollback para que el usuario las aplique, código en la rama, lint,
typecheck, build y capturas a 390 px antes de unir a `main`.
