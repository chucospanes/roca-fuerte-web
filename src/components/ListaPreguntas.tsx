import { esPendiente } from "@/config/site";
import type { Pregunta } from "@/content/landing";
import { Pendiente } from "./ui";

/** Acordeón de preguntas frecuentes (portada y /construir): `<details>`, sin JavaScript. */
export function ListaPreguntas({ preguntas }: { preguntas: Pregunta[] }) {
  return (
    <div className="divide-y divide-line border-y border-line">
      {preguntas.map((p) => (
        <details key={p.pregunta} className="group py-1">
          <summary className="flex min-h-12 cursor-pointer items-center justify-between gap-4 py-3 font-semibold">
            {p.pregunta}
            <span
              aria-hidden
              className="font-display text-2xl leading-none text-accent transition-transform group-open:rotate-45"
            >
              +
            </span>
          </summary>
          <div className="pb-4 text-ink-muted">
            {esPendiente(p.respuesta) ? <Pendiente texto="Respuesta pendiente" /> : p.respuesta}
          </div>
        </details>
      ))}
    </div>
  );
}
