import Link from "next/link";
import { notFound, redirect } from "next/navigation";
import { Suspense } from "react";
import { AgregarFotos } from "@/components/admin/AgregarFotos";
import { ArchivarAvance } from "@/components/admin/ArchivarAvance";
import { EditarAvance } from "@/components/admin/EditarAvance";
import { FotosFicha } from "@/components/admin/FotosFicha";
import { ErrorCarga, sesionAdmin } from "@/components/admin/Guardias";
import { fecha } from "@/content/portal";
import { leerAvanceAdmin, leerEtapasAdmin, MAX_FOTOS_AVANCE } from "@/lib/admin";
import { carpetaFotos } from "@/lib/portal";

const titulo = "font-display text-xl font-extrabold";

async function Avance({ params }: { params: Promise<{ id: string; avanceId: string }> }) {
  const sesion = await sesionAdmin();
  if (sesion === "error") return <ErrorCarga />;
  if (!sesion) redirect("/admin");

  const { id, avanceId } = await params;
  const [avance, etapas] = await Promise.all([leerAvanceAdmin(id, avanceId), leerEtapasAdmin(id)]);
  if (!avance) notFound();

  const archivado = avance.archivado_at !== null;
  const publicado = avance.publicacion !== null;
  const etapaOrden = etapas.find((e) => e.id === avance.etapa_id)?.orden ?? null;

  return (
    <div className="space-y-10">
      <div>
        <Link href={`/admin/obras/${id}`} className="inline-flex min-h-11 items-center text-sm font-semibold text-terracota">
          ← Volver a la obra
        </Link>
        <h1 className="mt-2 font-display text-2xl leading-tight font-extrabold">{avance.titulo}</h1>
        <p className="mt-1 text-piedra-700">
          {fecha(avance.fecha)}
          {archivado && " · Archivado"}
          {publicado && (avance.publicacion?.visible ? " · En la ficha de la casa" : " · Publicación a medias")}
        </p>
      </div>

      <section>
        <h2 className={titulo}>Editar</h2>
        {archivado ? (
          <p className="mt-2 text-piedra-700">Está archivado: restáuralo para editarlo.</p>
        ) : (
          <div className="mt-4">
            <EditarAvance
              avance={{
                id: avance.id,
                fecha: avance.fecha,
                titulo: avance.titulo,
                descripcion: avance.descripcion,
                video: avance.video_url,
                etapaOrden,
              }}
              etapas={etapas}
              publicado={publicado}
            />
          </div>
        )}
      </section>

      {avance.publicacion?.visible && (
        <section>
          <h2 className={titulo}>Fotos en la ficha</h2>
          <p className="mt-1 mb-4 text-sm text-piedra-600">
            Quitar una foto la saca solo de la ficha pública; sigue en el portal del cliente.
          </p>
          <FotosFicha avanceId={avance.id} fotos={avance.publicacion.publicadas} />
        </section>
      )}

      {!archivado && (
        <section>
          <h2 className={titulo}>Agregar fotos</h2>
          <p className="mt-1 mb-4 text-sm text-piedra-600">
            Ya tiene {avance.fotos.length} {avance.fotos.length === 1 ? "foto" : "fotos"} en el portal. Las nuevas van
            después.
          </p>
          <AgregarFotos
            obraId={id}
            carpeta={`${carpetaFotos(id, avanceId)}/`}
            existentes={avance.fotos}
            maximo={MAX_FOTOS_AVANCE - avance.fotos.length}
          />
        </section>
      )}

      <section>
        <h2 className={titulo}>{archivado ? "Restaurar" : "Archivar"}</h2>
        <div className="mt-2">
          <ArchivarAvance avanceId={avance.id} archivado={archivado} publicado={publicado} />
        </div>
      </section>
    </div>
  );
}

/** Un avance: editarlo, quitar fotos de la ficha, agregar fotos y archivarlo o restaurarlo. */
export default function AdminAvancePage({ params }: PageProps<"/admin/obras/[id]/avances/[avanceId]">) {
  return (
    <Suspense fallback={<p className="text-piedra-600">Cargando…</p>}>
      <Avance params={params} />
    </Suspense>
  );
}
