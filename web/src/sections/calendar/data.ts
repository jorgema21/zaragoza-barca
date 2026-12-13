import calendar from "@data/calendar.json";
import matches from "@data/matches.json";

const byId = new Map(matches.map((match) => [match.id, match]));

if (
  byId.size !== matches.length ||
  calendar.length !== matches.length ||
  new Set(calendar.map((cell) => cell.matchId)).size !== matches.length
) {
  throw new Error("Calendar and match identifiers must correspond one-to-one.");
}

export const games = calendar.map(({ matchId, ...cell }) => {
  const match = byId.get(matchId);
  if (!match || cell.endYear !== Number(match.season.slice(0, 4)) + 1) {
    throw new Error(`Invalid calendar entry for match ${matchId}`);
  }
  return { ...match, ...cell };
});
