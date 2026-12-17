/**
 * Contenido de la Casa Modelo Esparta.
 *
 * Fuente: planta para obra (lámina A-01-O), plano de conjunto en lote de 10 × 20 m (A-04 rev. 7),
 * plano del frente (A-03-F rev. 5) y fachada con pretil (`assets/plano-casa-esparta-obra.pdf`,
 * `assets/plano-conjunto-esparta-a04-r7.pdf`, `assets/plano-frente-esparta-a03f-r5.pdf`,
 * `assets/fachada-esparta.pdf`) y `docs/CONTEXTO.md`.
 * Las especificaciones de materiales son PENDIENTE hasta que el constructor las confirme.
 */

import { PENDIENTE, type Pendiente } from "@/config/site";

export type Ambiente = {
  nombre: string;
  /** Medidas interiores en metros, ancho × largo. */
  medidas: string;
  areaM2: number;
  notas: string[];
};

export type Material = {
  material: string;
  /** Qué datos debe incluir la especificación cuando se confirme. */
  seEspecifica?: string;
  especificacion: string | Pendiente;
  porQue: string | Pendiente;
  /**
   * Cantidad para la casa completa, con unidad (por ejemplo "1,200 unidades", "35 bolsas").
   * Solo se muestra en el área premium. Sin definir = PENDIENTE.
   */
  cantidad?: string | Pendiente;
};

/** Desglose de qué incluye un precio: líneas de texto, o PENDIENTE. Solo en el área premium. */
export type Desglose = string[] | Pendiente;

export const esparta = {
  nombre: "Casa Modelo Esparta",
  version: "Planta en lote de 10 × 20 m y fachada con pretil",
  /** Lo que va en titulares y resúmenes en vez del área construida (ver DECISIONES.md, 2026-11-12). */
  destacados: {
    plantas: "Una planta",
    /** El lote del modelo (10 × 20 m): desde el 2026-12-17 solo se vende con el lote completo. */
    terreno: "200 m² de terreno",
  },
  resumen: "Casa de una planta en forma de L, 2 dormitorios y 1 baño.",
  dormitorios: 2,
  banos: 1,

  /**
   * Construida: 9.50 × 5.00 m = 47.50 m² (cuerpo de 8.00 × 5.00 + extensión de sala de 1.50 × 2.40
   * + corredor techado de 2.60 × 1.50 = 3.90 m²). El estacionamiento no cuenta. Útil: interior,
   * sin el corredor. El área no es protagonista: solo va en "La casa", la ficha de cada casa, el
   * área premium y el plano (ver DECISIONES.md, 2026-11-12). En titulares, el lote y "una planta".
   */
  areas: {
    construidaM2: 47.5,
    utilM2: 38.07,
    corredorTechadoM2: 3.9,
  },

  volumetria: {
    cuerpoPrincipal: "8.00 × 5.00 m",
    extensionSala: "1.50 × 2.40 m",
  },

  muros: {
    sistema: "Bloque de concreto",
    exterioresM: 0.15,
    interioresM: 0.1,
  },

  /**
   * Lote de la casa, del frente (calle) al fondo, según el plano de conjunto A-04 rev. 7: dos
   * niveles, cochera a nivel de calle y jardín y casa a +1.50 m. Las franjas suman 20.00 m. Desde
   * el 2026-12-17 la casa solo se vende con el lote completo de 10 × 20 m (ver DECISIONES.md).
   */
  lote: {
    frenteM: 10,
    fondoM: 20,
    franjas: [
      { nombre: "Cochera a nivel de calle", fondoM: 5 },
      { nombre: "Muro de contención", fondoM: 0.25 },
      { nombre: "Jardín (+1.50 m)", fondoM: 5.25 },
      { nombre: "Casa", fondoM: 9.5 },
    ],
    /** Va fuera de las franjas: la casa ocupa 5 m del frente de 10 m. */
    loteLibre: "Al lado de la casa: 5.00 m de lote libre para jardín o ampliación.",
  },

  /** Sin retiro lateral: los terrenos vecinos son de terceros (ver DECISIONES.md). */
  implantacion: "Entre colindancias: los muros laterales no tienen ventanas ni aleros.",

  techo: {
    /** Sin porcentaje de pendiente en el sitio (decisión del 2026-11-04). */
    cubierta: "Techo de lámina a un agua",
    cumbrera: "Paralela a la fachada",
    /** Plano de conjunto A-04 rev. 7 (decisión del 2026-12-17). */
    desague: "Techo a un agua: el agua cae del fondo hacia el frente, al jardín.",
    /** Alturas sobre el nivel de piso terminado. */
    aleroM: 2.6,
    cumbreraM: 3.31,
  },

  /** Pretil de la fachada: sube el muro del frente y oculta el techo desde la calle. */
  pretil: {
    altoM: 0.6,
    /** Altura total del muro de fachada con el pretil, sobre el nivel de piso terminado. */
    hastaM: 3.2,
  },

  /** Acabados de la fachada, según la elevación, en minúscula para ir dentro de una frase. */
  acabadosFachada: [
    "sala repellada y pintada en terracota",
    "corredor repellado y pintado en gris cálido",
    "marcos claros en las ventanas",
    "columna oscura con lámpara",
    "jardinera baja de bloque",
  ],

  /** Techado: cuenta en el área construida, no en la útil. La columna aún no tiene diseño estructural. */
  corredor: {
    /** 2.60 × 1.50 m = 3.90 m², dentro del área construida (plano v5). */
    frenteM: 2.6,
    fondoM: 1.5,
    descripcion: "Corredor techado frente al Dormitorio 1, con columna en la esquina.",
  },

  ambientes: [
    {
      nombre: "Dormitorio 1",
      medidas: "3.00 × 2.50 m",
      areaM2: 7.5,
      notas: ["Espacio para ropero."],
    },
    {
      nombre: "Dormitorio 2",
      medidas: "3.00 × 2.50 m",
      areaM2: 7.5,
      notas: ["Espacio para ropero."],
    },
    {
      nombre: "Baño",
      medidas: "1.50 × 2.50 m",
      areaM2: 3.75,
      notas: ["Con ducha, sin tina.", "Extractor y lámina traslúcida en el techo."],
    },
    {
      nombre: "Sala – comedor – cocina",
      medidas: "9.20 × 2.10 m",
      areaM2: 19.32,
      notas: [
        "Espacio abierto, con lámina traslúcida sobre el comedor.",
        "Cocina en L: fregadero en el muro del fondo; estufa y refrigeradora en el muro lateral.",
      ],
    },
  ] satisfies Ambiente[],

  /** Lo que el modelo económico no incluye. */
  noIncluye: ["Tina", "Jacuzzi", "Lavadora", "Secadora"],

  /**
   * Los tres planos van en la web a resolución media (1800 px de ancho, reducidos de los PNG
   * originales sin recortar ni cambiar colores); la alta resolución es solo el PDF de `assets/`.
   * La planta de la casa va además protegida (decisión del 2026-11-01).
   */
  planoCasa: {
    /** Planta para obra, lámina A-01-O (del PNG de 4000 × 3280). */
    src: "/plano-casa-esparta-obra-1800.png",
    alt: "Planta de la Casa Modelo Esparta: 2 dormitorios, baño y sala-comedor-cocina",
    ancho: 1800,
    alto: 1476,
    protegida: true,
    texto: "Planta de la casa — distribución y medidas",
  },

  /** Plano de conjunto en el lote de 10 × 20 m, lámina A-04 rev. 7 (del PNG de 4200 × 4160). */
  plano: {
    src: "/plano-conjunto-esparta-a04-r7-1800.png",
    alt: "Plano de conjunto de la Casa Modelo Esparta en lote de 10 × 20 m: cochera a nivel de calle, muro de contención, jardín y casa en el nivel alto",
    ancho: 1800,
    alto: 1783,
    texto: "Lote de 10 × 20 m en dos niveles: cochera a nivel de calle; jardín y casa a +1.50 m.",
  },

  /** Plano del frente del lote, lámina A-03-F rev. 5 (del PNG de 4320 × 3232). */
  planoFrente: {
    src: "/plano-frente-esparta-a03f-r5-1800.png",
    alt: "Plano del frente de la Casa Modelo Esparta: tres columnas, portón corredizo de 2 hojas y puerta peatonal",
    ancho: 1800,
    alto: 1347,
    texto: "Frente: portón corredizo de 7.85 m en riel superior y puerta peatonal entre columnas.",
  },

  fachada: {
    src: "/fachada-esparta-v2.png",
    alt: "Fachada principal de la Casa Modelo Esparta: pretil de 0.60 m que oculta el techo, sala repellada en terracota con ventana y jardinera, y corredor repellado en gris cálido con la ventana del Dormitorio 1 y la columna oscura, entre muros de colindancia.",
    ancho: 3560,
    alto: 2240,
    texto: "Fachada principal — vista desde la calle",
  },

  /**
   * Qué incluye el precio de una casa a pedido, partida por partida. Solo en el área
   * premium. Lo que incluye cada casa a la venta vive en `casas_venta` (catálogo).
   */
  desglosePrecio: {
    construirAPedido: PENDIENTE as Desglose,
  },

  avisoPlanos:
    "Planos y fachada referenciales. Requieren firma de arquitecto o ingeniero antes de construir.",

  materiales: [
    {
      material: "Bloque de concreto",
      especificacion:
        "Bloque estructural bajo norma ASTM C90, de 15 cm en muros exteriores y 10 cm en interiores",
      porQue: PENDIENTE,
    },
    { material: "Cemento", especificacion: PENDIENTE, porQue: PENDIENTE },
    {
      material: "Concreto",
      seEspecifica: "Resistencia f'c y proporción de mezcla.",
      especificacion: PENDIENTE,
      porQue: PENDIENTE,
    },
    {
      material: "Agregados",
      seEspecifica: "Arena y grava.",
      especificacion: PENDIENTE,
      porQue: PENDIENTE,
    },
    {
      material: "Acero de refuerzo",
      especificacion: "Varilla corrugada grado 40, bajo norma ASTM A615",
      porQue: PENDIENTE,
    },
    {
      material: "Estructura de techo",
      seEspecifica: "Polines: calibre y separación.",
      especificacion: PENDIENTE,
      porQue: PENDIENTE,
    },
    {
      material: "Cubierta de techo",
      seEspecifica: "Lámina: tipo y calibre; pendiente mínima según el fabricante.",
      especificacion: PENDIENTE,
      porQue: PENDIENTE,
    },
    { material: "Piso", especificacion: PENDIENTE, porQue: PENDIENTE },
    { material: "Puertas y ventanas", especificacion: PENDIENTE, porQue: PENDIENTE },
    { material: "Instalación eléctrica", especificacion: PENDIENTE, porQue: PENDIENTE },
    { material: "Tubería y accesorios hidráulicos", especificacion: PENDIENTE, porQue: PENDIENTE },
    { material: "Pintura", especificacion: PENDIENTE, porQue: PENDIENTE },
  ] satisfies Material[],
};
