import { group } from "d3";
import { sportsMilestones, trajectoryAnnotations } from "./annotations";
import { trajectories } from "./data";

const MOBILE_STEP_HEIGHTS = {
  opening: 64,
  advance: 96,
  pause: 240,
  narrativePause: 1320,
} as const;

type StoryStep =
  | { kind: "opening"; year: number }
  | { kind: "advance"; fromYear: number; toYear: number }
  | {
      kind: "pause";
      year: number;
      milestones: (typeof sportsMilestones)[number][];
      noteId?: (typeof trajectoryAnnotations)[number]["id"];
    };

const seasons = [
  ...new Map(trajectories.map(({ startYear, season }) => [startYear, season])),
].sort(([firstYear], [secondYear]) => firstYear - secondYear);

const milestonesBySeason = group(
  sportsMilestones,
  (milestone) => milestone.season,
);

const notesBySeason = new Map(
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
        noteId: notesBySeason.get(season),
      },
    ];
  },
);

export const mobileStepHeights = trajectoryStorySteps.map((step) => {
  if (step.kind === "opening") return MOBILE_STEP_HEIGHTS.opening;
  if (step.kind === "advance") return MOBILE_STEP_HEIGHTS.advance;

  return step.noteId
    ? MOBILE_STEP_HEIGHTS.narrativePause
    : MOBILE_STEP_HEIGHTS.pause;
});
