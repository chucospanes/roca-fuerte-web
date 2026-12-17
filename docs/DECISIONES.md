# Registro de decisiones

> Cada entrada: fecha, decisión y motivo. No se borran entradas; si una decisión cambia,
> se agrega una nueva que la reemplaza y se indica cuál.

## 2026-10-22 — Dominio principal: constructorarocafuerte.com
`rocafuerte.com` está a la venta en HugeDomains por $2,695; no se compra mientras la marca
no esté asegurada. Se descartó .com.sv como principal por la lentitud de SVNet (trámites
manuales de días).

## 2026-10-22 — Registrador: Namecheap
El usuario ya trabaja con Namecheap. La diferencia con Cloudflare Registrar es marginal.

## 2026-10-23 — Plano del modelo: Casa Bonaire v3
Distribución en L: dormitorios abajo, sala-comedor-cocina-lavado arriba, fachada y acceso
a la izquierda. Baño centrado y dormitorios iguales (3.00 × 2.50 m). Sala extendida 1.50 m
para correr el sofá. Pila dentro de la casa para no construir muros exteriores adicionales.
Área construida 43.60 m², útil 38.07 m².

## 2026-10-23 — Stack: Next.js en Vercel + Supabase
Next.js permite crecer a la fase 2 (portal privado de clientes con login de Google) sin
rehacer nada. Supabase solo para guardar leads en v1.

## 2026-10-23 — Sin login en v1
Ningún prospecto se registra para ver una casa. El login con Google se reserva para la
fase 2: portal donde cada cliente ve el avance de su obra.

## 2026-10-23 — Leads: Supabase + WhatsApp
El lead se guarda en Supabase y luego se abre WhatsApp con el mensaje prellenado. Si la
persona no envía el WhatsApp, el lead no se pierde.

## 2026-10-23 — Precio "desde" visible
Filtra a quien no puede pagar y es coherente con la transparencia de la marca. Mientras no
haya precio confirmado, se muestra "Precio próximamente".

## 2026-10-23 — Marca configurable en un solo lugar
"Roca Fuerte" está pendiente de búsqueda de marca en el CNR. El nombre vive solo en
`src/config/site.ts` para cambiarlo sin tocar componentes.

## 2026-10-23 — Versiones fijadas por create-next-app 16.4.3
Se aceptan las versiones que fija el generador en lugar de las "últimas" de npm:
React/React DOM 19.3.0 (no 19.3.1), TypeScript ^5 (no 7.x, la reescritura nativa),
`@types/node` ^20, ESLint ^9. Tailwind 4 se integra con `@tailwindcss/turbopack` en vez
de `@tailwindcss/postcss` (no hay `postcss.config`). Motivo: es la combinación probada
por Next para esta versión; desviarse no aporta nada en v1.

## 2026-10-23 — `cacheComponents` y `partialPrefetching` activos por defecto (revisar en Fase 4)
`next.config.ts` viene con `cacheComponents: true` y `partialPrefetching: true`. Se dejan
como están. **Pendiente en Fase 4:** verificar que no interfieran con el Server Action del
formulario ni con la lectura de UTM, referrer e IP (límite de envíos), que dependen de
cada request y no deben quedar cacheados.

## 2026-10-23 — AGENTS.md de Next.js importado en CLAUDE.md
`create-next-app` genera `AGENTS.md`, que pide leer la documentación incluida en
`node_modules/next/dist/docs/` antes de escribir código (Next 16 trae cambios que rompen
compatibilidad), y `next dev` lo regenera si se borra. Se commitea y se importa con
`@AGENTS.md` en CLAUDE.md para que se cargue en cada sesión.

## 2026-10-23 — PENDIENTE como constante tipada
`PENDIENTE` vive en `src/config/site.ts` como constante con su propio tipo. Precios, redes,
materiales, fechas y avance de obra aceptan `valor | PENDIENTE`, así TypeScript obliga a
los componentes a manejar el caso pendiente en vez de mostrar un dato inventado. Un precio
pendiente se muestra como "Precio próximamente".

## 2026-10-23 — Avance de "Terreno y trazo" como PENDIENTE
La etapa está en proceso, pero no hay porcentaje medido. Se deja PENDIENTE en vez de poner
un número; las etapas que no han empezado van en 0 %.

## 2026-10-23 — Remoto en GitHub y push al cerrar fase
Remoto `origin` = `chucospanes/roca-fuerte-web`. Al cerrar cada fase se hace
`git push origin main --tags` después del merge y el tag.

## 2026-10-23 — Diseño de la landing (Fase 3, en revisión)
Tipografía Archivo (títulos) + Source Sans 3 (texto) vía `next/font` (se sirven desde el
propio sitio). Paleta en `globals.css`: concreto, gris cálido ("piedra"), terracota y
blanco, solo modo claro. Fondo de cuadrícula tipo papel de plano en el hero. Secciones
numeradas (01–08) como hoja de obra.

## 2026-10-23 — Cómo se muestra lo PENDIENTE
Sello punteado amarillo "PENDIENTE" para todo dato no confirmado. En la bitácora, el
estado "pendiente" de una etapa se muestra como "Por iniciar" para no confundirlo con un
dato pendiente, y las etapas por iniciar no muestran barra de 0 %. Materiales con los tres
campos pendientes se muestran en una sola línea en móvil. El precio pendiente se muestra
solo como "Precio próximamente", sin sello extra.

## 2026-10-23 — WhatsApp mientras el número sea placeholder
El botón flotante y los enlaces de WhatsApp apuntan a `#contacto` mientras
`site.whatsapp` sea `50300000000`, para no mandar a nadie a un número inexistente. Al
poner el número real pasan a `wa.me` sin tocar componentes.

## 2026-10-23 — allowedDevOrigins con rangos de IP privada
Next 16 bloquea los recursos de desarrollo pedidos desde hosts distintos a `localhost`.
Para revisar `npm run dev` desde el celular se permiten los rangos privados (`10.*`,
`192.168.*`, `172.*`) en vez de una IP fija, porque la IP de la PC cambia con la red
(cambió durante esta misma sesión). Solo afecta desarrollo.

## 2026-10-23 — Sin superlativos ni promesas de resistencia
En todo el sitio, y en especial en "Calidad y resistencia": nada de "los mejores",
"máxima calidad", "resiste cualquier sismo" ni garantías que no se puedan comprobar. Cada
afirmación técnica debe ser verificable por el visitante (norma citada, profesional que
firma, control grabado en la bitácora, especificación en la tabla) y lo no confirmado va
como PENDIENTE. Motivo: el público teme ser engañado; una promesa no comprobable contradice
la transparencia que es el diferencial de la marca, y una promesa de resistencia que no se
cumpla es un riesgo legal. Principio: mostrar, no prometer.

## 2026-10-23 — Sección "Calidad y resistencia" y renombres (ajustes de Fase 3)
Nueva sección 03 entre "La casa" y "Materiales"; las siguientes se renumeran (04–09).
Cita el RTS 91.01.02:21 (vivienda de 1 y 2 plantas) como PENDIENTE de confirmar con el
ingeniero responsable, y nombre y registro del profesional que firma el plano como
PENDIENTE. Sección 02: etiqueta "La casa", título "Modelo Bonaire". Sección de precios:
"Dos formas de tener tu casa".

## 2026-10-23 — Casa entre colindancias: techo a dos aguas con cumbrera paralela a la fachada y sin ventanas laterales
El plano y la fachada se corrigen para construir sin retiro lateral. Los muros laterales
son de colindancia: sin ventanas ni aleros. El techo de lámina va a dos aguas con la
cumbrera paralela a la fachada (pendiente 15 %, alero a 2.60 m, cumbrera a 3.31 m), de
modo que el agua cae al frente (canal y bajante) y al fondo. Cocina en L con pila y
fregadero en el muro del fondo bajo una ventana de 1.20 m; estufa y refrigeradora en el
muro lateral. Ventilación e iluminación cenital: extractor y lámina traslúcida en el baño,
lámina traslúcida sobre el comedor. Corredor techado de 1.50 m frente al Dormitorio 1,
con columna en la esquina. Áreas sin cambio (43.60 m² construidos, 38.07 m² útiles).
Motivo: los terrenos vecinos son de terceros; no puede caer agua ni haber aleros hacia
ellos. Se agrega la fachada a la sección "La casa", ampliable igual que el plano.

## 2026-10-23 — Acceso con correo solo al contenido premium (reemplaza "Sin login en v1")
La landing sigue 100 % pública. El contenido premium (plano y fachada en PDF, ficha técnica
completa y materiales detallados) se desbloquea con correo validado por enlace (Supabase
Auth, sin contraseñas), pidiendo nombre, WhatsApp y correo, con aceptación del aviso de
privacidad. Los PDF salen de `public/` y se sirven de forma privada (Storage con URLs
firmadas de corta duración o ruta del servidor que verifica la sesión). Se integra a la
Fase 4 junto al formulario de leads. Motivo: captar prospectos serios sin cerrar la página
a quien llega desde redes. El login con Google para el portal de clientes sigue reservado
para la fase 2.

## 2026-10-23 — Validación por código de 6 dígitos, no por enlace mágico
El correo se valida con un código OTP de Supabase que la persona escribe en la misma
pestaña. Reemplaza "validación por enlace" de la entrada anterior. Motivo: el tráfico llega
desde los navegadores internos de TikTok, Instagram y Facebook; un enlace mágico se abre
desde la app de correo en otro navegador y la sesión no queda donde la persona estaba
viendo la página.

## 2026-10-23 — Plano y fachada públicos; qué es contenido premium
El plano y la fachada siguen públicos y ampliables en la landing. Lo premium es: PDF
imprimibles de plano y fachada, ficha técnica, lista de materiales con marcas y
cantidades, y desglose de qué incluye el precio. Motivo: el plano visible es parte de la
transparencia de la marca y lo que atrae desde redes; el detalle útil para cotizar o
construir es lo que justifica dejar el correo.

## 2026-10-23 — Una sola tabla de leads, correo como identificador
Desbloqueo = paso 1 (nombre, WhatsApp, correo + código). Calificación = paso 2 opcional,
con los datos precargados para quien ya está registrado. Upsert por correo: sin
duplicados. El correo que se usa para el upsert y la precarga sale siempre de la sesión
verificada, nunca de lo escrito en un formulario.

## 2026-10-23 — Acceso premium bloqueado hasta tener datos reales
No se activa el acceso premium hasta que la ficha técnica y la lista de materiales tengan
datos reales. Motivo: pedir correo a cambio de una ficha llena de "Próximamente" quema la
confianza del prospecto justo cuando entrega sus datos.

## 2026-10-23 — Botones de venta a WhatsApp directo, sin correo ni código
"Quiero esta casa" y "Construir Bonaire en mi terreno" abren WhatsApp con un mensaje
prellenado distinto según la opción, sin pedir correo ni código. El correo con código es
solo para el contenido premium. Motivo: quien ya quiere comprar no debe encontrar ninguna
barrera; la verificación se reserva para quien pide el detalle técnico. Consecuencia: esos
contactos no quedan en Supabase ni con su UTM; se registran solo los que piden el premium.

## 2026-10-23 — Claves nuevas de Supabase y nombres de variables
Se usan las claves nuevas: `NEXT_PUBLIC_SUPABASE_URL`, `NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY`
(`sb_publishable_`, pública) y `SUPABASE_SECRET_KEY` (`sb_secret_`, solo servidor, con
`createClient` de `@supabase/supabase-js`). Reemplazan a `SUPABASE_URL` y
`SUPABASE_SERVICE_ROLE_KEY`. Motivo: Supabase retira las claves `anon` y `service_role` a
fines de 2026 y recomienda estos nombres.

## 2026-10-23 — Detalles técnicos de la Fase 4
- **Validación con zod** (no a mano): es entrada externa que llega al servidor. Versión
  4.6.7: la 4.6.5 tiene una vulnerabilidad alta (GHSA-mrhx-c7xc-m3w5) corregida en 4.6.6.
- **PDF** por la ruta del servidor `/descargas/[archivo]`, desde una carpeta privada del
  repo, verificando la sesión. Sin Storage: el PDF se actualiza con un commit.
- **Sin límite por IP propio**: escribir en `leads` exige correo verificado y Supabase ya
  limita los códigos por IP y por correo. No se guarda la IP. Cloudflare Turnstile es
  obligatorio antes de activar el acceso premium en producción.
- **Código pedido desde el navegador**, para que los límites por IP de Supabase apliquen a
  cada visitante y no al servidor.
- **UTM y referrer de primer contacto**: un trigger impide sobrescribirlos.
- **SMTP: Resend** con el dominio `constructorarocafuerte.com` (comprado en Namecheap). El
  correo integrado de Supabase solo envía al equipo del proyecto y 2 por hora.
- **Aviso de privacidad**: borrador en `docs/AVISO_PRIVACIDAD.md`, pendiente de revisión
  legal antes de publicarse.

## 2026-10-23 — "Municipio o distrito" como texto libre
En la calificación, el campo se llama "Municipio o distrito" y es texto libre. Motivo:
desde la reforma de 2024 hay 44 municipios y los anteriores son distritos; la gente sigue
usando los nombres viejos. El departamento sí es una lista cerrada (los 14).

## 2026-10-23 — El interruptor del acceso premium solo se enciende en producción con código
`site.accesoPremium` lee `NEXT_PUBLIC_ACCESO_PREMIUM=1` solo fuera de producción. En un
build de producción la variable no tiene efecto: encenderlo exige un cambio de código
revisado. Las Server Actions también lo revisan, porque se pueden invocar con un POST
aunque la página no exista. Motivo: los bloqueos (datos reales y Turnstile) no deben
poder saltarse cambiando una variable en Vercel.

## 2026-10-23 — Sin escrituras en Supabase (producción) sin aprobación previa
Regla en CLAUDE.md: nunca escribir, modificar ni borrar datos en Supabase sin aprobación
explícita previa del usuario, aunque sean registros de prueba que se borren después. Las
lecturas de verificación sí están permitidas. Motivo: en la prueba de las Server Actions se
insertó y borró un registro de prueba sin pedir permiso; el proyecto es el de producción.

## 2026-10-23 — PDF premium servidos desde `assets/`, origen en `localStorage`
- La "carpeta privada en el repo" para los PDF es `assets/` (ya era la fuente y no se
  sirve): sin copias que se desincronicen. La ruta usa una lista cerrada de 2 archivos y
  la configuración de despliegue incluye solo esos PDF.
- UTM y referrer de la primera visita con datos se guardan en el `localStorage` del
  navegador y viajan con el registro; una visita directa sin datos no ocupa ese lugar. El
  aviso de privacidad lo menciona.
- `Material.cantidad` y `bonaire.desglosePrecio` se agregan como PENDIENTE; en el área
  premium lo pendiente se muestra como "Próximamente".

## 2026-10-24 — La marca de cada material es pública; premium son las cantidades
La columna "Marca" se queda en la tabla pública de materiales de la landing: mostrar qué
marca se usa es parte de la transparencia. Lo premium es: cantidades de materiales, ficha
técnica completa, desglose de qué incluye el precio y los PDF imprimibles. Reemplaza la
mención de "materiales con marcas y cantidades" como premium en las entradas anteriores.

## 2026-10-24 — SMTP propio (Resend) es requisito para probar el código, no solo para producción
Los proyectos gratuitos de Supabase creados después de junio de 2026 no permiten editar
las plantillas de correo sin SMTP propio (lo comprobó el usuario en el panel). Sin la
plantilla con `{{ .Token }}`, el correo no lleva el código de 6 dígitos y el flujo no se
puede probar. Por eso el SMTP de Resend con `constructorarocafuerte.com` (DNS en
Namecheap) pasa de pendiente de producción a requisito para la prueba de punta a punta.
La clave de Resend vive solo en la configuración SMTP de Supabase, no en el repo ni en
`.env.local`. Corrige lo anotado antes: las plantillas no quedaron cambiadas.

## 2026-10-24 — El código acepta de 6 a 8 dígitos; Supabase configurado en 6
La primera prueba falló porque Supabase enviaba códigos de 8 dígitos (Email OTP Length)
y el formulario esperaba 6. Se configuró Supabase en 6 y la validación acepta de 6 a 8,
para que un cambio de configuración no vuelva a romper el acceso. La configuración externa
(SMTP, plantillas, longitud y duración del código) queda en `docs/CONFIGURACION_EXTERNA.md`.

## 2026-10-24 — El UTM se captura con un script en línea, sin esperar a React
La captura dependía de un componente de React y solo corría al terminar de cargar la
página. En la prueba real se perdió el UTM porque se tocó el enlace a la ficha antes. Con
tráfico desde el navegador interno de TikTok y datos móviles lentos, ese caso es común y
pierde justo el dato de qué video trajo a la persona. Ahora un script mínimo en línea en
el layout guarda el origen al leer el HTML.

## 2026-10-24 — Cambio de alcance: contar clics de venta con su UTM (Fase 5)
Se agrega a la Fase 5 contar los clics en los botones de venta de WhatsApp con el UTM de
primer contacto, sin datos personales. Motivo: los botones abren WhatsApp sin pedir datos
(decisión del 2026-10-23), así que hoy no se sabe qué red ni qué video generan las
conversaciones de venta. El diseño queda pendiente de aprobación del usuario.

## 2026-10-24 — Diseño del conteo de clics, referencia en WhatsApp y Open Graph (Fase 5)
- **Conteo aprobado** con hora exacta: tabla `clics_venta` (migración 002) con botón,
  ubicación, UTM de primer contacto y solo el dominio del referrer. Sin IP, navegador,
  identificador ni datos de contacto: se cuentan clics, no personas. Lo captura el script
  en línea (cuenta aunque React no haya cargado) y lo envía con `sendBeacon` a
  `POST /api/clic`, que valida con zod y el encabezado `Origin`. No se cuenta mientras el
  WhatsApp sea el número de prueba. Límite conocido: sin IP no hay tope por persona, los
  conteos se pueden inflar; son indicativos.
- **Referencia en el mensaje de WhatsApp:** si hay UTM de primer contacto, se agrega al
  final del mensaje prellenado, por ejemplo "(Ref: tiktok · video12)"; sin UTM, nada.
  Motivo: el dueño ve en la conversación de qué campaña viene la persona. La referencia
  viaja a WhatsApp (Meta): se menciona en el aviso de privacidad.
- **Open Graph:** imagen generada con la fachada, el texto "Casa Modelo Bonaire" y la
  marca (desde `site.ts`).
- **Rendimiento:** se mide con `npx lighthouse` sobre el build de producción
  (`npm run build` + `npm start` en otro puerto), no sobre el servidor de desarrollo.

## 2026-10-24 — Ajustes de accesibilidad de la Fase 5
- El gris `piedra-500` sobre blanco (4.2:1) no cumple el contraste mínimo para texto
  pequeño (4.5:1): en fondos claros se usa `piedra-600` (6.0:1) y en el pie oscuro
  `piedra-300`. El verde del botón flotante pasa de `#1f8a4c` (4.4:1) a `#1c8147` (4.9:1).
- Enlaces y botones con al menos 44 px de alto en móvil (encabezado y enlaces "Ver la
  bitácora" / "Ver los materiales").
- La imagen Open Graph usa la fuente por defecto de ImageResponse (sin negrita); usar
  Archivo requeriría agregar su archivo TTF al repo.

## 2026-10-24 — Fuente de títulos con `display: "optional"` y Archivo en la imagen Open Graph
- **Archivo (títulos) con `display: "optional"`:** en 1 de cada ~4 cargas se medía un salto
  de diseño (CLS 0.30) porque Archivo llegaba tarde, el titular del hero cambiaba de alto y
  empujaba el recuadro del video, justo debajo de los botones de venta. Con `optional`, si
  la fuente no llega en los primeros ~100 ms esa visita usa la fuente de respaldo y no hay
  salto (la fuente queda en caché para la siguiente página o visita). Contrapartida
  aceptada: en la primera visita con conexión lenta, los títulos se ven con la fuente del
  sistema. Source Sans 3 (texto) sigue igual.
- **Archivo en la imagen Open Graph:** se agregan al repo los TTF estáticos de Archivo
  (`assets/fonts/`) con su licencia SIL Open Font License 1.1 (`assets/fonts/OFL.txt`),
  que permite incluirlos y redistribuirlos con el proyecto. Reemplaza lo anotado en
  "Ajustes de accesibilidad de la Fase 5" sobre la fuente por defecto.

## 2026-10-25 — Hosting: Vercel Pro
Las Fair Use Guidelines de Vercel limitan el plan Hobby a uso personal no comercial y ponen
como ejemplo de uso comercial "Advertising the sale of a product or service": este sitio
anuncia una casa y un servicio. Se usa Vercel Pro (un solo miembro). Se descartan otras
plataformas porque el proyecto usa funciones de Next 16 (`cacheComponents`,
`partialPrefetching`, `proxy.ts`) que Vercel soporta sin adaptadores. Las variables de
entorno van solo en Production: la única base es la de producción y una preview no debe
escribir leads ni clics reales.

## 2026-10-25 — Interruptor de lanzamiento (`site.lanzado`), sin Disallow
Cambio de alcance de la Fase 6. El sitio puede estar publicado en el dominio sin aparecer
en buscadores hasta que el usuario lo active. `site.lanzado` es una constante en
`src/config/site.ts`, sin variable de entorno: encenderlo exige un commit, igual que
`accesoPremium`.
- **Apagado:** `noindex, nofollow` en la metadata de todas las páginas y en el encabezado
  `X-Robots-Tag` de todas las rutas (cubre PDF, imagen Open Graph y API); `robots.txt`
  permite el acceso (solo mantiene fuera ficha, descargas y API, como antes) y sin
  sitemap; `sitemap.xml` vacío.
- **Encendido:** sin `noindex`; `robots.txt` con el sitemap; sitemap con la landing.
- **Se descartó `Disallow: /` mientras esté apagado.** Con Disallow, Google no entra a la
  página y nunca lee el `noindex`; si alguien enlaza la URL, puede listarla sin contenido.
  Además, el robot que arma la vista previa de WhatsApp y Facebook podría respetarlo y no
  mostrar la imagen Open Graph. Con solo `noindex`, Google lo lee y no indexa, y la vista
  previa funciona desde ya.

## 2026-10-25 — Página `/privacidad` con el borrador del aviso (Fase 6)
Cambio de alcance de la Fase 6. La landing pública ya guarda el origen en `localStorage`,
cuenta clics y agrega la referencia de campaña al mensaje de WhatsApp, así que el aviso se
publica aunque el acceso premium siga apagado. La página lee `docs/AVISO_PRIVACIDAD.md` al
compilar (una sola fuente: el abogado revisa el mismo texto que se publica), reemplaza
`{marca}` por el nombre de `site.ts`, muestra cada `[PENDIENTE: …]` con el sello de
pendiente, no publica las notas para el abogado y lleva un aviso visible de borrador
pendiente de revisión legal. Enlazada desde el pie y desde el paso 1 del desbloqueo.

## 2026-10-25 — `v1.0.0` al quedar desplegado; el lanzamiento va aparte
El tag `v1.0.0` se pone cuando el sitio está desplegado y verificado en el dominio con el
interruptor apagado. Encender `site.lanzado` es un commit aparte, porque depende del
contenido del negocio (WhatsApp real, precios, aviso revisado), no del código.

## 2026-10-25 — Supabase Pro: no por ahora
Se sigue en el plan gratuito. Riesgo conocido: los proyectos gratuitos se pausan tras
~1 semana sin actividad (según fuentes de terceros, no la página oficial). Se evalúa al
activar el acceso premium.

## 2026-10-29 — El modelo se llama "Esparta" (antes "Bonaire"); plano en lote y fachada con pretil
Decisión del usuario: la Casa Modelo Bonaire pasa a llamarse **Casa Modelo Esparta** en todo
el sitio y la documentación. Las entradas anteriores de este registro conservan el nombre
viejo. La ruta premium pasa de `/bonaire/ficha` a `/esparta/ficha` sin redirección (el
sitio no está lanzado) y el contenido del modelo vive en `src/content/esparta.ts`.
Imágenes y PDF con nombres nuevos (`plano-esparta`, `fachada-esparta`) en vez de
reemplazar los viejos, porque `next/image` guarda en caché por URL. El plano nuevo muestra
el lote completo de 5 × 20 m (estacionamiento 5.00 m, jardín 3.50 m, casa 9.50 m, patio
2.00 m) y la fachada lleva pretil de 0.60 m (muro del frente a 3.20 m), bloque de la sala en
terracota y bloque visto sellado en el corredor. Con el pretil, el agua del frente cae a un
canal detrás del pretil y desagua al jardín, en vez del canal y bajante a la vista. Las
áreas no cambian (43.60 m² construidos, 38.07 m² útiles). Se borra `assets/plano_bonaire.py`
(generaba una versión ya descartada; queda en el historial de git).

## 2026-10-30 — Cambio de alcance: inversionistas y portal privado de clientes (v1.1.0)
Nueva fase en la rama `feat/inversionistas-portal`, que sale como `v1.1.0`. El despliegue
de `main` como `v1.0.0` sigue por su lado y no espera esta rama. Incluye una sección pública
"Para inversionistas" y un portal privado `/portal` donde compradores, clientes de
"construir en tu terreno" e inversionistas siguen sus obras.

## 2026-10-30 — Inversionistas: servicio de construcción, no oferta de inversión
Roca Fuerte es la constructora que el inversionista contrata para ejecutar SU proyecto de
vivienda (para venta o renta): el inversionista aporta terreno y capital; Roca Fuerte
construye en ese terreno el modelo Esparta, varias unidades Esparta o adaptaciones del
modelo, tramita los permisos y la segregación ante OPAMSS y CNR, y subcontrata los
servicios que requieren licencia. **Prohibido en el texto:** prometer rendimientos,
porcentajes de ganancia o plusvalía, hablar de "retorno" u "oportunidad de inversión", e
invitar a invertir dinero en Roca Fuerte. Motivo: es un servicio de construcción por
contrato; presentarlo como oferta de inversión podría caer en la regulación de ofertas
públicas de valores y contradice la marca ("mostrar, no prometer"). El caso propio del
terreno de 10 × 20 m no se usa como ejemplo. Botón de WhatsApp con mensaje propio y conteo
de clics con opción `inversionista` y ubicación `inversionistas` (migración 003).

## 2026-10-30 — Portal de clientes con el código por correo, sin autoregistro (reemplaza "login con Google")
Reemplaza la reserva del login con Google para el portal de clientes (entradas del
2026-10-23). El portal usa el mismo código por correo de Supabase, pero con
`shouldCreateUser: false`: las cuentas las crea el usuario en el panel de Supabase y nadie
se registra solo. La pantalla responde igual exista o no el correo, para no revelar quién es
cliente. Sin panel de administración: obras, avances, fotos y documentos se cargan desde el
panel de Supabase (`docs/GUIA_CARGA_OBRAS.md`). Interruptor `site.portalClientes`, apagado
en producción (solo se enciende con un commit, como `accesoPremium`); apagado, `/portal`
responde 404 y los enlaces "Acceso clientes" no se muestran.

## 2026-10-30 — Datos del portal: 6 tablas, RLS de solo lectura por membresía, Storage por carpeta
- Tablas: `obras`, `obra_miembros`, `etapas`, `avances`, `obra_materiales` y
  `documentos` (migración 004). Etapas separadas de avances para no mezclar el estado de
  la etapa con las entradas del diario de obra.
- RLS: primera vez que usuarios autenticados leen datos. Solo `select` para
  `authenticated`, solo filas de obras donde el usuario es miembro; sin permisos ni
  políticas de escritura. El portal lee con la sesión del usuario (clave publishable),
  nunca con la clave secreta: la barrera es la base de datos, no el código.
- Storage: bucket privado `obras`; las rutas empiezan con `{obra_id}/` (sin prefijo):
  fotos en `{obra_id}/avances/{avance_id}/archivo` y documentos en
  `{obra_id}/documentos/archivo`. La política de lectura compara
  `(storage.foldername(name))[1]` con las obras del usuario. Las fotos no tienen tabla: el
  portal lista la carpeta del avance.
- Fotos con URL firmada de 10 min, mostradas con `<img>` (no `next/image`: el
  optimizador guardaría copias de fotos privadas en caché). Documentos por la ruta
  `/portal/documentos/[id]`, que verifica la sesión, firma una URL de 60 s con el cliente
  del usuario y redirige; la URL no se genera al cargar la página.
- Videos: solo enlaces de YouTube (`youtube.com`, `youtu.be`) y Vimeo (`vimeo.com`),
  con CHECK en la base y validación zod. Se incrustan con el formato oficial
  (`youtube-nocookie.com/embed/`, `player.vimeo.com/video/`) armado a partir del
  identificador; nunca se incrusta la URL tal como se escribió.
- Prueba de aislamiento: SQL en una transacción con `rollback` (cliente A no ve la obra
  de B y nadie escribe) y prueba de punta a punta con dos cuentas de prueba, con
  aprobación previa del usuario.

## 2026-10-30 — `/portal` con noindex y X-Robots-Tag, sin Disallow
Igual que la decisión del interruptor de lanzamiento: con Disallow, Google no lee el
`noindex`. `/portal` lleva `noindex` en la metadata y `X-Robots-Tag: noindex, nofollow`
siempre, aunque el sitio esté lanzado.

## 2026-10-30 — Menú en el celular con `<details>`
El menú de secciones estaba oculto en móvil (`hidden md:block`), donde llega casi todo el
tráfico: los enlaces nuevos ("Para inversionistas", "Acceso clientes") no se verían. Se
agrega un menú desplegable con `<details>`/`<summary>`, que funciona sin JavaScript.

## 2026-10-31 — La Fase 7 entra en `v1.0.0`, apagada (reemplaza "sale como v1.1.0")
Reemplaza la versión de la entrada "Cambio de alcance: inversionistas y portal privado de
clientes (v1.1.0)" del 2026-10-30. La rama `feat/inversionistas-portal` se integra a `main`
antes del despliegue, sin tag, y `v1.0.0` se pone al desplegar e incluye esta fase: la
sección "Para inversionistas" pública y el portal con `site.portalClientes` apagado (en
producción `/portal` responde 404 y "Acceso clientes" no aparece). En Vercel no se
configura `NEXT_PUBLIC_PORTAL_CLIENTES`. Motivo: la fase está probada de punta a punta y
el portal apagado no expone nada; desplegar una sola versión evita mantener dos líneas.

## 2026-10-31 — Portal de clientes encendido en producción (reemplaza "portal apagado" de la entrada anterior)
Decisión del usuario, tras la prueba de punta a punta. `site.portalClientes` pasa a ser la
constante `true`, sin variable de entorno: `NEXT_PUBLIC_PORTAL_CLIENTES` deja de leerse
(antes solo funcionaba fuera de producción). Apagarlo es poner `false` en un commit.
`site.lanzado` y `site.accesoPremium` no cambian. Con el portal encendido, "Acceso clientes"
aparece en el menú y el pie, y `/portal` acepta el código por correo solo para cuentas que
ya existen en Supabase Auth. Lo que queda pendiente (aviso de privacidad con los datos del
portal, Supabase Pro, primera carga con la plantilla SQL) pasa a ser requisito antes de
cargar la obra del primer cliente, no antes de encender el código: sin obras cargadas, el
portal no muestra datos de nadie.

## 2026-10-31 — Los commits de este repo van con la cuenta de GitHub chucospanes
Vercel (cuenta chucospanes-9163) bloqueó el despliegue del commit `2148a9b` porque su autor
era un correo de otra cuenta de GitHub. El usuario configuró en este repo, solo en local
(`git config` sin `--global`), `user.name` = "chucospanes" y el correo de esa cuenta, e
hizo un commit vacío (`28f4d44`) con el que el despliegue pasó. **Regla:** el autor de
los commits debe ser la cuenta chucospanes; Claude nunca cambia `user.email` ni
`user.name` ni usa `--author`. Pendiente: confirmar si Vercel también bloquea commits con
la línea `Co-Authored-By` de Claude; si los bloquea, esa línea se deja de poner en este
repo.

## 2026-10-31 — Vercel Hobby mientras el sitio no esté lanzado; Pro antes de lanzar
Matiza "Hosting: Vercel Pro" (2026-10-25). Decisión del usuario: el proyecto sigue en el
plan Hobby (cuenta chucospanes-9163) mientras `site.lanzado` sea `false`, y pasa a Pro
antes del commit que lo encienda. Pasar a Pro queda en la lista de verificación previa al
lanzamiento del README. Riesgo aceptado: mientras tanto el sitio es público en
`roca-fuerte-web.vercel.app` (con `noindex`) y el portal está encendido; las reglas de
Hobby excluyen el uso comercial.

## 2026-10-31 — Confirmado: `Co-Authored-By` no bloquea el despliegue en Vercel
Cierra el pendiente de "Los commits de este repo van con la cuenta de GitHub chucospanes".
Vercel desplegó `8aa05e0` (autor chucospanes, con la línea `Co-Authored-By` de Claude) sin
bloqueo (Ready). La línea se sigue usando; lo que Vercel revisa es el autor del commit.

## 2026-10-31 — WhatsApp real: +503 7821-6321 (reemplaza "WhatsApp mientras el número sea placeholder")
`site.whatsapp` = `50378216321` (solo dígitos, como lo pide wa.me) es el único lugar del
número; en pantalla se muestra `+503 7821-6321` con `whatsappVisible()`, derivado del mismo
valor. Se quita el modo "número de prueba" (`whatsappEsPlaceholder`): los botones ya no
caen en `#contacto`, el aviso "Número de WhatsApp pendiente" de Contacto desaparece,
schema.org lleva el teléfono y `/api/clic` empieza a guardar clics en producción.

## 2026-11-01 — Plano de la casa en la web: resolución media y protección ligera
Decisión del usuario. Solo para la imagen del plano de la casa (no fotos de obra ni el
resto del sitio):
- **Resolución media:** la web sirve una copia de 1800 × 1737 px, reducida del PNG v4 de
  3550 × 3425 (lanczos3, PNG sin paleta: sin recortar ni cambiar colores). Las notas generales
  se leen al ampliar en el celular. Como el optimizador de imágenes no agranda, nadie puede
  pedir más de 1800 px. La alta resolución queda solo en el PDF de la ficha premium. El PNG
  original no está en `public/`.
- **Protección ligera:** sin menú del clic derecho, `draggable=false`,
  `-webkit-touch-callout: none` y `user-select: none`, sin JavaScript adicional ni
  dependencias. Disuade la copia casual; no la impide (captura de pantalla, herramientas del
  navegador). El `alt` descriptivo se conserva.

## 2026-11-02 — Hero: "Casas que duran. Y te lo demostramos." (matiza "Sin superlativos ni promesas de resistencia")
Decisión del usuario. La promesa central del sitio pasa a ser calidad durable y comprobable:
título "Casas que duran. Y te lo demostramos." y subtítulo "Cada material, cada etapa y cada
refuerzo, documentados en video. Tú lo compruebas antes de comprar." Matiza la regla del
2026-10-23: "duran" es una promesa de durabilidad, aceptada porque va atada a la prueba
("te lo demostramos") y no a un superlativo. La regla sigue para todo lo demás: nada de
"antisísmica", "resiste terremotos" ni garantías; la norma RTS solo se menciona en Calidad.
Consecuencia: publicar los primeros videos de materiales y refuerzo pasa a la lista previa
al lanzamiento (sin ellos, la promesa sale vacía). La metadata no cambia: no usaba el
título anterior.

## 2026-11-02 — Lema en el pie y "Por qué construimos así" en dos pilares
Decisión del usuario. El lema "El mejor uso de los recursos es ayudar a tu comunidad" vive
en `site.lema` y va en el pie de las páginas públicas, debajo de la línea actual (no la
reemplaza); no va en el hero, ni en el portal ni en la ficha premium (no tienen pie). La
sección 01 se reorganiza en dos pilares, en este orden: **Calidad comprobable** (principal:
materiales con especificación, bitácora en video y portal privado del cliente) y
**Comunidad**, solo con "Contratamos mano de obra de la zona." (sin mencionar ferreterías
ni compras locales, y sin agregar datos no confirmados). Salen "Sin sorpresas en el precio"
(lo cubre el paso 3 de Cómo trabajamos) y "Desde donde estés" (queda en el punto del portal).

## 2026-11-02 — Cambio de alcance: catálogo de casas en venta (`/casas`)
Decisión del usuario, en la rama `feat/catalogo-casas`. Casas concretas a la venta, distintas
del modelo Esparta: `/casas` (tarjetas) y `/casas/[slug]` (detalle), bloque "Casas
disponibles" en la portada (3 primeras no vendidas; sin casas publicadas, no se muestra) y
enlace "Casas" siempre visible en el menú, el menú móvil y el pie (catálogo vacío: aviso y
botón de WhatsApp).
- **Una sola fuente por dato:** lo del modelo (planta, m², materiales, calidad) sigue en la
  portada; lo de cada casa (ubicación, lote, precio, qué incluye, estado, etapa, fotos,
  video) vive SOLO en `casas_venta` (migración 005). Con `planta_esparta = true`, m²,
  dormitorios y baños van en null y se toman de `esparta.ts`. Lotes rectangulares por ahora
  (`lote_m2` se calcula): el lote se cambia editando la fila, sin desplegar.
- **Ubicación pública:** distrito, municipio y departamento, sin dirección exacta.
- **Seguridad:** lectura pública solo de `publicada = true`, sin escritura para anon ni
  authenticated. Fotos en el bucket PÚBLICO `casas` (5 MB, JPEG/PNG/WebP), separado del
  privado `obras`, sin políticas en `storage.objects` (no se lista ni se sube). Riesgo
  aceptado: un archivo del bucket se descarga por su URL aunque la casa no esté publicada
  (la ruta lleva un uuid); la guía dice subir solo fotos que ya se pueden ver. Nada del
  portal cambia.
- **Plano de cada casa:** a resolución media (lado mayor ≤ 1800 px, CHECK) y con la misma
  protección ligera que el de la portada.
- **Estados:** "Vendida" se muestra al final, sin precio ni botón y fuera del bloque de la
  portada (social proof; para ocultarla, `publicada = false`). "Reservada": etiqueta, sin
  precio, con botón de WhatsApp.
- **Precios y hero:** la tarjeta "Comprar esta casa" deja de tener datos propios y lleva al
  catálogo (o a la casa, si hay una sola); sale `site.precios.comprarCasa`. El botón
  principal del hero pasa a "Ver casas en venta" (`/casas`) y el de Contacto a mensaje
  general. Pendientes del inventario que pasan al catálogo: #1 (precio), #3 (ubicación),
  #4 (qué incluye) y #5 (desglose de la compra en la ficha premium).
- **Clics:** opción y ubicación `casa` y columna `casa_id` en `clics_venta` (migración 006).
  `/api/clic` valida `casa_id` como uuid y que sea de una casa publicada; si no, descarta el
  clic como los demás inválidos (nunca un 500). La vista `clics_venta_resumen` sigue sin
  permisos para anon y authenticated después del `create or replace`.
- **Dependencia nueva:** la parte pública pasa a leer Supabase. Si falla, el bloque de la
  portada no se muestra y `/casas` muestra un aviso con WhatsApp; la landing no se cae. Un
  motivo más para decidir Supabase Pro.
- **SEO:** metadata y schema.org por casa; en el sitemap solo con `site.lanzado`.

## 2026-11-02 — Casa inexistente: 404 real desde el proxy, siempre con noindex
Pedido del usuario: `/casas/[slug]` de una casa que no existe respondía 200 con el aviso de
"no encontrada" (un 404 blando). Causa: con Partial Prefetching, Next empieza a enviar la
respuesta (y fija el estado en 200) antes de que la página llame a `notFound()`; leer la casa
fuera de `<Suspense>` no lo cambia, y un `rewrite` con `status: 404` tampoco (Next lo ignora).
Solución, la que recomienda la documentación de Next: `proxy.ts` revisa el slug ANTES de
renderizar. Formato inválido: 404 sin consultar nada. Formato válido: una consulta mínima a
`casas_venta` (solo el id, clave publishable; caché en memoria de 60 s, acotada a 500
entradas). Si no existe o no está publicada, el proxy responde 404 con el HTML de la página
estática `/casa-no-disponible` (mismo diseño del sitio), `X-Robots-Tag: noindex, nofollow` y
`Cache-Control: private, no-store`, sin importar `site.lanzado`. Si Supabase no responde en
1.5 s, la visita sigue pero marcada noindex, y la página muestra "No pudimos cargar esta
casa" (con meta noindex). Respaldo: una casa ocultada hace menos de un minuto puede pasar el
proxy y salir con el `notFound()` de la página (200 con meta noindex). Costo: una consulta a
Supabase por slug y por minuto en cada instancia.

## 2026-11-02 — Clics por casa del catálogo y ubicación `catalogo`
Aprobado por el usuario con la migración 006. El botón "Quiero esta casa" de cada casa (no
en las vendidas; sí en las reservadas) abre WhatsApp con un mensaje que nombra la casa y
cuenta el clic con opción y ubicación `casa` y su `casa_id`. `/api/clic` valida `casa_id`
con zod (uuid, solo y siempre con la opción `casa`) y revisa en la base que la casa exista y
esté publicada antes de insertar; si no, descarta el clic con 400 como los demás inválidos.
Si la base falla al revisar, descarta con 204 y lo registra en el log: nunca un 500. La
ubicación `catalogo` cuenta el WhatsApp de `/casas` vacío o con error, y el de una casa que
no se pudo cargar (opción `general`).

## 2026-11-02 — SEO de las casas del catálogo
- Cada casa: título "{nombre} · {municipio} · {marca}", descripción (la de la fila o una
  armada con ubicación, lote y precio visible), canonical `/casas/{slug}` y la foto de
  portada como imagen al compartir (sin portada, la imagen general del sitio).
- schema.org `RealEstateListing` (tipo reciente, fuera del vocabulario estable; verificado
  en schema.org) con la casa como `SingleFamilyResidence` en `about` (municipio,
  departamento y país, sin calle) y `offers` solo cuando el precio se muestra.
- Sitemap: `/casas` y cada casa publicada, solo con `site.lanzado`.
- noindex siempre (también lanzado) en: casa inexistente (404 del proxy),
  `/casa-no-disponible`, la casa que no se pudo cargar y `/casas` cuando no se pudo cargar.
- Corregido de paso: el escape de `<` en el JSON-LD (`DatosEstructurados`) no hacía nada
  (el escape escrito en el código como string de JS ya es `<`). Ahora `lib/json-ld.ts` escapa de verdad; importa porque el
  JSON-LD de las casas lleva texto cargado en Supabase.

## 2026-11-02 — Botón principal del hero según haya casas publicadas
Matiza "el botón principal del hero pasa a Ver casas en venta" (cambio de alcance del
catálogo). Decisión del usuario: con 1 o más casas disponibles (no vendidas), "Ver casas en
venta" o "Ver la casa" si hay una sola; con 0 o si Supabase no responde, vuelve el
WhatsApp de comprar (opción `comprar`, ubicación `hero`), para que la acción principal nunca
lleve a un catálogo vacío. Sale de la misma lectura en caché que el bloque "Casas
disponibles" y Precios (`casasDisponibles()` sobre `listarCasas()`), sin consulta nueva. La
tarjeta de Precios no cambia: sin casas lleva a `/casas`, que muestra el aviso y WhatsApp.

## 2026-11-02 — Tarjeta "Comprar una casa" de Precios con la misma regla del hero
Reemplaza "La tarjeta de Precios no cambia" de la entrada anterior. Decisión del usuario: con
1 o más casas disponibles, la tarjeta lleva al catálogo (o a la casa, si hay una sola); con 0
o si Supabase no responde, su botón es "Quiero esta casa" con el WhatsApp de comprar (opción
`comprar`, ubicación `precios`). Misma lectura en caché, sin consulta nueva.

## 2026-11-03 — Cambio de alcance: hero en 3 pantallas, "Lo que nos diferencia", "Construir a pedido", sin promesa de video y facturas en el portal
Decisión del usuario, en la rama `feat/diferenciadores` (se une a `main` con su visto bueno
sobre capturas a 390 y 1280 px).
- **Hero en 3 pantallas, avance solo manual** (deslizar, flechas y puntos; sin avance
  automático). Pantalla 1: "Casas que duran." / "Construcción reforzada." con el botón dinámico
  (casa, catálogo o WhatsApp). Pantalla 2: "Construcción documentada." / "Etapa por etapa." con
  "Ver la bitácora". Pantalla 3: "No es una casa más, es tu hogar." / "Tu lugar seguro." con
  "Construir a pedido". Fondos: fotos reales de la obra de San José Villanueva (las mismas de
  su ficha en el catálogo), y color de la marca donde no hay foto. Sin fotos de stock.
  **"Construcción reforzada" reemplaza a "Y te lo demostramos"** (y a la bajada "documentados en
  video"); matiza la entrada del 2026-11-02 sobre el hero. Sigue la regla: nada de
  "antisísmica", "resiste terremotos" ni garantías.
- **"Lo que nos diferencia" reemplaza "Por qué construimos así" y sus dos pilares.** En todas
  las casas: construcción documentada etapa por etapa; estándares de seguridad internacionales,
  documentados; materiales que cumplen la norma y sus especificaciones; portal privado de
  seguimiento; mano de obra de la zona. En casas a pedido: transparencia en el costo de los
  materiales (no vendemos materiales: el costo lo pone el mercado) y acabados a elección (lo
  que sale del estándar se cotiza aparte; la instalación puede variar ligeramente). Sin
  marcas de materiales en esos textos. El lema sigue en el pie.
- **"Construir a pedido"** = toda casa que se vende antes de construirse, en terreno nuestro o
  del cliente. Reemplaza "Construir en tu terreno" / "Construir Esparta en mi terreno" en
  botones, la tarjeta de Precios y los textos. Mensaje de WhatsApp: "Hola, quiero una casa
  Esparta a pedido." Los valores internos no cambian (`construir` en `clics_venta` y `leads`,
  `construccion_terreno` en `obras`). Las casas del catálogo son casas nuestras con el modelo
  estándar.
- **El video deja de ser promesa:** será ocasional. Todo texto que prometía video en cada etapa
  pasa a "documentado etapa por etapa". Donde haya videos reales se siguen mostrando; la
  bitácora deja de mostrar "Videos: Próximamente" en las etapas sin video.
- **Portal: tipo de documento `factura`** (migración 007, la aplica el usuario), con su propio
  apartado en la obra. El código no depende de que la 007 esté aplicada: sin facturas, el
  apartado no aparece.

## 2026-11-04 — Sin marcas de materiales en el sitio público (reemplaza la del 2026-10-24 para lo público)
Decisión del usuario. Reemplaza "La marca de cada material es pública; premium son las
cantidades" (2026-10-24) en todo lo público: sale la columna "Marca" de la tabla de materiales
(y de la ficha premium, que lee los mismos datos) y las menciones en Calidad e Inversionistas.
El campo `marca` sale de `esparta.materiales`. En el portal privado de clientes se queda
(`obra_materiales.marca`, cargado por obra). Junto con esto, con el visto bueno sobre las
capturas: "estándares de seguridad internacionales" se queda tal cual; la foto del trazo sigue
en la pantalla 1 del hero (los trabajadores dieron permiso); la pantalla 2 pasa a color de la
marca hasta tener una foto horizontal. La foto del hero se sirve en AVIF (WebP de respaldo),
calidad 60 (va bajo un velo oscuro), con carga inmediata y prioridad alta.

## 2026-11-04 — Pendientes del sitio llenados por el usuario
Decisión del usuario (textos, en `main`):
- **Precio de construir a pedido: "A consultar"** (`A_CONSULTAR` en `site.ts`; no es un dato
  pendiente: se publica así).
- **Bitácora sin porcentajes de avance**, solo el estado. Es la obra de San José Villanueva:
  Terracería terminada; "Trazo y zanjeado" en proceso desde el 2026-10-25; las demás "Por
  iniciar", sin fecha (la fecha real se pone cuando arranque cada una). Reemplaza "Avance de
  Terreno y trazo como PENDIENTE" (2026-10-23).
- **Redes sociales fuera del pie** hasta que existan; se agregan una por una en `site.redes`.
- **Preguntas frecuentes respondidas** (contado 30 % al firmar y el resto por etapas, FSV,
  banco, desde el exterior con poder, 60–90 días de obra) y sin la pregunta de la garantía.
- **Materiales:** bloque (ASTM C90) y acero (grado 40, ASTM A615) con especificación; los
  demás "Por confirmar", se llenan conforme se compran. Techo: "Techo de lámina a dos aguas",
  sin porcentaje de pendiente en el sitio (el plano dibujado sí lo trae).
- **Calidad sin la norma RTS ni el profesional que firma** hasta que haya ingeniero
  responsable (quedan en `calidadConIngeniero`, sin mostrarse).
- **Aviso de privacidad:** responsable Patricio Posada (persona natural; pasa a "Roca Fuerte,
  S.A.S." al quedar inscrita en el CNR), domicilio La Libertad Este, correo
  privacidad@constructorarocafuerte.com y WhatsApp; acuse en 24 horas hábiles y respuesta en
  10 días hábiles; contactos que no son clientes, 6 meses desde el último contacto; clientes,
  lo que exija la ley. Nueva sección del portal (contratos, documentos y facturas). El
  párrafo de píxeles (Meta y TikTok) queda en las notas para el abogado, sin publicar: el
  píxel no está instalado y el aviso publicado sigue diciendo "No usamos cookies de
  publicidad". Se mantienen la franja de borrador, la fecha de publicación pendiente y la
  nota de la IP.

## 2026-11-04 — Ajustes finales de pendientes
Decisión del usuario. Precios: la introducción pasa a "Cotización clara y cerrada antes de
empezar." (la anterior prometía publicar el precio, y ahora dice "A consultar"). Materiales:
la columna "Por qué" se oculta (celular y escritorio) hasta tener las razones; el dato sigue en
`esparta.materiales`. Bitácora: Terracería del 25 de octubre de 2026 (terminada) y "Trazo y
zanjeado" del 3 de noviembre de 2026 (en proceso), con sus descripciones aprobadas. Aprobados
como quedaron: el párrafo de píxeles sin publicar, "el tiempo que exija la ley" sin sello, el
borrado a 6 meses como pendiente técnico, el titular en `site.privacidad` y las fechas que no
se dieron, sin publicar.

## 2026-11-04 — Avance público de las casas en Supabase (`casas_venta_etapas`) y la casa como obra propia
Decisión del usuario (propuesta aprobada). Reemplaza `src/content/bitacora.ts` (la bitácora en
el código) y "Bitácora sin porcentajes" queda igual (sin porcentajes, solo estado).
- **Una sola fuente** para la bitácora de la portada y el avance de la ficha: la tabla pública
  `casas_venta_etapas` (migración 008), ligada a cada casa del catálogo, con la misma seguridad
  que sus imágenes (lectura solo si la casa está publicada; nadie escribe desde la web). La
  etapa actual de la ficha sale de la etapa en proceso.
- **El portal no se toca**: sus etapas siguen privadas y se cargan aparte. Se descartó una
  vista pública sobre las tablas del portal: abriría una puerta desde la web anónima hacia los
  datos privados por ahorrar una carga.
- **La casa de San José Villanueva es nuestra y está a la venta.** La bitácora muestra "Obra en
  curso: {nombre}" y, según el estado de la casa: "Casa propia de Roca Fuerte, a la venta." /
  "…, reservada." / "Casa construida por Roca Fuerte, ya vendida. El avance sigue en el portal
  privado de su dueño.", con "Ver la casa" y la nota "Las obras de nuestros clientes se siguen
  en su portal privado." Sin obra con etapas, "Bitácora de obra"; si Supabase falla, lo dice.
  Etiqueta "Casa Roca Fuerte · En venta" en las casas disponibles (tarjeta, portada y ficha).
  En la ficha, "Ver el avance de esta casa" lleva a su propia sección de avance (así sirve para
  cualquier casa, no solo la de la portada).
- **Al venderse, el avance público se congela** en la fecha de la venta y sigue solo en el
  portal. La misma casa ya está en el portal como obra (modalidad compra) con el usuario como
  miembro; el día de la venta se agrega al comprador.
- **Videos de etapas: solo YouTube y Vimeo**, como el resto de la base (antes el código
  aceptaba TikTok e Instagram como enlaces). Sale `videoEmbed` de `lib/video.ts`.

## 2026-11-05 — Documentos del portal en foto y plantillas de avance, documento y materiales
Decisión del usuario. Los documentos del portal (facturas, permisos…) pueden ser fotos JPG, PNG
o WebP además de PDF: el bucket ya los aceptaba y la base no limita la extensión, así que no
cambia la base. La tarjeta de cada documento dice "PDF" o "Imagen" según la extensión del
archivo; la ruta se lee en el servidor y no se manda al navegador. Las cargas de avances,
documentos y materiales pasan a plantillas SQL con candados ALTO (como las del catálogo): el
avance indica la etapa por su número y no se duplica (misma fecha y título), el documento exige
el archivo ya subido en la carpeta de documentos de su obra, y los materiales van varios a la
vez, sin repetidos y con marca opcional (la marca solo se ve en el portal).

## 2026-11-05 — Cambio de alcance: panel de administración `/admin` (v1)
Decisión del usuario, en la rama `feat/admin`. Un panel para cargar contenido desde el celular,
sin SQL, solo para cuentas administradoras (al inicio, solo la del usuario), con el mismo
inicio de sesión con código por correo. Para lo que cubre, reemplaza la carga con las plantillas
SQL de `docs/GUIA_CARGA_OBRAS.md` y la plantilla 5 de `docs/GUIA_CARGA_CASAS.md` (siguen
sirviendo).
- **El permiso vive en la base, no en el código.** Tabla `administradores` (nadie la lee ni la
  escribe desde la web; el usuario se da de alta por SQL) y función `es_admin()`. Clientes y
  administradores siguen **sin permisos de escritura en las tablas**: el panel escribe solo con
  funciones de la base (`security definer`) que revisan `es_admin()`, con los mismos candados que
  las plantillas. Los administradores leen todo con políticas extra (se suman a las de los
  miembros). Storage: subida solo para administradores y solo en la carpeta de un avance que
  exista en esa obra; **sin borrar ni sobrescribir** archivos.
- `obras.casa_id` liga una obra con su casa del catálogo: "cambiar etapa" actualiza la etapa del
  portal y la pública de la casa (mismo orden y nombre) en una sola transacción; si la casa está
  vendida, solo el portal.
- `registro_admin`: quién hizo qué y cuándo, escrito por las mismas funciones.
- `/admin`: `noindex` y `X-Robots-Tag` siempre, sin `Disallow` y sin enlaces públicos; a quien
  no es administrador le responde 404.
- **v1:** avance nuevo con fotos (comprimidas en el navegador a JPG de 2000 px, nombradas en
  orden y subidas directo del celular a Storage), cambiar etapa y agregar fotos a un avance. Sin
  borrar nada. **v2:** documentos, materiales, segundo factor para `/admin` y avance en borrador.
  **v3:** agregar comprador y casas del catálogo. Migración 009 (la aplica el usuario), con prueba
  con rollback y prueba de peticiones manipuladas con una cuenta de cliente.

## 2026-11-05 — Avances del portal publicados en la ficha de la casa ("Diario de obra")
Decisión del usuario, en la rama `feat/avances-publicos`. Desde el panel, un avance de una obra
ligada a una casa del catálogo (no vendida) se puede publicar en la ficha de esa casa: fecha,
título, descripción, video y fotos, en orden cronológico, en el bloque "Diario de obra" dentro de
"Avance de la obra". En "Avance nuevo", la casilla "Publicar también en la ficha de la casa" va
**marcada por defecto** y solo aparece en obras ligadas a una casa no vendida. Un avance ya
existente se publica o se quita de la ficha desde la página de la obra.
- **Copia, no puerta al portal** (opción aprobada): tabla pública `casas_venta_avances` (migración
  010) con una COPIA de los campos publicados, sin ninguna referencia a las tablas del portal; las
  fotos se copian al bucket público `casas` en `{casa_id}/avances/{publicacion_id}/NN.jpg`. La
  liga vive del lado privado (`avances.publicacion_id`). Se descartó servir las fotos del bucket
  privado con una ruta del servidor (abriría una puerta desde la web anónima hacia `obras`).
- La publicación se crea oculta y se hace visible recién al terminar de copiar las fotos: nunca
  se ve a medias. Antes de copiar, el servidor revisa que la foto no tenga EXIF ni GPS (las del
  panel nunca los tienen; una subida a mano podría).
- **Quitar de la ficha** borra la fila pública y las copias del bucket `casas`; el avance y sus
  fotos del portal no se tocan.
- **Casa vendida:** lo publicado se congela, como la bitácora (no se publica ni se quita nada).
- Mismo modelo de seguridad que la 009: escritura solo con funciones que revisan `es_admin()`,
  Storage solo para administradores y solo en la carpeta de una publicación de esa casa.

## 2026-11-05 — Lo público muestra solo casas nuestras no vendidas; la vendida se oculta (reemplaza tres decisiones anteriores)
Decisión del usuario, en la rama `feat/vendidas-ocultas`. **Reemplaza:** "Vendida se muestra al
final, sin precio ni botón" (2026-11-02, catálogo de casas), "Al venderse la casa, el avance
público se congela" (2026-11-04, `casas_venta_etapas`) y "Casa vendida: lo publicado se congela"
(2026-11-05, Diario de obra).
- **Lo público muestra solo casas nuestras** (`casas_venta`) en construcción, terminadas o
  reservadas (la reservada sigue con etiqueta y sin precio). Las obras a pedido de clientes o
  inversionistas nunca son públicas: solo existen en el portal. Candado en la base: solo una obra
  de modalidad `compra` puede ligarse a una casa del catálogo (`obras_casa_solo_compra`).
- **Casa vendida**, oculta en la BASE (migración 011), no solo en el código: la política pública
  de `casas_venta` excluye las vendidas y, en cascada, sus imágenes, etapas públicas y diario de
  obra (nada se borra). Lo único que sale de una vendida es modelo y departamento, con la función
  `casas_vendidas()`, para la tarjeta mínima del catálogo: "{modelo} · Vendida · {departamento}",
  con la ilustración de la fachada del modelo, sin enlace, precio, distrito, municipio, foto real
  ni diario. Su ficha responde 404 con noindex (el proxy ya lo hace cuando no la encuentra). No
  aparece en "Casas disponibles". Riesgo aceptado: las fotos ya subidas al bucket público siguen
  accesibles para quien tenga su URL exacta (no se listan; la ruta lleva un uuid).
- **Bitácora de la portada:** la siguiente casa nuestra en obra (en construcción con etapas; si no
  hay, terminada o reservada con etapas). Si no hay ninguna, la sección no aparece y se ocultan los
  tres enlaces a `#bitacora` (menú, pantalla 2 del hero y "Lo que nos diferencia").
- **Panel:** con la casa vendida no se publica, pero sí se puede "Quitar de la ficha" y borrar las
  copias públicas de sus fotos (`admin_despublicar_avance` y la política de borrado del bucket
  `casas` dejan de exigir que no esté vendida).

## 2026-11-05 — Cambio de alcance: sección "Hermano cercano" (salvadoreños en el exterior)
Decisión del usuario, en la rama `feat/hermanos`. Sección nueva en la portada, después de "Lo que
nos diferencia" (`id="hermanos"`), para quien vive fuera de El Salvador: título "Hermano
~~lejano~~ cercano." ("lejano" tachado y oculto al lector de pantalla, que lee "Hermano
cercano"), subtítulo, cuatro puntos (comprar sin viajar con un poder, pagos por etapas por
transferencia, la obra en el portal desde cualquier país, construir a pedido en terreno nuestro o
de la familia) y botón de WhatsApp con su propio mensaje ("Hola, vivo fuera de El Salvador y
quiero información para tener mi casa."). Fondo: mapamundi simplificado en trazo fino, muy
tenue, con líneas punteadas curvas desde Los Ángeles, Houston, Washington, Nueva York, Canadá,
España, Italia y Australia hasta El Salvador (punto terracota); SVG en línea, decorativo
(`aria-hidden`), sin imágenes ni dependencias; la animación de las líneas se apaga con
`prefers-reduced-motion`. Enlace "Hermano cercano" en el menú. Conteo: opción `general` (ya
existe) y ubicación nueva `hermanos` (migración 012, la aplica el usuario).

## 2026-11-10 — Foto de la pantalla 1 del hero: bastones de varilla (reemplaza la del trazo)
Decisión del usuario. La pantalla 1 del hero ("Casas que duran. / Construcción reforzada.") pasa
a la foto de los bastones de varilla de hierro anclados a la fundación
(`public/hero/obra-sjv-bastones.jpg`, copia exacta del original del usuario, sin EXIF, XMP ni
GPS), servida igual que la anterior: AVIF/WebP responsivo, calidad 60, carga inmediata y
prioridad alta. Alt: "Bastones de varilla de hierro anclados a la fundación, donde se levantarán
las paredes". Encuadre `object-position: 65% 50%` (en el celular, centrado en los bastones). El
velo no cambia: contraste medido sobre el fondo real (percentil 98 del píxel más claro detrás del
texto) de 7.9:1 o más en el título y 6.9:1 o más en el subtítulo, a 390 y 1280 px. Sale del repo
la foto del trazo (`obra-sjv-trazo.jpg`; queda en el historial de git). Límite conocido: la foto
mide 1109 px de ancho; en pantallas anchas el navegador la estira.

## 2026-11-12 — El corredor de la Esparta va repellado en gris cálido, sin bloque visto (corrige 2026-10-29)
Decisión del usuario. Corrige "bloque visto sellado en el corredor" de la entrada del 2026-10-29
(el modelo pasa a llamarse Esparta). El corredor va repellado y pintado en gris cálido, con la
columna oscura en la esquina; la sala, repellada y pintada en terracota. La elevación vigente es
`assets/fachada-esparta.pdf` (igual byte por byte a `Casa_Modelo_Esparta_fachada_v2.pdf`, que ya
decía "Corredor repellado en gris cálido"); lo viejo era el PNG del sitio y su recorte para
compartir. `public/fachada-esparta-v2.png` se genera del PDF (3560 × 2240, render al doble y
reducido para conservar las cotas finas) y `assets/og-fachada-v2.png` es el mismo recorte que el
anterior (encuadre medido contra la imagen vieja); salen `fachada-esparta.png` y `og-fachada.png`.
La ilustración de casa vendida pasa a `fachada-esparta-limpia-v2.svg` (corredor liso). Nombres
nuevos porque la caché de imágenes va por URL.

## 2026-11-12 — Precio por modalidad de venta (migraciones 013 y 014)
Decisión del usuario, en la rama `feat/modalidades-precio`. Una casa del catálogo puede venderse
de varias formas; cada una es una modalidad con su lote, estacionamientos, precio, detalles y una
nota opcional (`casas_venta_modalidades`, 013). **Toda casa tiene al menos una**; el lote, los
estacionamientos y el precio salen SOLO de ahí (una sola fuente). Las columnas viejas de
`casas_venta` (`precio_usd`, lote y `parqueos`) quedan sin uso y se borran en una migración
posterior, con el código nuevo ya desplegado (la 013 es aditiva para no tumbar el sitio
desplegado). Una modalidad se retira con `disponible = false` (no se ve, no se borra).
- **Dónde se ve:** tarjeta del catálogo y bloque de la portada, "Desde {menor precio}" (si hay una
  sola modalidad con precio, el precio sin "Desde"); ficha, las modalidades lado a lado, cada una
  con su botón de WhatsApp que nombra la modalidad; Precios ("Comprar una casa"), el precio desde
  de las casas disponibles; schema.org, una oferta por modalidad con precio. Sin precio cargado,
  "Consultar". Construir a pedido sigue en "A consultar". Sin descuentos ni precio de preventa.
- **Clics:** `clics_venta.modalidad_id` con llave compuesta (la modalidad es de esa casa).
  `/api/clic` exige que la modalidad sea de la casa, esté disponible y la casa publicada.
- **014:** la prueba de la 013 encontró que borrar una casa con clics por modalidad fallaba
  (la revisión en cola de la llave simple `modalidad_id` corría después del borrado en cascada de
  la modalidad). Sale la llave simple; queda la compuesta, un CHECK "no hay modalidad sin casa" y
  un trigger que vacía la modalidad cuando la casa del clic pasa a null.
- **Casa de San José Villanueva:** el terreno hoy es un solo inmueble de 10 × 20 m. Modalidad 1,
  casa con lote propio de 5 × 20 m, 1 estacionamiento, $69,000, con la nota "Lote de 5 × 20 m
  sujeto a segregación en trámite" (la segregación debe quedar inscrita antes de escriturar).
  Modalidad 2, lote completo de 10 × 20 m, 2 estacionamientos, espacio para ampliar o jardín más
  grande, $85,000 (se vende tal cual). Se cargan con SQL fuera del repo, no desde la web.

## 2026-11-12 — Pantalla 3 del hero con una ilustración, rotulada como tal
Decisión del usuario. La pantalla 3 ("No es una casa más, es tu hogar.") lleva de fondo una
ilustración generada (no una foto de la obra ni del modelo: el bloque terracota está del lado
contrario y es más naranja que en la elevación), con la etiqueta visible "Ilustración de
referencia" y un alt que dice que es una ilustración. Matiza "Sin fotos de stock" (2026-11-03):
se acepta porque se declara. Mismo tratamiento que la pantalla 1 (AVIF/WebP responsivo, calidad
60), sin carga prioritaria (no es la primera pantalla), y velo con contraste AA medido.

## 2026-11-12 — Portada de la casa de San José Villanueva: la fundación
Decisión del usuario. La foto de portada (orden 1) de `esparta-san-jose-villanueva` pasa a la de
la fundación con los bastones; las fotos anteriores bajan un lugar. Archivo sin EXIF ni GPS,
nombre sin espacios, subido por el usuario al bucket `casas` y registrado con SQL con candados.

## 2026-11-12 — Área construida 47.50 m² con el corredor techado; el área deja de ser protagonista
Decisión del usuario. **Corrige 43.60 m²** (decisión del 2026-10-23, "Plano del modelo", y todas
las que la repiten): el área construida de la Esparta es **47.50 m²** (9.50 × 5.00 m), porque el
corredor de entrada está techado (2.60 × 1.50 = 3.90 m²) y cuenta. El área útil interior sigue en
38.07 m² (sin el corredor). El estacionamiento no cuenta. Plano de la casa v5
(`assets/plano-casa-esparta-v5.pdf`, copia exacta del de Descargas; PNG de 1800 px generado del
PDF, como no llegó el PNG); salen los v4 del repo.
- **Ajuste comercial:** el área sale del hero, de las tarjetas del catálogo, del bloque de casas
  de la portada y de las descripciones (metadata, Open Graph y schema.org del negocio y de cada
  casa). En su lugar, "Una planta" y el terreno ("Desde 100 m² de terreno": el lote de 5 × 20 m).
  El área queda solo en "La casa" (cuadro de áreas, sin cifras grandes), la ficha de cada casa,
  el área premium y el plano. schema.org conserva `floorSize` (dato técnico, no descripción).
- Supabase no guarda el área de esta casa (planta del modelo, `construccion_m2` vacío): sin SQL.
- **Pendiente:** el plano del lote (`assets/plano-esparta.pdf` y `public/plano-esparta.png`,
  publicado en "La casa") todavía dice "43.60 m² de construcción" en su título.

## 2026-11-12 — Plano del lote v2 (resuelve el pendiente de la entrada anterior)
El usuario pasó el plano del lote corregido ("47.50 m² de construcción (incluye corredor
techado)"): `assets/plano-esparta-v2.pdf` y `public/plano-esparta-v2.png`, copias exactas, con
nombres nuevos; salen `plano-esparta.pdf` y `plano-esparta.png`. La nota "incluye el corredor
techado" se queda; el usuario confirmará con el ingeniero cómo cuenta el corredor en un avalúo.

## 2026-11-17 — Foto de la tarjeta desde un avance, en el panel (migración 015)
Decisión del usuario, en la rama `feat/portada-desde-avance`. La foto de la tarjeta de una casa
(catálogo, bloque de la portada, primera de la ficha e imagen al compartir) se elige en `/admin`
con una foto de un avance publicado en la ficha, sin SQL. **Se reutiliza la regla de siempre:**
portada = foto de orden 1 en `casas_venta_imagenes` (005, la que usó la plantilla 14); sin tablas ni
columnas nuevas.
- **Sin copiar archivos:** se registra la copia pública que ya existe
  (`{casa_id}/avances/{publicacion_id}/NN.jpg`), con alt "Foto de la obra: {título del avance}".
- **Solo una portada, sin huecos:** `admin_elegir_portada` (security definer, `es_admin()`) borra la
  fila de la portada anterior si salió de un avance (el archivo sigue en el Diario de obra), renumera
  las fotos propias 2, 3, 4… en su orden (nunca bajan dos veces) y pone la nueva en 1; al final
  comprueba 1, 2, 3… y una sola portada. Una foto propia desplazada queda segunda.
- **Candados:** casa vendida, publicación oculta, foto que no está publicada o falta en el bucket,
  medidas fuera de 200–4000 px. "Quitar de la ficha" se niega si el avance tiene la portada, y fijar
  fotos no puede dejarla fuera (la tarjeta nunca apunta a un archivo borrado).
- **Medidas desde el servidor:** se leen del encabezado del JPG (SOF base y progresivo; con la
  etiqueta de orientación 5–8 se intercambian), no del navegador. Las fotos del panel ya están
  rotadas y sin EXIF.
- **Fotos verticales:** se permiten, con el aviso "Esta foto es vertical: en la tarjeta se recortará
  arriba y abajo".
- Lectura extra: el administrador lee `casas_venta_imagenes` de todas las casas (para marcar la
  portada). Escritura directa en la tabla, ninguna; un cliente no administrador recibe 42501.
- Sin redeploy: `revalidateTag` del catálogo, como el resto del panel.
- Volver a una foto propia de la casa (que no salió de un avance) sigue siendo con SQL.

## 2026-11-23 — Rediseño de la portada (v2.0.0): constructora y desarrolladora, "casas de calidad comprobable"
Decisión del usuario, con el brief aprobado `docs/REDISENO_PORTADA.md`, en la rama
`feat/rediseno-portada`. Cambia la imagen y el mensaje de la portada, el encabezado y el pie; no
cambia ninguna funcionalidad (rutas, consultas, acciones, RLS, panel ni portal).
- **Identidad:** monograma RF (`public/brand/`, texto en trazos: si la marca cambia en el CNR, se
  cambian esos archivos además de `site.ts`); favicon, `icon.svg` y `apple-icon.png` desde el
  monograma. Siete tokens de color por tono de sección (`tono-claro`, `tono-oscuro`); la portada
  alterna secciones claras y oscuras, sin modo oscuro del sistema. El terracota de las páginas que
  no se rediseñan pasa al acento `#b5462e`.
- **Titulares en Archivo al 85 % de ancho** (eje `wdth` de la misma fuente variable). Motivo: con
  el `clamp(44px, 6.4vw, 92px)` del brief, "COMPROBABLE." mide 369 px a 44 px (medido, aun con el
  espaciado más apretado) y en 390 px solo hay 358: desbordaba. Al 85 % cabe sin bajar el tamaño.
- **Orden:** el del brief (5.1 a 5.10) y, después de "Hermano cercano", las secciones que ya
  existían: La casa, Materiales, Precios, Inversionistas, Preguntas y Contacto. El pie suma los
  enlaces "Casas en venta", "Para inversionistas" y "Preguntas frecuentes" (el menú del brief no
  los tiene).
- **Salen:** el carrusel del hero, "Lo que nos diferencia", la bitácora (pasa a la línea de avance
  de "Proyecto actual") y el bloque "Casas disponibles" (pasa a "Proyecto actual"). Los números de
  sección (01, 02…) también: el brief trae sus propias etiquetas.
- **Solo se afirma lo que se puede comprobar** (sección 7 del brief): sale "estándares de seguridad
  internacionales" (estaba en "Lo que nos diferencia"). Lo cierto hoy: hierro grado 40, bloque de
  norma, bastones de refuerzo, fotos de cada etapa, facturas de materiales, portal de cliente,
  pagos por etapas y mano de obra local.
- **"Proyecto actual"** sale de la base (`leerProyecto`: la casa en obra o la primera disponible,
  sin consultas nuevas): modelo, resumen, una tarjeta por modalidad con su precio ("A consultar"
  sin precio; reservada, sin precio), la nota de segregación y la línea de avance. Imagen: la
  ilustración con "Ilustración de referencia" (la portada de la casa es la misma foto del hero).
  Sin proyecto, la sección y el Diario no aparecen y el hero vuelve al WhatsApp de comprar.
- **Etapas:** "Terminada", "En curso" y "Por iniciar" (no "Pendiente", como se decidió el
  2026-10-23).
- **Precios:** con proyecto, solo "Construir a pedido" (el precio de la casa vive en "Proyecto
  actual"); sin proyecto, vuelve la tarjeta de comprar como antes (`comprar`/`precios`).
- **Pagos:** la pregunta frecuente dice "30% a la firma del contrato, pagos por etapas conforme
  avanza la obra (por transferencia bancaria) y el saldo a la entrega", igual que "Proyecto
  actual" y "Así trabajamos".
- **Ancla:** `#hermanos` pasa a `#hermano` (solo enlaces internos).
- **Clics (`clics_venta`, sin cambios en la base):** cada botón conserva su `opcion` y
  `ubicacion`. Dos reglas nuevas:
  - **"flotante" pasa a significar "el WhatsApp siempre visible":** el botón WhatsApp del
    encabezado (desde 768 px, `general`) cuenta como `flotante`; en el celular está el botón
    flotante y nunca se ven los dos a la vez. Antes el encabezado tenía "Contactar" (a `#contacto`,
    sin conteo).
  - **"Agendar visita a la obra"** cuenta como `comprar`/`hero` (heredero del "Quiero esta casa"
    del hero), con el mensaje "Hola, quiero agendar una visita a la obra de la {casa} en
    {municipio}." armado con la base. Desde la v2.0.0, `hero` en los datos es ese botón (y el
    WhatsApp de comprar del hero cuando no hay casa disponible). Sale `construir`/`hero` (la
    pantalla 3 del carrusel); construir a pedido se sigue contando en precios y contacto.
- **Movimiento solo con CSS:** franja en bucle, aparición con `animation-timeline: view()` dentro
  de `@supports`, brillo en botones y zoom de 1.03 en fotos; todo apagado con
  `prefers-reduced-motion`. Sin dependencias nuevas.

## 2026-11-23 — "Escríbenos por WhatsApp" en el hero y en "Proyecto actual" (reemplaza "Agendar visita a la obra")
Decisión del usuario, antes de aprobar la v2.0.0. Reemplaza el punto "Agendar visita a la obra" de
la entrada anterior. En "Proyecto actual", el botón pasa a "Escríbenos por WhatsApp" con el mensaje
"Hola, quiero información de la Casa Modelo {modelo}." (el modelo sale de la base, no el nombre de
la casa) y el registro `comprar`/`hero`. En el hero, ese mismo botón es el principal (acento) y
"Ver el proyecto actual" (borde, a `#proyectos`) el secundario; sale "Cómo lo comprobamos" (el menú
ya lleva a Calidad comprobable). Sin casa disponible, sigue la regla de antes: solo el WhatsApp de
comprar ("Quiero esta casa", `comprar`/`hero`). Los dos botones registran lo mismo: no se pueden
distinguir sin migración ni cambiar la validación (`esquemaClic` es estricto y `casa_id` va solo
con la opción `casa`).

## 2026-11-23 — Portada más corta: las secciones extra salen o se mudan (matiza "Orden" del rediseño)
Decisión del usuario, antes de aprobar la v2.0.0. Matiza el punto "Orden" de "Rediseño de la
portada (v2.0.0)": las secciones que ya existían dejan de ir después de "Hermano cercano".
- **La casa (modelo Esparta en detalle)** pasa completa a la ficha de cada casa con la planta
  Esparta, antes de "Avance de la obra" (y del Diario de obra), con el id `la-casa`. "Ver el modelo
  Esparta en detalle" apunta a `#la-casa` de la misma ficha; ningún otro enlace usaba `/#la-casa`.
  Como el plano del modelo ya sale ahí, el "Plano" del final de la ficha queda solo para el plano
  propio de una casa.
- **Materiales** pasa a la ficha, debajo de La casa, solo con las filas de especificación
  confirmada (hoy: bloque y acero); las "Por confirmar" no se muestran al público. Sin ninguna
  confirmada, la sección no aparece. Sale la frase de la introducción que hablaba de «Por confirmar».
- **Precios** sale. Las 5 condiciones del terreno y "Construir a pedido" (`construir`/`precios`)
  pasan a la tarjeta "02 · Constructores" de Quiénes somos. Sin casa disponible, la tarjeta de
  comprar (`comprar`/`precios`) aparece en Quiénes somos, junto a la 02. "A consultar" (el precio
  de construir a pedido) deja de mostrarse en la portada.
- **Inversionistas** pasa a la página `/inversionistas` (mismo contenido, mismo botón
  `inversionista`/`inversionistas`, título como h1, encabezado y pie nuevos, noindex heredado). El
  pie enlaza ahí; entra en el sitemap (solo con el sitio lanzado, como las demás páginas).
- **Preguntas** queda al final, antes del pie, sin la pregunta de pagos (la dicen "Proyecto
  actual" y "Así trabajamos"): financiamiento (FSV y banco), compra desde el exterior, plazo y
  permisos.
- **Contacto** sale. La ubicación `contacto` deja de usarse; queda en la base y en la validación.
  Con ella sale el bloque de la ficha técnica premium (solo aparecía con `site.accesoPremium`
  encendido): al encender el acceso premium hay que darle un lugar nuevo.
- **Celular (menos de 768 px):** el Diario de obra pasa a una fila que se desliza (scroll-snap, una
  foto y parte de la siguiente, solo CSS) y "Así trabajamos" a una cuadrícula de 2 × 2.

## 2026-12-07 — Página `/construir`: construir en el terreno del cliente (v2.1.0)
Decisión del usuario, en la rama `feat/construir-terreno`. Contenido y una página nueva; no cambia
la funcionalidad existente.
- **`/construir`**, con el sistema visual de la portada v2.0.0: hero ("Construimos en tu terreno."),
  qué necesitamos para cotizar, cómo funciona (5 pasos), modelo base Casa Esparta, cómo cobramos
  (con las condiciones del terreno, que siguen también en la portada), ¿dónde construimos? y
  preguntas frecuentes. Estática (no lee la base). Promesa nueva: **cotización en 48 horas** con los
  datos completos del terreno.
- **Textos reutilizados, no inventados:** el plazo de obra es el texto exacto de la pregunta
  frecuente ("Entre 60 y 90 días de obra, una vez aprobados los permisos…"), y las respuestas de
  pago desde el exterior y de permisos son las del FAQ de la portada (una sola fuente en
  `content/landing.ts`). El área (47.5 m²) sale de `esparta.ts`.
- **WhatsApp:** todos los botones de `/construir` con opción `construir`, ubicación nueva
  `construir` (migración 016, la aplica el usuario) y el mensaje "Hola, quiero construir en mi
  terreno. Les comparto: ubicación, medidas, foto de la escritura, fotos del terreno, si tiene agua
  y luz, y qué me gustaría construir." Ninguna ubicación existente describía esta página; se
  descartó reusar `contacto` (ya sin uso) para no mezclarla con los clics de la sección Contacto.
- **"Construir a pedido" de Quiénes somos** lleva a `/construir` en vez de abrir WhatsApp y sigue
  contando como `construir`/`precios`: el script de clics ahora cuenta también un enlace interno
  con `data-venta` (sin tocar su destino); la referencia de campaña solo se agrega a los de WhatsApp.
- "Construir en tu terreno" (`/construir`) en el menú (después de "Cómo trabajamos"), en "Hermano
  cercano" (enlace secundario, sin conteo) y en el pie. `/construir` entra en el sitemap (solo con
  el sitio lanzado).
- **El plan "Casa con lote propio" pasa a "Casa con lote de 5 × 20"** (mismo precio y datos). El
  nombre vive en la base (`casas_venta_modalidades`), así que el cambio es un UPDATE que corre el
  usuario (`C:\Proyectos\roca-fuerte-sql\16-renombrar-plan-5x20.sql`, con candados); en el repo
  cambian el ejemplo de la guía de casas y los datos de la prueba 013. La entrada del 2026-11-12
  conserva el nombre viejo (registro histórico).

## 2026-12-07 — Edición sin SQL en `/admin`, P1 (v2.2.0, migración 017)
Decisión del usuario sobre el plan `docs/ADMIN_EDICION_PLAN.md`, en la rama `feat/admin-edicion`.
Solo la P1, ampliada:
- **Editar un avance** (fecha, título, texto, video, etapa): `admin_editar_avance` cambia el avance
  del portal y, si está publicado, su copia pública en la MISMA transacción (lo que hicieron a mano
  los SQL 17 y 19). Sin cambios reales no escribe nada ni deja registro.
- **Texto de la foto de la tarjeta por referencia:** `casas_venta_imagenes.publicacion_id` liga la
  portada que sale de un avance con su publicación (llave compuesta con la casa, NO ACTION para que
  el borrado en cascada de una casa no se trabe). El sitio arma el alt, `og:image:alt` y
  `twitter:image:alt` con el título vigente; `alt` queda como respaldo. Se descartó seguir copiando
  el texto y actualizar las copias al editar: cualquier vía nueva de edición podía olvidarlas (el
  caso del SQL 18).
- **Archivar avances** (borrado lógico, `avances.archivado_at`): solo si no está publicado (CHECK en
  la base); el portal deja de mostrarlo; se restaura. No se borra nada, ni las fotos.
- **Quitar una foto de la ficha:** pantalla nueva sobre `admin_fijar_fotos_publicacion` (ya
  existía); borra solo la copia pública. La foto de la tarjeta no se puede quitar.
- **Modalidades:** `admin_editar_modalidad` (nombre, precio, nota, disponible). Nunca se borran;
  retirarla pide escribir RETIRAR, y la base no deja sin ninguna forma de compra a una casa a la
  venta. El lote y los estacionamientos se editan en la P2.
- **Materiales públicos (temporal hasta la P2):** solo las filas confirmadas (hoy bloque y acero) y
  debajo "El resto de materiales se publica conforme se compra, con su factura."; sin ninguna
  confirmada, la sección no aparece. (Se descartó ocultarla con menos de 3 filas.) Cambio de
  código, no de datos. La ficha premium (apagada) no cambia.
- Todo con `es_admin()`, candados ALTO, el antes y el después en `registro_admin` y `updateTag` en lo
  que toca la ficha.

## 2026-12-17 — La Esparta se vende solo con el lote de 10 × 20; planos de conjunto, frente y planta para obra
Decisión del usuario. La casa de San José Villanueva solo se vende con el lote completo de 10 × 20 m;
la opción de 5 × 20 desaparece (reemplaza el lote de 5 × 20 del 2026-10-29 y la modalidad 1 del
2026-11-12; los datos de venta los cambia el usuario en la base, sin tocar precios).
- **Planos:** el plano del lote de 5 × 20 (v2) pasa al plano de conjunto A-04 rev. 7 (dos niveles:
  cochera a nivel de calle, muro de contención, jardín y casa a +1.50 m, lote libre al lado); la
  planta v5 pasa a la planta para obra A-01-O (sin pila); se agrega el plano del frente A-03-F
  rev. 5 como cuarto plano. La fachada se queda y sigue siendo la imagen al compartir. Los tres
  planos van a 1800 px en la web y en alta resolución solo en PDF; solo la planta va protegida.
- **Textos:** sin patio ni pila; "Sala – comedor – cocina"; techo a un agua, del fondo hacia el
  frente, al jardín; el lavado exterior no se describe (solo está en el plano, preliminar). Sin la
  nota "Plano referencial, no de obra": se queda el aviso común.
- **Ventanas de fachada:** 1.50 × 1.10 m en sala y Dormitorio 1 (planta para obra); la elevación
  publicada todavía dibuja otras medidas y no se cambia por ahora.
- **Ajustes (v2.2.1):** sale la fila "Alero / cumbrera" de la ficha (la altura del techo a un agua no
  está medida). La metadata y schema.org de la portada toman el terreno de las modalidades
  disponibles con la regla de la portada: un solo lote, "en terreno de 200 m²"; varios, "desde".
  El cambio de modalidades lo hace el usuario: Parte A del SQL 20 (renombra la de 10 × 20) y retiro
  de la de 5 × 20 desde `/admin`; la fachada y la nota 9 de la planta para obra llegan corregidas
  en otra ronda.
