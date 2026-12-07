"use client";

import { useRouter } from "next/navigation";
import { useState } from "react";
import { archivarAvance, restaurarAvance } from "@/app/admin/acciones";
import * as e from "@/components/premium/estilos";

/**
 * Archivar (borrado lógico) o restaurar un avance (017). Archivado, el cliente deja de verlo en
 * su portal; no se borra nada (ni el avance ni sus fotos) y se puede restaurar. Un avance
 * publicado en la ficha no se archiva: primero se quita de la ficha.
 */
export function ArchivarAvance({
  avanceId,
  archivado,
  publicado,
}: {
  avanceId: string;
  archivado: boolean;
  publicado: boolean;
}) {
  const router = useRouter();
  const [confirmar, setConfirmar] = useState(false);
  const [trabajando, setTrabajando] = useState(false);
  const [error, setError] = useState<string | null>(null);

  async function aplicar() {
    setConfirmar(false);
    setError(null);
    setTrabajando(true);
    const r = await (archivado ? restaurarAvance(avanceId) : archivarAvance(avanceId)).catch(() => null);
    setTrabajando(false);
    if (!r) setError("No se pudo guardar. Revisa la conexión y vuelve a intentarlo.");
    else if (!r.ok) setError(r.mensaje);
    router.refresh();
  }

  if (!archivado && publicado) {
    return (
      <p className="text-sm text-piedra-700">
        Está publicado en la ficha: para archivarlo, primero quítalo de la ficha desde la página de la obra.
      </p>
    );
  }

  return (
    <div>
      <p className="text-sm text-piedra-700">
        {archivado
          ? "Archivado: el cliente no lo ve en su portal. Nada se borró; al restaurarlo vuelve a verse."
          : "Archivar lo oculta del portal del cliente. No se borra nada (ni el avance ni sus fotos) y se puede restaurar."}
      </p>
      {confirmar ? (
        <div className="mt-2 rounded-md border border-piedra-300 bg-piedra-50 p-3">
          <p className="text-sm font-semibold">
            {archivado ? "¿Restaurar el avance? El cliente lo vuelve a ver." : "¿Archivar el avance? El cliente deja de verlo."}
          </p>
          <div className="mt-3 flex flex-col gap-2 sm:flex-row">
            <button type="button" onClick={aplicar} className={e.botonPrimario}>
              Sí, {archivado ? "restaurar" : "archivar"}
            </button>
            <button type="button" onClick={() => setConfirmar(false)} className={`min-h-12 ${e.botonTexto}`}>
              Cancelar
            </button>
          </div>
        </div>
      ) : (
        <button
          type="button"
          disabled={trabajando}
          onClick={() => setConfirmar(true)}
          className="mt-1 inline-flex min-h-11 items-center font-semibold text-terracota disabled:opacity-60"
        >
          {trabajando ? "Guardando…" : archivado ? "Restaurar avance" : "Archivar avance"}
        </button>
      )}
      {error && (
        <p role="alert" className={e.error}>
          {error}
        </p>
      )}
    </div>
  );
}
