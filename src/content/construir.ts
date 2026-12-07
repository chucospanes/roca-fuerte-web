/**
 * Textos de /construir (v2.1.0): construir en el terreno del cliente. Tal cual los aprobó el
 * usuario (2026-12-07). Las respuestas de compra desde el exterior, permisos y plazo se reutilizan
 * del FAQ de la portada (una sola fuente); el área sale de `esparta.ts`.
 */
import { site } from "@/config/site";
import { esparta } from "@/content/esparta";
import { respuestaExterior, respuestaPlazo, textoPermisos, type Pregunta } from "@/content/landing";

/** Ficha de la Casa Esparta (la casa de San José Villanueva del catálogo). */
export const FICHA_ESPARTA = "/casas/esparta-san-jose-villanueva";

/** El mismo mensaje en todos los botones de WhatsApp de /construir. */
export const mensajeConstruir =
  "Hola, quiero construir en mi terreno. Les comparto: ubicación, medidas, foto de la escritura, fotos del terreno, si tiene agua y luz, y qué me gustaría construir.";

export const construir = {
  metadata: {
    titulo: `Construimos en tu terreno · ${site.marca}`,
    descripcion:
      "Construcción de casas de calidad comprobable en tu propio terreno. Materiales al costo con factura. Cotización en 48 horas.",
  },

  hero: {
    etiqueta: "Construir en tu terreno",
    titulo: "Construimos en tu terreno.",
    texto:
      "La misma calidad comprobable de nuestras casas, en el lugar que tú elijas. Cotización en 48 horas.",
    whatsapp: "Pedir cotización por WhatsApp",
    verModelo: "Ver la Casa Modelo Esparta",
  },

  necesitamos: {
    titulo: "Qué necesitamos para cotizarte",
    items: [
      { icono: "ubicacion", texto: "Ubicación del terreno (enlace de Google Maps)" },
      { icono: "medidas", texto: "Medidas del terreno" },
      { icono: "factura", texto: "Foto de la escritura" },
      { icono: "camara", texto: "Fotos del terreno y del acceso" },
      { icono: "servicios", texto: "Si tiene agua y luz cerca" },
      { icono: "casa", texto: "Qué quieres construir: la Casa Esparta o tu propia idea" },
    ],
    nota: "Con esos datos completos, te enviamos la cotización en 48 horas.",
  },

  pasos: {
    titulo: "Cómo funciona",
    items: [
      "Nos escribes por WhatsApp con los datos de tu terreno.",
      "Te enviamos la cotización en 48 horas.",
      "Visitamos el terreno para confirmar medidas, acceso y servicios.",
      "Firmamos contrato: 30% al firmar, pagos por etapas según el avance y saldo a la entrega.",
      "Construimos a la vista: sigues el avance con fotos en tu portal de cliente.",
    ],
  },

  modelo: {
    etiqueta: "Modelo base",
    titulo: "Casa Esparta",
    descripcion: `2 dormitorios, 1 baño, sala-comedor-cocina y corredor techado. ${esparta.areas.construidaM2} m² de construcción.`,
    /** El texto exacto de la pregunta frecuente del plazo (portada). */
    plazo: respuestaPlazo,
    otraIdea: "¿Tienes otra idea? También construimos tu diseño.",
    enlace: "Ver la ficha de la Casa Esparta",
    imagen: {
      src: "/hero/ilustracion-hogar.jpg",
      alt: "Ilustración de una casa de una planta con fachada gris y naranja, jardín con flores, grama y un camino de piedra hasta la entrada",
      rotulo: "Ilustración de referencia",
    },
  },

  cobramos: {
    titulo: "Cómo cobramos",
    items: [
      "Materiales al costo, comprobables por factura.",
      "Acabados a tu elección: lo que salga del estándar se cobra a su costo real.",
      "No vendemos materiales: el precio lo pone el mercado.",
    ],
    condiciones: "Condiciones del precio, si va en tu terreno",
  },

  zona: {
    titulo: "¿Dónde construimos?",
    texto:
      "Pregúntanos por tu zona. Te confirmamos si llegamos a tu terreno en el mismo mensaje de la cotización.",
    boton: "Preguntar por mi zona",
  },

  preguntas: [
    {
      pregunta: "¿Cuánto cuesta construir en mi terreno?",
      respuesta:
        "Depende del terreno, del acceso y de los acabados que elijas. Con los datos de tu terreno te enviamos la cotización en 48 horas, con materiales al costo comprobables por factura.",
    },
    {
      pregunta: "¿Construyen en cualquier zona del país?",
      respuesta: "Pregúntanos por tu zona por WhatsApp y te confirmamos si llegamos.",
    },
    {
      pregunta: "¿Puedo cambiar el diseño o los acabados?",
      respuesta:
        "Sí. Partimos de la Casa Esparta o de tu idea; lo que salga del estándar se cobra a su costo real.",
    },
    { pregunta: "¿Cómo pago si vivo fuera del país?", respuesta: respuestaExterior },
    { pregunta: "¿Quién se encarga de los permisos?", respuesta: textoPermisos },
  ] satisfies Pregunta[],
};
