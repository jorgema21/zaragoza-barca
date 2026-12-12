<script lang="ts">
  import type { Language } from "../../app/language";
  import { sportsMilestones } from "./annotations";
  import {
    leagueChampionLabel,
    trajectoryCopy,
    trajectoryMilestoneCopy,
  } from "./copy";
  import type { Trajectory } from "./data";
  import { createTrajectoryLayout } from "./layout";
  import { Tween } from "svelte/motion";

  type Milestone = (typeof sportsMilestones)[number];
  type Orientation = "horizontal" | "vertical";

  const CLUBS = [
    { id: "1", name: "FC Barcelona", className: "barcelona" },
    { id: "39", name: "Real Zaragoza", className: "zaragoza" },
  ] as const;

  const CHART_FRAME = {
    horizontal: { left: 152, right: 12, top: 12, bottom: 32, height: 330 },
    vertical: {
      left: 56,
      right: 12,
      top: 34,
      bottom: 12,
      minHeight: 230,
      maxHeight: 500,
      viewportShare: 0.66,
    },
  } as const;

  const MARKER_RADIUS = 6;
  const LABEL_GAP = 4;
  const CLIP_PADDING = 8;

  const shortDivisionNames: Readonly<Record<string, string | undefined>> = {
    "Primera División": "1ª",
    "Segunda División": "2ª",
    "Primera Federación": "1ª RFEF",
  };

  let {
    rows,
    language,
    orientation,
    revealYear,
    activeMilestones = [],
    smoothReveal = false,
  }: {
    rows: readonly Trajectory[];
    language: Language;
    orientation: Orientation;
    revealYear?: number;
    activeMilestones?: readonly Milestone[];
    smoothReveal?: boolean;
  } = $props();

  const componentId = $props.id();
  const revealId = `${componentId}-trajectory-reveal`;

  let width = $state(0);
  let viewportHeight = $state(0);

  const copy = $derived(trajectoryCopy[language]);
  const horizontal = $derived(orientation === "horizontal");
  const frame = $derived(CHART_FRAME[orientation]);
  const plotWidth = $derived(Math.max(1, width - frame.left - frame.right));
  const verticalFrame = CHART_FRAME.vertical;

  const plotHeight = $derived(
    horizontal
      ? CHART_FRAME.horizontal.height
      : Math.min(
          verticalFrame.maxHeight,
          Math.max(
            verticalFrame.minHeight,
            viewportHeight * verticalFrame.viewportShare,
          ),
        ),
  );

  const layout = $derived(
    createTrajectoryLayout(rows, {
      width: plotWidth,
      height: plotHeight,
      orientation,
    }),
  );

  const revealCoordinate = $derived.by(() => {
    const axisLength = horizontal ? plotWidth : plotHeight;
    if (revealYear === undefined) return axisLength;

    const { seasons } = layout;
    const nextIndex = seasons.findIndex(({ year }) => year >= revealYear);

    if (nextIndex === -1) return axisLength;

    const next = seasons[nextIndex];
    if (nextIndex === 0) {
      return revealYear < next.year ? 0 : (next.coordinate ?? 0);
    }

    const previous = seasons[nextIndex - 1];
    const start = previous.coordinate ?? 0;
    const end = next.coordinate ?? start;
    const fraction = (revealYear - previous.year) / (next.year - previous.year);

    return start + fraction * (end - start);
  });

  const REVEAL_SMOOTHING_MS = 100;
  const animatedReveal = new Tween(0);

  $effect(() => {
    void animatedReveal.set(revealCoordinate, {
      duration: smoothReveal ? REVEAL_SMOOTHING_MS : 0,
    });
  });

  function milestoneLabel(milestone: Milestone) {
    return milestone.kind === "titulo_liga"
      ? leagueChampionLabel[language]
      : trajectoryMilestoneCopy[language][milestone.id];
  }

  const activeAnnotations = $derived(
    activeMilestones.flatMap((milestone) => {
      const club = layout.clubs.find(
        ({ clubId }) => clubId === milestone.clubId,
      );
      const point = club?.points.find(
        ({ season }) => season === milestone.season,
      );
      const label = milestoneLabel(milestone);

      return point && label ? [{ ...milestone, point, label }] : [];
    }),
  );

  const mobileNotes = $derived(
    CLUBS.map((club) => ({
      ...club,
      labels: [
        ...new Set(
          sportsMilestones
            .filter(({ clubId }) => clubId === club.id)
            .map(milestoneLabel)
            .filter((label) => label !== undefined),
        ),
      ],
      active: activeAnnotations.filter(({ clubId }) => clubId === club.id),
    })),
  );

  function divisionLabel(division: string) {
    if (!horizontal) return shortDivisionNames[division] ?? division;

    const names: Readonly<Record<string, string | undefined>> =
      copy.divisionNames;
    return names[division] ?? division;
  }

  function seasonLabel(year: number) {
    return `${year}/${String(year + 1).slice(-2)}`;
  }

  function clubClass(clubId: string) {
    return CLUBS.find(({ id }) => id === clubId)?.className;
  }
</script>

<svelte:window bind:innerHeight={viewportHeight} />

<figure class="trajectory-chart" bind:clientWidth={width}>
  <figcaption>{copy.caption}</figcaption>

  <ul class="legend">
    {#each CLUBS as club (club.id)}
      <li class={club.className}>{club.name}</li>
    {/each}
    <li class="provisional">{copy.inProgress}</li>
  </ul>

  {#if !horizontal}
    <div class="milestone-notes editorial-grid">
      {#each mobileNotes as club (club.id)}
        <div
          class={`note-slot grid-item ${club.className}`}
          style:--column-start={club.id === "1" ? 1 : 2}
          style:--column-span={2}
        >
          {#each club.labels as label (label)}
            <p class="note-size" aria-hidden="true">{label}</p>
          {/each}

          <div class="note-content">
            {#each club.active as annotation (annotation.id)}
              <p>{annotation.label}</p>
            {/each}
          </div>
        </div>
      {/each}
    </div>
  {/if}

  {#if width > frame.left + frame.right}
    <svg
      viewBox={`0 0 ${width} ${frame.top + plotHeight + frame.bottom}`}
      aria-label={copy.chartDescription}
      role="img"
    >
      <defs>
        <clipPath id={revealId}>
          <rect
            x={-CLIP_PADDING}
            y={-CLIP_PADDING}
            width={horizontal
              ? animatedReveal.current + CLIP_PADDING
              : plotWidth + 2 * CLIP_PADDING}
            height={horizontal
              ? plotHeight + 2 * CLIP_PADDING
              : animatedReveal.current + CLIP_PADDING}
          />
        </clipPath>
      </defs>

      <g transform={`translate(${frame.left}, ${frame.top})`}>
        {#each layout.bands as band (band.division)}
          <rect
            class="division-band"
            x={horizontal ? 0 : band.start}
            y={horizontal ? band.start : 0}
            width={horizontal ? plotWidth : band.size}
            height={horizontal ? band.size : plotHeight}
          />
          <text
            x={horizontal ? -CLIP_PADDING : band.start + band.size / 2}
            y={horizontal ? band.start + band.size / 2 : -frame.bottom}
            text-anchor={horizontal ? "end" : "middle"}
            dominant-baseline="middle"
          >
            {divisionLabel(band.division)}
          </text>
        {/each}

        {#if layout.referenceCoordinate !== undefined}
          {@const coordinate = layout.referenceCoordinate}
          <line
            class="reference"
            x1={horizontal ? coordinate : 0}
            x2={horizontal ? coordinate : plotWidth}
            y1={horizontal ? 0 : coordinate}
            y2={horizontal ? plotHeight : coordinate}
          />
        {/if}

        {#each layout.clubs as club (club.clubId)}
          <g class={clubClass(club.clubId)}>
            <g clip-path={`url(#${revealId})`}>
              {#if club.finalPath}
                <path class="club-line" d={club.finalPath} />
              {/if}

              {#if club.provisionalPath}
                <path
                  class="club-line provisional-line"
                  d={club.provisionalPath}
                />
              {/if}
            </g>

            {#each club.points as point (point.season)}
              {#if revealYear === undefined || (point.startYear <= revealYear && (horizontal ? point.x : point.y) <= animatedReveal.current)}
                <circle class="club-point" cx={point.x} cy={point.y} r="3" />
              {/if}
            {/each}
          </g>
        {/each}

        {#each activeAnnotations as annotation (annotation.id)}
          {@const { point } = annotation}
          {@const placeLeft = point.x > plotWidth / 2}
          {@const labelOffset = MARKER_RADIUS + LABEL_GAP}

          <g class={`milestone ${clubClass(annotation.clubId) ?? ""}`}>
            <circle cx={point.x} cy={point.y} r={MARKER_RADIUS} />

            {#if horizontal}
              <text
                x={point.x + (placeLeft ? -labelOffset : labelOffset)}
                y={point.y}
                text-anchor={placeLeft ? "end" : "start"}
                dominant-baseline="middle"
              >
                {annotation.label}
              </text>
            {/if}
          </g>
        {/each}

        {#each layout.seasons as season, index (season.year)}
          {#if !horizontal || index % 3 === 0 || index === layout.seasons.length - 1}
            <text
              x={horizontal ? season.coordinate : -CLIP_PADDING}
              y={horizontal ? plotHeight + frame.bottom / 2 : season.coordinate}
              text-anchor={horizontal ? "middle" : "end"}
              dominant-baseline="middle"
            >
              {seasonLabel(season.year)}
            </text>
          {/if}
        {/each}
      </g>
    </svg>
  {/if}
</figure>

<style>
  .trajectory-chart {
    min-inline-size: 0;
    margin: 0;
  }

  figcaption,
  .note-slot,
  .milestone text {
    font-weight: 600;
  }

  .legend {
    display: flex;
    flex-wrap: wrap;
    gap: var(--space-1) var(--space-3);
    margin: var(--space-1) 0 var(--space-2);
    padding: 0;
    list-style: none;
    font-size: 0.875rem;
  }

  .legend li::before {
    display: inline-block;
    inline-size: 1.25rem;
    margin-inline-end: var(--space-1);
    border-block-start: 2px solid currentColor;
    vertical-align: middle;
    content: "";
  }

  .legend .provisional::before {
    border-block-start-style: dashed;
  }

  .milestone-notes {
    align-items: start;
    font-size: 0.875rem;
  }

  .note-slot {
    display: grid;
    grid-template-columns: minmax(0, 1fr);
    overflow-wrap: anywhere;
  }

  .note-size,
  .note-content {
    grid-area: 1 / 1;
  }

  .note-slot p {
    margin: 0;
  }

  .note-size {
    visibility: hidden;
  }

  svg {
    display: block;
    inline-size: 100%;
  }

  text {
    fill: var(--color-text);
    font-size: 0.75rem;
  }

  .division-band {
    fill: none;
    stroke: var(--color-border);
  }

  .reference {
    stroke: var(--color-text);
    stroke-opacity: 0.55;
  }

  .zaragoza {
    color: var(--color-club-zaragoza);
  }

  .barcelona {
    color: var(--color-club-barcelona);
  }

  .club-line,
  .milestone circle {
    fill: none;
    stroke: currentColor;
    stroke-width: 2;
  }

  .provisional-line {
    stroke-dasharray: 5 4;
  }

  .club-point,
  .milestone text {
    fill: currentColor;
  }
</style>
