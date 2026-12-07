import type { Metadata } from "next";
import Image from "next/image";
import Link from "next/link";
import { BotonWhatsApp } from "@/components/BotonWhatsApp";
import { Encabezado } from "@/components/Encabezado";
import { ListaPreguntas } from "@/components/ListaPreguntas";
import { Pie } from "@/components/Pie";
import { IconoTrazo, type Icono } from "@/components/portada/Iconos";
import { Cimiento, contenedor, EncabezadoSeccion, Etiqueta, SeccionPortada } from "@/components/portada/ui";
import { Boton } from "@/components/ui";
import { WhatsAppFlotante } from "@/components/WhatsAppFlotante";
import { site } from "@/config/site";
import { construir, FICHA_ESPARTA, mensajeConstruir } from "@/content/construir";

export const metadata: Metadata = {
  title: construir.metadata.titulo,
  description: construir.metadata.descripcion,
  alternates: { canonical: "/construir" },
  // Sin `robots` propio: hereda el del layout (interruptor de lanzamiento)
};

/**
 * Todos los WhatsApp de la página: opción `construir`, ubicación `construir` (016) y el mismo
 * mensaje con lo que hace falta para cotizar.
 */
function WhatsAppConstruir({
  children,
  variante,
  className,
}: {
  children: string;
  variante?: "primario" | "secundario";
  className?: string;
}) {
  return (
    <BotonWhatsApp
      opcion="construir"
      ubicacion="construir"
      mensaje={mensajeConstruir}
      variante={variante}
      className={className}
    >
      {children}
    </BotonWhatsApp>
  );
}

/**
 * Construir en el terreno del cliente (v2.1.0). Mismo sistema visual que la portada; contenido
 * fijo (sin datos de la base), así la página es estática.
 */
export default function ConstruirPage() {
  const { hero, necesitamos, pasos, modelo, cobramos, zona } = construir;
  return (
    <>
      <Encabezado />
      <main>
        {/* Hero */}
        <section className="tono-oscuro cuadricula-plano bg-surface text-ink">
          <div className={`${contenedor} pt-14 pb-16 sm:pt-20 lg:py-24`}>
            <Etiqueta>{hero.etiqueta}</Etiqueta>
            <h1 className="titular titular-portada mt-6 max-w-[14ch]">{hero.titulo}</h1>
            <Cimiento className="mt-8 sm:mt-10" />
            <p className="mt-8 max-w-[36rem] text-lg leading-relaxed text-ink-muted sm:text-xl">{hero.texto}</p>
            <div className="mt-10 flex flex-col gap-3 sm:flex-row sm:flex-wrap">
              <WhatsAppConstruir>{hero.whatsapp}</WhatsAppConstruir>
              <Boton href={FICHA_ESPARTA} variante="secundario">
                {hero.verModelo}
              </Boton>
            </div>
          </div>
        </section>

        {/* Qué necesitamos para cotizarte */}
        <SeccionPortada id="requisitos" tono="claro">
          <EncabezadoSeccion titulo={necesitamos.titulo} />
          <ul className="mt-12 grid gap-px border border-line bg-line sm:grid-cols-2 lg:grid-cols-3">
            {necesitamos.items.map((item) => (
              <li key={item.texto} className="aparecer flex items-start gap-4 bg-surface-raised p-6">
                <IconoTrazo icono={item.icono as Icono} className="size-10 shrink-0 text-accent" />
                <span className="pt-1.5 text-lg font-semibold leading-snug">{item.texto}</span>
              </li>
            ))}
          </ul>
          <p className="mt-6 text-lg font-semibold">{necesitamos.nota}</p>
        </SeccionPortada>

        {/* Cómo funciona */}
        <SeccionPortada id="como-funciona" tono="grafito">
          <EncabezadoSeccion titulo={pasos.titulo} />
          {/* Celular: 2 columnas, compacto (como "Así trabajamos"). Desde 1024 px, los 5 en fila. */}
          <ol className="mt-10 grid grid-cols-2 gap-x-4 gap-y-8 sm:mt-12 sm:gap-x-8 sm:gap-y-10 lg:grid-cols-5 lg:gap-x-6">
            {pasos.items.map((paso, i) => (
              <li key={paso} className="aparecer border-t-4 border-cemento pt-4 sm:pt-5">
                <span aria-hidden className="block font-display text-4xl leading-none font-black text-accent sm:text-5xl">
                  {i + 1}
                </span>
                <p className="mt-3 text-[15px] leading-snug sm:mt-4 sm:text-base sm:leading-relaxed">{paso}</p>
              </li>
            ))}
          </ol>
        </SeccionPortada>

        {/* Modelo base */}
        <SeccionPortada id="modelo" tono="claro">
          <div className="grid gap-10 lg:grid-cols-[minmax(0,1.1fr)_minmax(0,1fr)] lg:items-center lg:gap-14">
            <figure>
              <div className="foto-marco relative aspect-[16/10] rounded-lg bg-surface-raised">
                <Image
                  src={modelo.imagen.src}
                  alt={modelo.imagen.alt}
                  fill
                  sizes="(min-width: 1280px) 38rem, (min-width: 1024px) 50vw, 100vw"
                  quality={60}
                  className="object-cover"
                />
              </div>
              <figcaption className="mt-3 text-sm font-semibold text-ink-muted">{modelo.imagen.rotulo}</figcaption>
            </figure>
            <div>
              <EncabezadoSeccion etiqueta={modelo.etiqueta} titulo={modelo.titulo} />
              <p className="mt-6 text-lg font-semibold">{modelo.descripcion}</p>
              <p className="mt-3 text-lg text-ink-muted">{modelo.plazo}</p>
              <p className="mt-6 border-t border-line pt-5 text-lg font-semibold">{modelo.otraIdea}</p>
              <Link
                href={FICHA_ESPARTA}
                className="mt-2 inline-flex min-h-11 items-center font-semibold text-accent underline-offset-4 hover:underline"
              >
                {modelo.enlace}
              </Link>
            </div>
          </div>
        </SeccionPortada>

        {/* Cómo cobramos */}
        <SeccionPortada id="cobramos" tono="elevado">
          <EncabezadoSeccion titulo={cobramos.titulo} />
          <ul className="mt-12 grid gap-4 md:grid-cols-3">
            {cobramos.items.map((item) => (
              <li key={item} className="aparecer border-t-4 border-accent bg-surface p-6 text-lg font-semibold leading-snug">
                {item}
              </li>
            ))}
          </ul>
          <h3 className="mt-10 font-semibold">{cobramos.condiciones}</h3>
          <ul className="mt-2 space-y-1 text-ink-muted">
            {site.condicionesConstruccion.map((c) => (
              <li key={c}>— {c}</li>
            ))}
          </ul>
        </SeccionPortada>

        {/* ¿Dónde construimos? */}
        <SeccionPortada id="zona" tono="oscuro" cuadricula>
          <EncabezadoSeccion titulo={zona.titulo} lado={<p>{zona.texto}</p>} />
          <WhatsAppConstruir className="mt-10 w-full sm:w-auto">{zona.boton}</WhatsAppConstruir>
        </SeccionPortada>

        {/* Preguntas frecuentes */}
        <SeccionPortada id="preguntas" tono="elevado">
          <EncabezadoSeccion etiqueta="Dudas" titulo="Preguntas frecuentes" />
          <div className="mt-12">
            <ListaPreguntas preguntas={construir.preguntas} />
          </div>
        </SeccionPortada>
      </main>
      <Pie />
      <WhatsAppFlotante />
    </>
  );
}
