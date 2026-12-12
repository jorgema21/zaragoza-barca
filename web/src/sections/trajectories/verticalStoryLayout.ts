import { trajectoryStorySteps } from "./storySteps";

export const mobileStepHeights = trajectoryStorySteps.map((step) => {
  if (step.kind === "opening") return 64;
  if (step.kind === "advance") return 96;
  return step.cartelaId ? 1320 : 240;
});
