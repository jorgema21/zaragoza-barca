import { csvParse } from "d3";
import milestonesCsv from "../../../../data/manual/hitos_trayectorias.csv?raw";

export const annotationIds = [
  "zgz_descenso_2013",
  "zgz_descenso_2026",
] as const;
export type AnnotationId = (typeof annotationIds)[number];

export const sportsMilestones = csvParse(milestonesCsv)
  .filter(
    (row) =>
      row.grupo_hito === "deportivo" &&
      row.uso_previsto === "anotacion_y_consulta",
  )
  .map((row) => ({
    id: row.id_hito,
    clubId: row.id_equipo,
    season: row.temporada,
    kind: row.tipo,
  }));

export const trajectoryAnnotations = annotationIds.map((id) => {
  const milestone = sportsMilestones.find((item) => item.id === id);

  if (!milestone) {
    throw new Error(`Missing trajectory milestone for annotation: ${id}`);
  }

  return { ...milestone, id };
});
