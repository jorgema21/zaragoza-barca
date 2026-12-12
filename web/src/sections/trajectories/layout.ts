import { group, line, scaleBand, scaleLinear, scalePoint } from "d3";
import type { Trajectory } from "./data";

const DIVISIONS = [
  "Primera División",
  "Segunda División",
  "Primera Federación",
];

const REFERENCE_YEAR = 2012;
const BAND_INSET = 0.12;

type LayoutOptions = {
  width: number;
  height: number;
  orientation: "horizontal" | "vertical";
  seasonCoordinates?: ReadonlyMap<number, number>;
};

export function createTrajectoryLayout(
  rows: readonly Trajectory[],
  { width, height, orientation, seasonCoordinates }: LayoutOptions,
) {
  const horizontal = orientation === "horizontal";
  const axisLength = horizontal ? width : height;
  const years = [...new Set(rows.map((row) => row.startYear))].sort(
    (a, b) => a - b,
  );

  const seasonScale = scalePoint<number>()
    .domain(years)
    .range([0, axisLength])
    .padding(0.5);

  function seasonCoordinate(year: number) {
    return seasonCoordinates?.get(year) ?? seasonScale(year);
  }

  function getRevealCoordinate(year?: number) {
    if (year === undefined) return axisLength;

    const nextIndex = years.findIndex((seasonYear) => seasonYear >= year);
    if (nextIndex === -1) return axisLength;

    const nextYear = years[nextIndex];
    if (nextIndex === 0) {
      return year < nextYear ? 0 : (seasonCoordinate(nextYear) ?? 0);
    }

    const previousYear = years[nextIndex - 1];
    const start = seasonCoordinate(previousYear) ?? 0;
    const end = seasonCoordinate(nextYear) ?? start;
    const fraction = (year - previousYear) / (nextYear - previousYear);

    return start + fraction * (end - start);
  }

  const divisionScale = scaleBand<string>()
    .domain(DIVISIONS)
    .range([0, horizontal ? height : width]);

  const bandSize = divisionScale.bandwidth();
  const positionScale = scaleLinear().range([
    bandSize * BAND_INSET,
    bandSize * (1 - BAND_INSET),
  ]);

  const points = rows.map((row) => {
    const seasonPosition = seasonCoordinate(row.startYear);
    const bandStart = divisionScale(row.division);

    if (seasonPosition === undefined || bandStart === undefined) {
      throw new Error(
        `Cannot place ${row.club} in ${row.season}: ${row.division}`,
      );
    }

    const divisionPosition =
      bandStart + positionScale.domain([1, row.teamCount])(row.position);

    return {
      ...row,
      x: horizontal ? seasonPosition : divisionPosition,
      y: horizontal ? divisionPosition : seasonPosition,
    };
  });

  const drawLine = line<(typeof points)[number]>()
    .x((point) => point.x)
    .y((point) => point.y);

  const clubs = Array.from(
    group(points, (point) => point.clubId),
    ([clubId, clubPoints]) => {
      const orderedPoints = clubPoints.sort(
        (a, b) => a.startYear - b.startYear,
      );
      const finalPoints = orderedPoints.filter(
        (point) => point.status === "final",
      );
      const provisionalPoints = orderedPoints.filter(
        (point) => point.status === "provisional",
      );

      return {
        clubId,
        points: orderedPoints,
        finalPath: drawLine(finalPoints),
        provisionalPath: provisionalPoints.length
          ? drawLine([...finalPoints.slice(-1), ...provisionalPoints])
          : null,
      };
    },
  );

  return {
    clubs,
    bands: DIVISIONS.map((division, index) => ({
      division,
      start: index * bandSize,
      size: bandSize,
    })),
    seasons: years.map((year) => ({
      year,
      coordinate: seasonCoordinate(year),
    })),
    referenceCoordinate: seasonCoordinate(REFERENCE_YEAR),
    getRevealCoordinate,
  };
}
