import { preguntas } from "@/content/landing";
import { ListaPreguntas } from "./ListaPreguntas";
import { SeccionConTitulo } from "./portada/ui";

export function Preguntas() {
  return (
    <SeccionConTitulo tono="elevado" id="preguntas" etiqueta="Dudas" titulo="Preguntas frecuentes">
      <ListaPreguntas preguntas={preguntas} />
    </SeccionConTitulo>
  );
}
