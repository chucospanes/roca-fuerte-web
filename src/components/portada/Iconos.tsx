/** Iconos de trazo de 3 px (en un lienzo de 48), en el acento. Decorativos: el título dice lo mismo. */
const trazos = {
  /** Varillas verticales con sus estribos: el refuerzo antes del concreto. */
  refuerzo: (
    <>
      <path d="M15 6v36M33 6v36" />
      <path d="M10 13h28M10 24h28M10 35h28" />
    </>
  ),
  /** Cámara: la estructura fotografiada antes de taparla. */
  camara: (
    <>
      <path d="M6 16h9l3-5h12l3 5h9v23H6z" />
      <circle cx="24" cy="27" r="6.5" />
    </>
  ),
  /** Factura con su borde cortado. */
  factura: (
    <>
      <path d="M11 6h26v36l-4.3-3-4.4 3-4.3-3-4.3 3-4.4-3-4.3 3z" />
      <path d="M17 16h14M17 23h14M17 30h8" />
    </>
  ),
  /** Teléfono con el avance marcado: el portal del cliente. */
  portal: (
    <>
      <rect x="13" y="5" width="22" height="38" rx="2" />
      <path d="M18.5 23.5l4 4 7-8M21 37h6" />
    </>
  ),
  /** Pin de ubicación. */
  ubicacion: (
    <>
      <path d="M24 43s-13-12.5-13-23a13 13 0 0 1 26 0c0 10.5-13 23-13 23z" />
      <circle cx="24" cy="20" r="4.5" />
    </>
  ),
  /** Cinta métrica: las medidas del terreno. */
  medidas: (
    <>
      <path d="M5 17h38v14H5z" />
      <path d="M12 17v6M19 17v9M26 17v6M33 17v9M40 17v6" />
    </>
  ),
  /** Gota y rayo: agua y luz. */
  servicios: (
    <>
      <path d="M15 7s-8 9.5-8 15a8 8 0 0 0 16 0c0-5.5-8-15-8-15z" />
      <path d="M34 7l-7 15h8l-6 19 12-21h-8l6-13z" />
    </>
  ),
  /** Casa de una planta. */
  casa: (
    <>
      <path d="M6 22L24 8l18 14" />
      <path d="M10 19v22h28V19" />
      <path d="M20 41V29h8v12" />
    </>
  ),
};

export type Icono = keyof typeof trazos;

export function IconoTrazo({ icono, className = "" }: { icono: Icono; className?: string }) {
  return (
    <svg
      aria-hidden
      viewBox="0 0 48 48"
      fill="none"
      stroke="currentColor"
      strokeWidth="3"
      strokeLinecap="square"
      strokeLinejoin="miter"
      className={className}
    >
      {trazos[icono]}
    </svg>
  );
}
