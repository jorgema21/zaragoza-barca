import report from "@data/report.json";

export const { lastMeeting, nextMeeting, elapsed, clubs } = report;

export function clubName(id: string) {
  const name = clubs.find((club) => club.id === id)?.name;
  if (!name?.trim()) throw new Error(`Unknown club: ${id}`);
  return name;
}

export function validDate(value: unknown): value is string {
  if (typeof value !== "string" || !/^\d{4}-\d{2}-\d{2}$/.test(value))
    return false;
  const time = Date.parse(value);
  return (
    Number.isFinite(time) && new Date(time).toISOString().slice(0, 10) === value
  );
}

if (
  clubs.length !== 2 ||
  !clubs.every(({ id }) => typeof id === "string" && id.length > 0) ||
  lastMeeting.homeClubId === lastMeeting.awayClubId ||
  typeof lastMeeting.id !== "string" ||
  !lastMeeting.id ||
  !validDate(lastMeeting.date) ||
  !validDate(nextMeeting.date) ||
  nextMeeting.date <= lastMeeting.date ||
  ![
    lastMeeting.homeGoals,
    lastMeeting.awayGoals,
    elapsed.days,
    elapsed.months,
    elapsed.years,
  ].every((n) => Number.isSafeInteger(n) && n >= 0) ||
  Date.parse(nextMeeting.date) - Date.parse(lastMeeting.date) !==
    elapsed.days * 86400000
) {
  throw new Error("Invalid meeting or elapsed time in report.json");
}

export const homeName = clubName(lastMeeting.homeClubId);
export const awayName = clubName(lastMeeting.awayClubId);
