"use client";

import { useRouter } from "next/navigation";
import { useState } from "react";
import { editarModalidad } from "@/app/admin/acciones";
import * as e from "@/components/premium/estilos";
import { precioUSD } from "@/config/site";
import type { ModalidadAdmin } from "@/lib/admin";
import { CONFIRMACION_RETIRAR, esquemaEditarModalidad } from "@/lib/validacion";

const metros = (n: number) => String(Number(n.toFixed(2)));

/**
 * Una modalidad de venta (017): nombre del plan, precio, nota y disponible. Nunca se borra; al
 * dejarla no disponible (retirarla) hay que escribir RETIRAR. El lote y los estacionamientos se
 * ven pero no se editan aquí (P2).
 */
export function EditarModalidad({ modalidad }: { modalidad: ModalidadAdmin }) {
  const router = useRouter();
  const [nombre, setNombre] = useState(modalidad.nombre);
  const [precio, setPrecio] = useState(modalidad.precio_usd === null ? "" : String(modalidad.precio_usd));
  const [nota, setNota] = useState(modalidad.nota ?? "");
  const [disponible, setDisponible] = useState(modalidad.disponible);
  const [confirmacion, setConfirmacion] = useState("");
  const [guardando, setGuardando] = useState(false);
  const [resultado, setResultado] = useState<{ ok: boolean; texto: string } | null>(null);

  const retirando = modalidad.disponible && !disponible;
  const ids = (campo: string) => `modalidad-${modalidad.id}-${campo}`;

  async function guardar(ev: React.FormEvent) {
    ev.preventDefault();
    setResultado(null);
    const limpio = precio.replace(/[$,\s]/g, "");
    const entrada = {
      modalidadId: modalidad.id,
      nombre,
      precio: limpio === "" ? null : Number(limpio),
      nota,
      disponible,
      confirmacion: retirando ? confirmacion : undefined,
    };
    const local = esquemaEditarModalidad.safeParse(entrada);
    if (!local.success) {
      setResultado({ ok: false, texto: local.error.issues[0]?.message ?? "Revisa los datos." });
      return;
    }
    if (retirando && confirmacion.trim() !== CONFIRMACION_RETIRAR) {
      setResultado({ ok: false, texto: `Para retirarla, escribe ${CONFIRMACION_RETIRAR} en la confirmación.` });
      return;
    }
    setGuardando(true);
    const r = await editarModalidad(local.data).catch(() => null);
    setGuardando(false);
    if (!r) setResultado({ ok: false, texto: "No se pudo guardar. Revisa la conexión y vuelve a intentarlo." });
    else if (!r.ok) setResultado({ ok: false, texto: r.mensaje });
    else {
      setResultado({
        ok: true,
        texto: r.datos.cambio ? "Guardado. La ficha y el catálogo se actualizan en la próxima visita." : "No había cambios que guardar.",
      });
      setConfirmacion("");
      router.refresh();
    }
  }

  return (
    <form
      onSubmit={guardar}
      noValidate
      className={`space-y-4 rounded-lg border-2 p-5 ${modalidad.disponible ? "border-piedra-900 bg-blanco" : "border-dashed border-piedra-300 bg-piedra-50"}`}
    >
      <p className="text-sm text-piedra-700">
        Lote {metros(modalidad.lote_frente_m)} × {metros(modalidad.lote_fondo_m)} m
        {modalidad.estacionamientos !== null &&
          ` · ${modalidad.estacionamientos} ${modalidad.estacionamientos === 1 ? "estacionamiento" : "estacionamientos"}`}
        {!modalidad.disponible && <strong className="text-piedra-800"> · Retirada (no se ve en el sitio)</strong>}
      </p>
      <div>
        <label htmlFor={ids("nombre")} className={e.etiqueta}>
          Nombre del plan
        </label>
        <input
          id={ids("nombre")}
          value={nombre}
          maxLength={80}
          disabled={guardando}
          onChange={(ev) => setNombre(ev.target.value)}
          className={e.campo}
        />
      </div>
      <div>
        <label htmlFor={ids("precio")} className={e.etiqueta}>
          Precio en dólares <span className="font-normal text-piedra-600">(vacío: «Consultar»)</span>
        </label>
        <input
          id={ids("precio")}
          inputMode="numeric"
          value={precio}
          disabled={guardando}
          onChange={(ev) => setPrecio(ev.target.value)}
          placeholder="69000"
          className={e.campo}
        />
        {precio.trim() !== "" && Number.isFinite(Number(precio.replace(/[$,\s]/g, ""))) && (
          <p className="mt-1 text-sm text-piedra-600">Se verá: {precioUSD(Number(precio.replace(/[$,\s]/g, "")))}</p>
        )}
      </div>
      <div>
        <label htmlFor={ids("nota")} className={e.etiqueta}>
          Nota <span className="font-normal text-piedra-600">(opcional)</span>
        </label>
        <input
          id={ids("nota")}
          value={nota}
          maxLength={200}
          disabled={guardando}
          onChange={(ev) => setNota(ev.target.value)}
          className={e.campo}
        />
      </div>
      <label className="flex min-h-12 items-start gap-3 rounded-md border border-piedra-300 bg-blanco p-3">
        <input
          type="checkbox"
          checked={disponible}
          disabled={guardando}
          onChange={(ev) => setDisponible(ev.target.checked)}
          className="mt-1 size-5 accent-terracota"
        />
        <span>
          <span className="font-semibold">Disponible</span>
          <span className="block text-sm text-piedra-600">
            Sin marcar, la forma de compra deja de verse en el sitio. No se borra: se puede volver a marcar.
          </span>
        </span>
      </label>
      {retirando && (
        <div className="rounded-md border border-terracota bg-terracota-claro p-3">
          <label htmlFor={ids("confirmacion")} className={e.etiqueta}>
            Para retirarla, escribe {CONFIRMACION_RETIRAR}
          </label>
          <input
            id={ids("confirmacion")}
            value={confirmacion}
            autoComplete="off"
            disabled={guardando}
            onChange={(ev) => setConfirmacion(ev.target.value)}
            className={e.campo}
          />
        </div>
      )}
      <button type="submit" disabled={guardando} className={`${e.botonPrimario} w-full sm:w-auto`}>
        {guardando ? "Guardando…" : "Guardar"}
      </button>
      {resultado && (
        <p role={resultado.ok ? "status" : "alert"} className={resultado.ok ? "font-semibold text-piedra-800" : e.error}>
          {resultado.texto}
        </p>
      )}
    </form>
  );
}
