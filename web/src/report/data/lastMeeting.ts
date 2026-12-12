import { csvParse } from "d3";
import historicalMatchesCsv from "../../../../data/analysis/historico_partidos.csv?raw";

const LAST_MEETING_ID = "27328";

const match = csvParse(historicalMatchesCsv).find(
  (row) => row.id_partido === LAST_MEETING_ID,
);

if (!match) {
  throw new Error(`Missing historical match: ${LAST_MEETING_ID}`);
}

const { fecha, goles_local, goles_visitante } = match;

if (!fecha || !/^\d+$/.test(goles_local) || !/^\d+$/.test(goles_visitante)) {
  throw new Error(`Incomplete date or score for match: ${LAST_MEETING_ID}`);
}

export const lastMeeting = {
  id: LAST_MEETING_ID,
  date: fecha,
  homeGoals: Number(goles_local),
  awayGoals: Number(goles_visitante),
} as const;
