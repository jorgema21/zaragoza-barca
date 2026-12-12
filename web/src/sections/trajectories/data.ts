import { csvParse } from "d3";
import csvText from "../../../../data/clean/trayectorias_grafico.csv?raw";

export const trajectories = csvParse(csvText, (row) => ({
  clubId: row.id_equipo,
  club: row.equipo,
  season: row.temporada,
  startYear: Number(row.anio_inicio),
  division: row.categoria,
  position: Number(row.posicion),
  teamCount: Number(row.participantes),
  group: row.grupo === "NA" ? null : row.grupo,
  status: row.estado,
  cutoffDate: row.fecha_corte,
}));

export type Trajectory = (typeof trajectories)[number];
