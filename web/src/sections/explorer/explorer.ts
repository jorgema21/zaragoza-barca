import { games } from "@sections/calendar/data";
import { cellOffset } from "@sections/calendar/layout";
import episodes from "@data/episodes.json";

export const competitions = [
  "Primera División",
  "Copa del Rey",
  "Copa de Ferias",
  "Supercopa",
];
export const years = Array.from({ length: 90 }, (_, i) => 1940 + i);
export const matches = games
  .map((g) => {
    const winner =
      g.homeGoals === g.awayGoals
        ? null
        : g.homeGoals > g.awayGoals
          ? g.homeClubId
          : g.awayClubId;
    const episode = episodes.find((e) => e.matchIds.includes(g.id));
    const result = winner === "39" ? 0 : winner === null ? 1 : 2;
    const shape = competitions.indexOf(g.competition);
    const special =
      episode !== undefined ||
      g.id === "1034" ||
      Math.abs(g.homeGoals - g.awayGoals) === 8;
    return {
      ...g,
      episode,
      result,
      shape,
      special,
      offset: cellOffset(g.cellOrder, g.cellCount),
    };
  })
  .sort((a, b) => a.date.localeCompare(b.date));

export function filterGames(competition: number, result: number) {
  return matches.filter(
    (g) =>
      (competition < 0 || competition === g.shape) &&
      (result < 0 || result === g.result),
  );
}

export function translatedRound(round: string) {
  return round
    .replace("Jornada", "Matchday")
    .replace("Ronda Previa", "Preliminary round")
    .replace("Octavos de final", "Round of 16")
    .replace("Cuartos de final", "Quarter-final")
    .replace("Semifinal", "Semi-final")
    .replace("(ida)", "(first leg)")
    .replace("(vuelta)", "(second leg)");
}
