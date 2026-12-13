import { lastMeeting, homeName, awayName } from "@report/data/lastMeeting";

function meetingDate(locale: string) {
  return new Intl.DateTimeFormat(locale, {
    day: "numeric",
    month: "long",
    year: "numeric",
    timeZone: "UTC",
  }).format(new Date(lastMeeting.date));
}

function englishGoals(value: number) {
  return (
    [
      "nil",
      "one",
      "two",
      "three",
      "four",
      "five",
      "six",
      "seven",
      "eight",
      "nine",
      "ten",
    ][value] ?? String(value)
  );
}

export const lastMeetingCopy = {
  es: {
    text: `El ${meetingDate("es-ES")}, el Real Zaragoza y el Barcelona se enfrentaron por última vez. El Barça ganó en La Romareda.`,
    scoreLabel: `${homeName} ${lastMeeting.homeGoals}, ${awayName} ${lastMeeting.awayGoals}`,
  },
  "en-GB": {
    text: `Real Zaragoza and Barcelona last met on ${meetingDate("en-GB")}. Barça won at La Romareda.`,
    scoreLabel: `${homeName} ${englishGoals(lastMeeting.homeGoals)}, ${awayName} ${englishGoals(lastMeeting.awayGoals)}`,
  },
};
