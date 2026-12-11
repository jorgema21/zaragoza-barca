import { group } from "d3";
import { sportsMilestones, trajectoryAnnotations } from "./annotations";
import { trajectories } from "./data";

type StoryStep =
  | { kind: "opening"; year: number }
  | { kind: "advance"; fromYear: number; toYear: number }
  | {
      kind: "pause";
      year: number;
      milestones: (typeof sportsMilestones)[number][];
      cartelaId?: (typeof trajectoryAnnotations)[number]["id"];
    };

const seasons = [
  ...new Map(trajectories.map(({ startYear, season }) => [startYear, season])),
].sort(([firstYear], [secondYear]) => firstYear - secondYear);

const milestonesBySeason = group(
  sportsMilestones,
  (milestone) => milestone.season,
);
const cartelasBySeason = new Map(
  trajectoryAnnotations.map(({ season, id }) => [season, id]),
);

export const trajectoryStorySteps = seasons.flatMap<StoryStep>(
  ([year, season], index) => {
    const previousSeason = seasons[index - 1];
    const arrival: StoryStep = previousSeason
      ? { kind: "advance", fromYear: previousSeason[0], toYear: year }
      : { kind: "opening", year };

    const milestones = milestonesBySeason.get(season);

    if (!milestones?.length) return [arrival];

    return [
      arrival,
      {
        kind: "pause",
        year,
        milestones,
        cartelaId: cartelasBySeason.get(season),
      },
    ];
  },
);
