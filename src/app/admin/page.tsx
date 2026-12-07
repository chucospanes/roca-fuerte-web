import Link from "next/link";
import { Suspense } from "react";
import { ErrorCarga, sesionAdmin } from "@/components/admin/Guardias";
import { ListaObrasAdmin } from "@/components/admin/Vistas";
import { AccesoPortal } from "@/components/portal/AccesoPortal";
import { Salir } from "@/components/premium/Salir";
import { nombresEstado } from "@/content/casas";
import { listarCasasAdmin, listarObrasAdmin } from "@/lib/admin";

async function Inicio() {
  const sesion = await sesionAdmin();
  if (sesion === "error") return <ErrorCarga />;
  if (!sesion) {
    return (
      <>
        <h1 className="font-display text-2xl font-extrabold">Entrar</h1>
        <div className="mt-6">
          <AccesoPortal para="admin" />
        </div>
      </>
    );
  }

  const [obras, casas] = await Promise.all([listarObrasAdmin(), listarCasasAdmin()]);
  return (
    <div className="space-y-6">
      <h1 className="font-display text-2xl font-extrabold">Obras</h1>
      {obras === null ? <ErrorCarga /> : <ListaObrasAdmin obras={obras} />}
      <h2 className="pt-4 font-display text-2xl font-extrabold">Casas del catálogo</h2>
      {casas === null ? (
        <ErrorCarga />
      ) : casas.length === 0 ? (
        <p className="text-piedra-700">Todavía no hay casas en el catálogo.</p>
      ) : (
        <ul className="space-y-3">
          {casas.map((c) => (
            <li key={c.id}>
              <Link
                href={`/admin/casas/${c.id}`}
                className="block rounded-lg border-2 border-piedra-900 bg-blanco p-5 hover:border-terracota"
              >
                <span className="block font-display text-lg leading-snug font-bold">{c.nombre}</span>
                <span className="mt-1 block text-sm text-piedra-700">
                  {nombresEstado[c.estado]}
                  {!c.publicada && " · Oculta"} · Precios y formas de compra →
                </span>
              </Link>
            </li>
          ))}
        </ul>
      )}
      <p className="text-sm text-piedra-600">
        Entraste como <strong className="break-all text-piedra-800">{sesion.correo}</strong>.
      </p>
      <Salir />
    </div>
  );
}

/** Inicio del panel: acceso con código, o la lista de obras y de casas del catálogo. */
export default function AdminPage() {
  return (
    <Suspense fallback={<p className="text-piedra-600">Cargando…</p>}>
      <Inicio />
    </Suspense>
  );
}
