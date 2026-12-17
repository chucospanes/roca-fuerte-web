# Contexto del negocio

> Información estable. Cambia solo cuando cambia el negocio.

## Quién y qué
- Constructor en El Salvador lanzando su constructora (marca de trabajo: **Roca Fuerte**).
- Está construyendo su primera casa: la **Casa Modelo Esparta**.
- Documentará cada etapa de la obra en redes sociales mostrando con total transparencia
  los materiales y la calidad.

## Qué vende el portal
1. **Esta casa** (la Esparta en construcción, con terreno).
2. **Casas a pedido** (desde 2026-11-03): toda casa Esparta que se vende antes de construirse,
   en terreno nuestro o del cliente, en El Salvador. Las casas del catálogo (`/casas`) son
   casas nuestras con el modelo estándar.
3. **Construcción para inversionistas** (desde v1.0.0): el inversionista aporta terreno y
   capital para SU proyecto de vivienda (venta o renta); Roca Fuerte construye el modelo
   Esparta, varias unidades o adaptaciones del modelo, tramita permisos y segregación ante
   OPAMSS y CNR y subcontrata los servicios que requieren licencia. Es un servicio de
   construcción, **no una oferta de inversión**: nunca prometer rendimientos ni plusvalía.

## Portal privado de clientes (encendido desde el 2026-10-31)
Compradores, clientes de "construir en tu terreno" e inversionistas entran a `/portal` con
un código por correo (cuentas creadas por el constructor, sin autoregistro) y ven solo sus
obras: etapas, avances con fotos (y video cuando lo hay), materiales, documentos y facturas.

## Público objetivo
- Familias que buscan vivienda económica pero bien construida (primera vivienda).
- Salvadoreños en el exterior que quieren construir en El Salvador y temen que el
  contratista los engañe. La transparencia resuelve justo ese miedo.
- Inversionistas que construyen vivienda para vender o rentar y necesitan una constructora
  que muestre cada etapa.
- Se buscan **pocos clientes, pero calificados**.

## Tono
Honesto, directo, sin exageraciones de marketing. Español salvadoreño neutro.
El tráfico llega casi todo desde el celular (TikTok, Instagram, Facebook, YouTube).

## Casa Modelo Esparta (datos de la planta para obra, el plano de conjunto y el frente)
- **Lote: 10.00 × 20.00 m, en dos niveles** (plano de conjunto A-04 rev. 7, preliminar). Desde
  el 2026-12-17 la casa de San José Villanueva **solo se vende con el lote completo de
  10 × 20 m**; la opción con lote de 5 × 20 m desaparece (los datos de venta viven en la base,
  `casas_venta_modalidades`, y los cambia el usuario). De la calle al fondo: cochera de 5.00 m a
  nivel de calle (2 vehículos), muro de contención de 0.25 m (1.50 m de alto), jardín de 5.25 m
  y casa de 9.50 m pegada al fondo, los dos en el nivel alto (+1.50 m; piso de la casa +1.62).
  Escalera de 9 contrahuellas frente a la puerta peatonal. La casa ocupa 5 m del frente; al lado
  quedan 5.00 m de lote libre para jardín o ampliación. Retiros por confirmar con OPAMSS o la
  alcaldía.
- **Frente sin muro** (plano del frente A-03-F rev. 5, preliminar): 3 columnas de 0.30 m,
  portón corredizo de 7.85 m (2 hojas de 4.00 m) en riel superior y puerta peatonal de 0.95 m
  entre las columnas 2 y 3.
- Una planta en forma de L. Bloque de concreto: muros exteriores 0.15 m, interiores 0.10 m.
- Cuerpo principal 8.00 × 5.00 m + extensión de sala de 1.50 × 2.40 m.
- **Casa entre colindancias, sin retiro lateral:** los muros laterales no tienen ventanas
  ni aleros.
- **Techo a un agua:** el agua cae del fondo hacia el frente, al jardín (plano de conjunto
  A-04 rev. 7; pendiente según obra). Ojo: la planta para obra (A-01-O, nota 9) y la fachada
  publicada todavía dicen "a dos aguas" con cumbrera; el alero (2.60 m) y la cumbrera (3.31 m)
  son de ese techo y están por actualizar.
- **Fachada con pretil de 0.60 m** (el muro del frente llega a 3.20 m), que oculta el techo
  desde la acera. Acabados: paredes repelladas y pintadas, terracota en la sala y gris cálido en
  el corredor (**sin bloque visto**), pretil sobre el corredor en tono claro, marcos claros en
  las ventanas, columna oscura con lámpara, número de casa grande y jardinera baja de bloque.
  **Ventanas de fachada: 1.50 × 1.10 m en la sala y el Dormitorio 1**, antepecho 1.00 m, dintel
  a 2.10 m (fuente: planta para obra A-01-O). La elevación publicada
  (`fachada-esparta-v2.png`) todavía dibuja sala 0.80 × 1.10 y Dormitorio 1 1.20 × 1.10.
- 2 dormitorios de 3.00 × 2.50 m (7.50 m² c/u), con espacio para ropero.
- 1 baño de 1.50 × 2.50 m (3.75 m²) con ducha, sin tina; extractor y lámina traslúcida
  en el techo.
- Sala – comedor – cocina abierta de 9.20 × 2.10 m (19.32 m²), con lámina traslúcida sobre el
  comedor. Cocina en L: fregadero en el muro del fondo; estufa y refrigeradora en el muro
  lateral. Sin pila dentro de la casa (el lavado exterior solo aparece en el plano de conjunto,
  que es preliminar: no se publica como texto).
- Corredor techado de 2.60 × 1.50 m (3.90 m²) frente al Dormitorio 1, con columna en la
  esquina. La puerta principal da a este corredor, en el costado de la sala (no se ve de
  frente). Por estar techado, **cuenta en el área construida** (no en la útil).
- **Área construida: 47.50 m² (9.50 × 5.00 m, con el corredor techado). Área útil interior:
  38.07 m² (sin el corredor).** La cochera no cuenta como área construida. (Hasta el
  2026-11-12 se publicaba 43.60 m², sin el corredor.) **El área no es protagonista:** solo va en
  "La casa", la ficha de cada casa, el área premium y el plano; en titulares y tarjetas va
  "Una planta" y el terreno.
- Modelo económico: sin tina, jacuzzi, lavadora ni secadora.
- Planos (2026-12-17): planta para obra A-01-O (`assets/plano-casa-esparta-obra.pdf`), plano de
  conjunto A-04 rev. 7 (`assets/plano-conjunto-esparta-a04-r7.pdf`) y plano del frente A-03-F
  rev. 5 (`assets/plano-frente-esparta-a03f-r5.pdf`). En la web, copias de 1800 px generadas de
  los PNG originales (`public/plano-casa-esparta-obra-1800.png`, protegida;
  `public/plano-conjunto-esparta-a04-r7-1800.png` y `public/plano-frente-esparta-a03f-r5-1800.png`);
  la alta resolución es solo el PDF de la ficha premium. Fachada: `assets/fachada-esparta.pdf`
  (PNG en `public/fachada-esparta-v2.png`; la imagen al compartir es un recorte,
  `assets/og-fachada-v2.png`). Todos son referenciales; requieren firma de arquitecto o
  ingeniero antes de construir. Si cambian, usar un nombre de archivo nuevo (la caché de
  `next/image` va por URL).

## Pendientes del negocio (no inventar)
- Búsqueda de marca "Roca Fuerte" en el CNR (clases 36, 37 y 19). Existe la sociedad
  ROCA FUERTE 5 DESIGN & CONSTRUCTION, S.A. de C.V. (mismo giro).
- Precio "desde" de construir en tu terreno, y precio de cada casa a la venta (catálogo).
- Especificaciones de materiales (las marcas no se publican; solo en el portal de cada obra).
- Número de WhatsApp Business.
- Fotos y videos de la obra.
