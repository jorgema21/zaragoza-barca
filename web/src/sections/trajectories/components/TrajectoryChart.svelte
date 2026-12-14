<script lang="ts">
  import type { Language } from "@app/language";
  import { sportsMilestones } from "../annotations";
  import {
    leagueChampionLabel,
    trajectoryCopy,
    trajectoryMilestoneCopy,
  } from "../copy";
  import type { Trajectory } from "../data";
  import { createTrajectoryLayout } from "../layout";

  type Milestone = (typeof sportsMilestones)[number];
  type Orientation = "horizontal" | "vertical";

  const CLUBS = [
    { id: "1", name: "FC Barcelona", className: "barcelona" },
    { id: "39", name: "Real Zaragoza", className: "zaragoza" },
  ] as const;

  const CHART_FRAME = {
    horizontal: { left: 152, right: 28, top: 12, bottom: 32, height: 330 },
    vertical: {
      left: 66,
      right: 12,
      top: 34,
      bottom: 12,
      minHeight: 230,
      maxHeight: 500,
      viewportShare: 0.66,
    },
  } as const;

  const MARKER_RADIUS = 6;
  const CLIP_PADDING = 8;

  let {
    rows,
    reservedHeight,
    language,
    orientation,
    revealYear,
    activeMilestones = [],
  }: {
    rows: readonly Trajectory[];
    language: Language;
    orientation: Orientation;
    revealYear?: number;
    activeMilestones?: readonly Milestone[];
    reservedHeight: number;
  } = $props();

  const componentId = $props.id();
  const revealId = `${componentId}-trajectory-reveal`;

  let width = $state(0);
  let headingHeight = $state(0);
  let viewportHeight = $state(0);

  const copy = $derived(trajectoryCopy[language]);
  const horizontal = $derived(orientation === "horizontal");
  const frame = $derived(CHART_FRAME[orientation]);
  const plotWidth = $derived(Math.max(1, width - frame.left - frame.right));
  const verticalFrame = CHART_FRAME.vertical;

  const preferredHeight = $derived(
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

  const plotHeight = $derived(
    Math.min(
      preferredHeight,
      Math.max(
        verticalFrame.minHeight,
        viewportHeight -
          reservedHeight -
          headingHeight -
          frame.top -
          frame.bottom,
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

  const revealCoordinate = $derived(layout.getRevealCoordinate(revealYear));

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

  const milestoneNotes = $derived(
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
    const names: Readonly<Record<string, string | undefined>> = horizontal
      ? copy.divisionNames
      : copy.shortDivisionNames;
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
  <figcaption bind:clientHeight={headingHeight}>
    <span class="chart-caption">
      {#if revealYear !== undefined}{language === "es"
          ? "Puestos en liga"
          : "League positions"}
        <span class="year">
          {seasonLabel(Math.max(rows[0].startYear, Math.floor(revealYear)))}
        </span>{:else}{copy.caption}{/if}
    </span>

    <ul class="legend">
      {#each CLUBS as club (club.id)}
        <li class={club.className}>{club.name}</li>
      {/each}
      <li class="provisional">{copy.inProgress}</li>
    </ul>

    <div class="milestone-notes editorial-grid">
      {#each milestoneNotes as club (club.id)}
        <div
          class={`note-slot grid-item ${club.className}`}
          style:--column-start={club.id === "1" ? 1 : 3}
          style:--column-span={2}
        >
          {#each club.labels as label (label)}
            <p class="note-size" aria-hidden="true">{label}</p>
          {/each}

          <div class="note-content">
            {#each club.active as annotation (annotation.id)}
              <p>
                {annotation.label}
              </p>
            {/each}
          </div>
        </div>
      {/each}
    </div>
  </figcaption>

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
              ? revealCoordinate + CLIP_PADDING
              : plotWidth + 2 * CLIP_PADDING}
            height={horizontal
              ? plotHeight + 2 * CLIP_PADDING
              : revealCoordinate + CLIP_PADDING}
          />
        </clipPath>
      </defs>

      <g transform={`translate(${frame.left}, ${frame.top})`}>
        {#each layout.bands as band (band.division)}
          {#if band.start > 0}
            <line
              class="division-band"
              x1={horizontal ? 0 : band.start}
              x2={horizontal ? plotWidth : band.start}
              y1={horizontal ? band.start : 0}
              y2={horizontal ? band.start : plotHeight}
            />
          {/if}
          <text
            x={horizontal ? -CLIP_PADDING : band.start + band.size / 2}
            y={horizontal ? band.start + band.size / 2 : -frame.bottom}
            text-anchor={horizontal ? "end" : "middle"}
            dominant-baseline="middle"
          >
            {divisionLabel(band.division)}
          </text>
        {/each}

        {#each layout.clubs as club (club.clubId)}
          {@const visiblePoints = club.points.filter(
            (point, index) =>
              index === 0 ||
              revealYear === undefined ||
              (point.startYear <= revealYear &&
                (horizontal ? point.x : point.y) <= revealCoordinate + 0.01),
          )}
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

            {#each visiblePoints as point (point.season)}
              <circle
                data-origin={point === club.points[0] ? club.clubId : undefined}
                class="club-point"
                class:provisional={point.status === "provisional"}
                cx={point.x}
                cy={point.y}
                r={point.status === "provisional" ? 4.4 : 3.5}
              />
              {#if point === visiblePoints[visiblePoints.length - 1]}
                {@const left = point.position > point.teamCount / 2}
                <text
                  class="rank"
                  x={point.x + (horizontal ? 0 : left ? -12 : 12)}
                  y={point.y +
                    (horizontal
                      ? point.position > point.teamCount / 2
                        ? -17
                        : 17
                      : 0)}
                  text-anchor={horizontal ? "middle" : left ? "end" : "start"}
                  dominant-baseline="central"
                >
                  {point.position}
                </text>
              {/if}
            {/each}
          </g>
        {/each}

        {#each activeAnnotations as annotation (annotation.id)}
          {@const { point } = annotation}
          <g class={`milestone ${clubClass(annotation.clubId) ?? ""}`}>
            <circle cx={point.x} cy={point.y} r={MARKER_RADIUS} />
            <circle class="club-point" cx={point.x} cy={point.y} r="3.5" />
          </g>
        {/each}

        {#each layout.seasons as season, index (season.year)}
          {#if index % (horizontal ? 3 : 2) === 0 || index === layout.seasons.length - 1}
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
    line-height: var(--line-height-compact);
  }

  .chart-caption {
    display: block;
    color: var(--color-heading);
    font-size: var(--font-size-chart-title);
    font-weight: var(--font-weight-bold);
    text-wrap: balance;
  }

  .legend {
    display: flex;
    flex-wrap: wrap;
    gap: var(--space-2) var(--space-6);
    margin-block: var(--space-2) var(--space-4);
    padding: 0;
    list-style: none;
    font-size: var(--font-size-legend);
    font-weight: var(--font-weight-regular);
  }

  .legend li {
    display: inline-flex;
    align-items: center;
    gap: var(--space-2);
  }

  .legend li::before {
    content: "";
    flex: none;
    inline-size: var(--space-5);
    border-block-start: 2px solid currentColor;
  }

  .legend .provisional {
    color: var(--color-text-secondary);
  }

  .legend .provisional::before {
    border-block-start-style: dashed;
  }

  .milestone-notes {
    grid-template-columns: repeat(4, minmax(0, 1fr));
    align-items: start;
  }

  .note-slot {
    font-size: var(--font-size-annotation);
    font-weight: var(--font-weight-bold);
    display: grid;
    grid-template-columns: minmax(0, 1fr);
    overflow-wrap: anywhere;
    text-wrap: pretty;
  }

  .note-size,
  .note-content {
    grid-area: 1 / 1;
  }

  .year {
    display: block;
    margin-top: 0.2rem;
    line-height: 1.2;
    color: var(--color-editorial-accent);
    font-size: 0.88em;
    white-space: nowrap;
    font-weight: 400;
  }
  @media (prefers-reduced-motion: no-preference) {
    .note-content p,
    .milestone,
    .rank {
      animation: note-in 0.28s ease-out;
    }
    @keyframes note-in {
      from {
        opacity: 0;
      }
    }
  }
  .note-size {
    visibility: hidden;
  }

  svg {
    display: block;
    inline-size: 100%;
  }

  text {
    fill: var(--color-text-secondary);
    font-family: var(--font-body);
    font-size: var(--font-size-label);
    font-weight: var(--font-weight-regular);
    font-variant-numeric: lining-nums tabular-nums;
  }

  .division-band {
    stroke: var(--color-border);
    stroke-width: 1;
  }
  .rank {
    fill: currentColor;
    font-weight: 700;
    font-size: 13px;
    paint-order: stroke;
    stroke: var(--color-background);
    stroke-width: 3px;
    stroke-linejoin: round;
  }
  :global(body.meeting-motion.meeting-flight) .rank {
    opacity: 0;
  }
  .club-point.provisional {
    fill: var(--color-background);
    stroke: currentColor;
    stroke-width: 2;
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

  .milestone circle:first-child {
    fill: var(--color-background);
  }

  .club-point,
  .milestone .club-point {
    stroke: none;
    fill: currentColor;
  }

  @media (min-width: 64rem) {
    .legend {
      margin-block-end: var(--space-6);
    }
  }

  @media (min-width: 64rem) {
    figcaption {
      display: grid;
      grid-template-columns: max-content minmax(0, max-content) auto;
      column-gap: var(--space-6);
      align-items: start;
    }

    .chart-caption {
      grid-column: 1 / -1;
    }

    .legend {
      display: grid;
      grid-template-columns: subgrid;
      grid-column: 1 / -1;
      margin-block: var(--space-2);
    }

    .milestone-notes {
      grid-column: 1 / -1;
      grid-template-columns: subgrid;
      margin-block-end: var(--space-2);
    }

    .milestone-notes .note-slot:first-child {
      grid-column: 1;
    }

    .milestone-notes .note-slot:last-child {
      grid-column: 2;
    }
  }
</style>
