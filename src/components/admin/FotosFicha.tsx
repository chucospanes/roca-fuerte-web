"use client";

import Image from "next/image";
import { useRouter } from "next/navigation";
import { useState } from "react";
import { quitarFotoFicha } from "@/app/admin/acciones";
import * as e from "@/components/premium/estilos";
import type { FotoPublicada } from "@/lib/admin";

/**
 * Fotos de un avance publicado en la ficha, cada una con "Quitar de la ficha" (con confirmación).
 * Quita solo la copia pública: la foto sigue en el portal. La foto de la tarjeta no se puede
 * quitar (la base tampoco lo deja): primero hay que elegir otra.
 */
export function FotosFicha({ avanceId, fotos }: { avanceId: string; fotos: FotoPublicada[] }) {
  const router = useRouter();
  const [confirmar, setConfirmar] = useState<string | null>(null);
  const [trabajando, setTrabajando] = useState<string | null>(null);
  const [resultado, setResultado] = useState<{ ok: boolean; texto: string } | null>(null);

  async function quitar(nombre: string) {
    setConfirmar(null);
    setResultado(null);
    setTrabajando(nombre);
    const r = await quitarFotoFicha({ avanceId, foto: nombre }).catch(() => null);
    setTrabajando(null);
    setResultado(
      !r
        ? { ok: false, texto: "No se pudo quitar. Revisa la conexión y vuelve a intentarlo." }
        : !r.ok
          ? { ok: false, texto: r.mensaje }
          : r.datos.copiaBorrada
            ? { ok: true, texto: `Listo: la foto ${nombre} ya no está en la ficha. Sigue en el portal.` }
            : {
                ok: false,
                texto: `La foto ${nombre} ya no se ve en la ficha, pero su copia quedó en Storage → casas; bórrala desde el panel de Supabase.`,
              },
    );
    router.refresh();
  }

  if (fotos.length === 0) return <p className="text-piedra-700">Este avance no tiene fotos en la ficha.</p>;
  return (
    <div>
      <ul className="grid grid-cols-2 gap-3 sm:grid-cols-3">
        {fotos.map((f) => (
          <li key={f.nombre}>
            <div className="relative aspect-[4/3] overflow-hidden rounded-md bg-piedra-100">
              <Image
                src={f.url}
                alt={`Foto ${f.nombre} del avance en la ficha`}
                fill
                sizes="(min-width: 640px) 200px, 45vw"
                className="object-cover"
              />
            </div>
            {f.esPortada ? (
              <p className="min-h-11 py-2 text-sm font-semibold text-piedra-800">
                Foto de la tarjeta: no se puede quitar
              </p>
            ) : confirmar === f.nombre ? (
              <div className="mt-1 space-y-1">
                <p className="text-sm font-semibold">¿Quitar {f.nombre} de la ficha?</p>
                <button type="button" onClick={() => quitar(f.nombre)} className={`${e.botonPrimario} w-full`}>
                  Sí, quitar
                </button>
                <button type="button" onClick={() => setConfirmar(null)} className={`min-h-11 w-full ${e.botonTexto}`}>
                  Cancelar
                </button>
              </div>
            ) : (
              <button
                type="button"
                disabled={trabajando !== null}
                onClick={() => setConfirmar(f.nombre)}
                className="inline-flex min-h-11 items-center text-sm font-semibold text-terracota disabled:opacity-60"
              >
                {trabajando === f.nombre ? "Quitando…" : "Quitar de la ficha"}
              </button>
            )}
          </li>
        ))}
      </ul>
      {resultado && (
        <p
          role={resultado.ok ? "status" : "alert"}
          className={`mt-3 text-sm font-semibold ${resultado.ok ? "text-piedra-800" : "text-terracota-oscuro"}`}
        >
          {resultado.texto}
        </p>
      )}
    </div>
  );
}
