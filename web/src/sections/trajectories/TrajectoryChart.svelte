<script lang="ts">
  import type { Language } from "../../app/language";
  import { trajectoryCopy } from "./copy";
  import type { Trajectory } from "./data";
  import { createTrajectoryLayout } from "./layout";
  import { trajectoryAnnotations } from "./annotations";

  const HORIZONTAL_MIN_WIDTH = 640;
  const ZARAGOZA_ID = "39";

  let {
    rows,
    language,
    revealYear,
  }: {
    rows: readonly Trajectory[];
    language: Language;
    revealYear?: number;
  } = $props();

  const componentId = $props.id();
  const revealId = `${componentId}-trajectory-reveal`;

  let width = $state(0);

  const copy = $derived(trajectoryCopy[language]);
  const horizontal = $derived(width >= HORIZONTAL_MIN_WIDTH);
  const left = $derived(horizontal ? 152 : 56);
  const top = $derived(horizontal ? 12 : 34);
  const plotWidth = $derived(Math.max(1, width - left - 12));
  const plotHeight = $derived(horizontal ? 330 : 660);

  const layout = $derived(
    createTrajectoryLayout(rows, {
      width: plotWidth,
      height: plotHeight,
      orientation: horizontal ? "horizontal" : "vertical",
    }),
  );

  const revealCoordinate = $derived.by(() => {
    if (revealYear === undefined) return horizontal ? plotWidth : plotHeight;

    const seasons = layout.seasons;
    const nextIndex = seasons.findIndex(({ year }) => year >= revealYear);

    if (nextIndex === -1) return horizontal ? plotWidth : plotHeight;

    const next = seasons[nextIndex];
    if (nextIndex === 0)
      return revealYear < next.year ? 0 : (next.coordinate ?? 0);

    const previous = seasons[nextIndex - 1];
    const fraction = (revealYear - previous.year) / (next.year - previous.year);
    const start = previous.coordinate ?? 0;
    return start + fraction * ((next.coordinate ?? start) - start);
  });

  const divisionLabels: Readonly<Record<string, string>> = {
    "Primera División": "1ª",
    "Segunda División": "2ª",
    "Primera Federación": "1ª RFEF",
  };

  function divisionLabel(division: string) {
    const names: Readonly<Record<string, string | undefined>> =
      copy.divisionNames;
    return names[division] ?? division;
  }

  function seasonLabel(year: number) {
    return `${year}/${String(year + 1).slice(-2)}`;
  }
</script>

<figure class="trajectory-chart" bind:clientWidth={width}>
  <figcaption>{copy.caption}</figcaption>

  <ul class="legend">
    <li class="zaragoza">Real Zaragoza</li>
    <li class="barcelona">FC Barcelona</li>
    <li class="provisional">{copy.inProgress}</li>
  </ul>

  {#if width > left + 12}
    <svg
      viewBox={`0 0 ${width} ${top + plotHeight + (horizontal ? 32 : 12)}`}
      aria-label={copy.chartDescription}
      role="img"
    >
      <defs>
        <clipPath id={revealId}>
          <rect
            x={-8}
            y={-8}
            width={horizontal ? revealCoordinate + 8 : plotWidth + 16}
            height={horizontal ? plotHeight + 16 : revealCoordinate + 8}
          />
        </clipPath>
      </defs>

      <g transform={`translate(${left}, ${top})`}>
        {#each layout.bands as band (band.division)}
          <rect
            class="division-band"
            x={horizontal ? 0 : band.start}
            y={horizontal ? band.start : 0}
            width={horizontal ? plotWidth : band.size}
            height={horizontal ? band.size : plotHeight}
          />
          <text
            x={horizontal ? -8 : band.start + band.size / 2}
            y={horizontal ? band.start + band.size / 2 : -12}
            text-anchor={horizontal ? "end" : "middle"}
            dominant-baseline="middle"
          >
            {horizontal
              ? divisionLabel(band.division)
              : divisionLabels[band.division]}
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
          <g class={club.clubId === ZARAGOZA_ID ? "zaragoza" : "barcelona"}>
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
              {#if revealYear === undefined || point.startYear <= revealYear}
                <circle cx={point.x} cy={point.y} r="3" />
              {/if}
            {/each}
          </g>
        {/each}

        {#each layout.seasons as season, index (season.year)}
          {#if !horizontal || index % 3 === 0 || index === layout.seasons.length - 1}
            <text
              x={horizontal ? season.coordinate : -8}
              y={horizontal ? plotHeight + 18 : season.coordinate}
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

  figcaption {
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

  .club-line {
    fill: none;
    stroke: currentColor;
    stroke-width: 2;
  }

  .provisional-line {
    stroke-dasharray: 5 4;
  }

  circle {
    fill: currentColor;
  }
</style>
