import Link from "next/link";
import { notFound, redirect } from "next/navigation";
import { Suspense } from "react";
import { EditarModalidad } from "@/components/admin/EditarModalidad";
import { ErrorCarga, sesionAdmin } from "@/components/admin/Guardias";
import { nombresEstado } from "@/content/casas";
import { leerCasaAdmin } from "@/lib/admin";
import { esquemaIdPortal } from "@/lib/validacion";

async function Casa({ params }: { params: Promise<{ id: string }> }) {
  const sesion = await sesionAdmin();
  if (sesion === "error") return <ErrorCarga />;
  if (!sesion) redirect("/admin");

  const { id } = await params;
  if (!esquemaIdPortal.safeParse(id).success) notFound();
  const casa = await leerCasaAdmin(id);
  if (!casa) notFound();

  return (
    <div className="space-y-6">
      <div>
        <Link href="/admin" className="inline-flex min-h-11 items-center text-sm font-semibold text-terracota">
          ← Inicio
        </Link>
        <h1 className="mt-2 font-display text-2xl leading-tight font-extrabold">{casa.nombre}</h1>
        <p className="mt-1 text-piedra-700">
          {nombresEstado[casa.estado]}
          {!casa.publicada && " · Oculta (no se ve en el sitio)"}
        </p>
      </div>
      <section>
        <h2 className="font-display text-xl font-extrabold">Formas de compra</h2>
        <p className="mt-1 mb-4 text-sm text-piedra-600">
          Nombre, precio, nota y disponibilidad de cada una. Se ven en la portada, el catálogo y la ficha.
          No se borran: para que una deje de verse, desmárcala como disponible.
        </p>
        {casa.modalidades.length === 0 ? (
          <p className="text-piedra-700">Esta casa no tiene formas de compra cargadas.</p>
        ) : (
          <ul className="space-y-4">
            {casa.modalidades.map((m) => (
              <li key={m.id}>
                <EditarModalidad modalidad={m} />
              </li>
            ))}
          </ul>
        )}
      </section>
    </div>
  );
}

/** Una casa del catálogo: sus formas de compra (modalidades), editables. */
export default function AdminCasaPage({ params }: PageProps<"/admin/casas/[id]">) {
  return (
    <Suspense fallback={<p className="text-piedra-600">Cargando…</p>}>
      <Casa params={params} />
    </Suspense>
  );
}
