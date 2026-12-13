import milestones from "@data/milestones.json";
import { validDate } from "@report/data/lastMeeting";
import { trajectories } from "./data";

const seasons = new Set(
  trajectories.map((row) => row.clubId + "/" + row.season),
);

if (
  new Set(milestones.map((row) => row.id)).size !== milestones.length ||
  milestones.some(
    (row) =>
      !row.id ||
      !row.kind ||
      !validDate(row.date) ||
      !seasons.has(row.clubId + "/" + row.season) ||
      !["sport", "institutional", "people"].includes(row.category) ||
      row.display !== (row.category === "sport" ? "annotation" : "detail"),
  )
) {
  throw new Error("Invalid milestones.json");
}

export const annotationIds = [
  "zgz_descenso_2013",
  "zgz_descenso_2026",
] as const;
export type AnnotationId = (typeof annotationIds)[number];

export const sportsMilestones = milestones
  .filter((row) => row.category === "sport" && row.display === "annotation")
  .map((row) => ({
    id: row.id,
    clubId: row.clubId,
    season: row.season,
    kind: row.kind,
  }));

export const trajectoryAnnotations = annotationIds.map((id) => {
  const milestone = sportsMilestones.find((item) => item.id === id);

  if (!milestone) {
    throw new Error(`Missing trajectory milestone for annotation: ${id}`);
  }

  return { ...milestone, id };
});
