"use client";

import { useRouter } from "next/navigation";
import { useState } from "react";
import { editarAvance } from "@/app/admin/acciones";
import * as e from "@/components/premium/estilos";
import { esquemaEditarAvance } from "@/lib/validacion";

type Etapa = { orden: number; nombre: string };

/**
 * Editar un avance ya creado (017): fecha, etapa, título, descripción y video. Si está publicado
 * en la ficha, la base cambia también la copia pública en la misma transacción, y la foto de la
 * tarjeta toma el título nuevo sola (el sitio la arma con el título vigente).
 */
export function EditarAvance({
  avance,
  etapas,
  publicado,
}: {
  avance: {
    id: string;
    fecha: string;
    titulo: string;
    descripcion: string | null;
    video: string | null;
    etapaOrden: number | null;
  };
  etapas: Etapa[];
  /** Si está en la ficha de la casa: se avisa que el cambio también se ve ahí. */
  publicado: boolean;
}) {
  const router = useRouter();
  const [etapa, setEtapa] = useState(avance.etapaOrden === null ? "" : String(avance.etapaOrden));
  const [fecha, setFecha] = useState(avance.fecha);
  const [titulo, setTitulo] = useState(avance.titulo);
  const [descripcion, setDescripcion] = useState(avance.descripcion ?? "");
  const [video, setVideo] = useState(avance.video ?? "");
  const [guardando, setGuardando] = useState(false);
  const [resultado, setResultado] = useState<{ ok: boolean; texto: string } | null>(null);

  async function guardar(ev: React.FormEvent) {
    ev.preventDefault();
    setResultado(null);
    const entrada = {
      avanceId: avance.id,
      etapaOrden: etapa === "" ? null : Number(etapa),
      fecha,
      titulo,
      descripcion: descripcion.trim() === "" ? null : descripcion,
      video: video.trim() === "" ? null : video.trim(),
    };
    const local = esquemaEditarAvance.safeParse(entrada);
    if (!local.success) {
      setResultado({ ok: false, texto: local.error.issues[0]?.message ?? "Revisa los datos." });
      return;
    }
    setGuardando(true);
    const r = await editarAvance(local.data).catch(() => null);
    setGuardando(false);
    if (!r) {
      setResultado({ ok: false, texto: "No se pudo guardar. Revisa la conexión y vuelve a intentarlo." });
    } else if (!r.ok) {
      setResultado({ ok: false, texto: r.mensaje });
    } else if (!r.datos.cambio) {
      setResultado({ ok: true, texto: "No había cambios que guardar." });
    } else {
      setResultado({
        ok: true,
        texto: r.datos.publicado ? "Guardado en el portal y en la ficha de la casa." : "Guardado en el portal.",
      });
      router.refresh();
    }
  }

  return (
    <form onSubmit={guardar} className="space-y-5" noValidate>
      {publicado && (
        <p className="rounded-md border border-piedra-300 bg-piedra-50 p-3 text-sm text-piedra-800">
          Está publicado en la ficha: lo que cambies aquí también cambia en la ficha de la casa (y en el texto
          de la foto de la tarjeta, si sale de este avance).
        </p>
      )}
      <div className="grid gap-5 sm:grid-cols-2">
        <div>
          <label htmlFor="editar-fecha" className={e.etiqueta}>
            Fecha
          </label>
          <input
            id="editar-fecha"
            type="date"
            value={fecha}
            disabled={guardando}
            onChange={(ev) => setFecha(ev.target.value)}
            className={e.campo}
          />
        </div>
        <div>
          <label htmlFor="editar-etapa" className={e.etiqueta}>
            Etapa
          </label>
          <select
            id="editar-etapa"
            value={etapa}
            disabled={guardando}
            onChange={(ev) => setEtapa(ev.target.value)}
            className={e.campo}
          >
            <option value="">Sin etapa</option>
            {etapas.map((et) => (
              <option key={et.orden} value={et.orden}>
                {et.orden}. {et.nombre}
              </option>
            ))}
          </select>
        </div>
      </div>
      <div>
        <label htmlFor="editar-titulo" className={e.etiqueta}>
          Título
        </label>
        <input
          id="editar-titulo"
          value={titulo}
          maxLength={160}
          disabled={guardando}
          onChange={(ev) => setTitulo(ev.target.value)}
          className={e.campo}
        />
      </div>
      <div>
        <label htmlFor="editar-descripcion" className={e.etiqueta}>
          Descripción <span className="font-normal text-piedra-600">(opcional)</span>
        </label>
        <textarea
          id="editar-descripcion"
          value={descripcion}
          maxLength={4000}
          rows={4}
          disabled={guardando}
          onChange={(ev) => setDescripcion(ev.target.value)}
          className={e.campo}
        />
      </div>
      <div>
        <label htmlFor="editar-video" className={e.etiqueta}>
          Video <span className="font-normal text-piedra-600">(opcional)</span>
        </label>
        <input
          id="editar-video"
          type="url"
          inputMode="url"
          value={video}
          disabled={guardando}
          onChange={(ev) => setVideo(ev.target.value)}
          placeholder="https://youtube.com/shorts/…"
          className={e.campo}
        />
        <p className="mt-1 text-sm text-piedra-600">YouTube o Vimeo.</p>
      </div>
      <button type="submit" disabled={guardando} className={`${e.botonPrimario} w-full sm:w-auto`}>
        {guardando ? "Guardando…" : "Guardar cambios"}
      </button>
      {resultado && (
        <p role={resultado.ok ? "status" : "alert"} className={resultado.ok ? "font-semibold text-piedra-800" : e.error}>
          {resultado.texto}
        </p>
      )}
    </form>
  );
}
