import rows from "@data/trajectories.json";
import { clubName, validDate } from "@report/data/lastMeeting";

const seasons = new Set<string>();

export const trajectories = rows.map((row) => {
  const key = row.clubId + "/" + row.season;
  if (
    seasons.has(key) ||
    !Number.isInteger(row.startYear) ||
    row.season !== `${row.startYear}-${String(row.startYear + 1).slice(-2)}` ||
    !Number.isInteger(row.position) ||
    !Number.isInteger(row.teamCount) ||
    row.teamCount < 2 ||
    row.position < 1 ||
    row.position > row.teamCount ||
    !["Primera División", "Segunda División", "Primera Federación"].includes(
      row.division,
    ) ||
    !(
      (row.status === "final" && row.cutoffDate === null) ||
      (row.status === "provisional" && validDate(row.cutoffDate))
    )
  ) {
    throw new Error(`Invalid trajectory: ${key}`);
  }
  seasons.add(key);
  return { ...row, club: clubName(row.clubId) };
});

export type Trajectory = (typeof trajectories)[number];
