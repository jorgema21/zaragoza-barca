<script lang="ts">
  import { onMount } from "svelte";
  import type { Language } from "@app/language";
  type Team = {
    id: string;
    name: string;
    league: string;
    played: number;
    points: number;
    scored: number;
    conceded: number;
    asOf: string;
  };
  let { language }: { language: Language } = $props();
  const published = import.meta.glob<Team[]>(
    "../../../../data/final/teamPerformance*.json",
    { eager: true, import: "default" },
  )["../../../../data/final/teamPerformance.json"];
  const draft = import.meta.env.DEV
    ? Object.values(
        import.meta.glob<string>("../../../teamPerformance*.local", {
          query: "?raw",
          import: "default",
          eager: true,
        }),
      )[0]
    : undefined;
  const teams: Team[] =
    published ?? (draft ? (JSON.parse(draft) as Team[]) : []);
  const leagues = [
    "Primera División",
    "Segunda División",
    "Primera Federación 1",
    "Primera Federación 2",
  ];
  const es = $derived(language === "es");
  const number = $derived(
    new Intl.NumberFormat(language, { maximumFractionDigits: 2 }),
  );
  const labels = $derived(
    es
      ? ["Primera", "Segunda", "1ª Fed. · G1", "1ª Fed. · G2"]
      : ["La Liga", "Segunda", "3rd tier · G1", "3rd tier · G2"],
  );
  let enabled = $state([...leagues]);
  let selected = $state("39");
  let width = $state(0);
  const mobile = $derived(width < 680);
  const w = $derived(Math.max(260, width));
  const h = $derived(
    mobile ? Math.round(Math.max(520, Math.min(w * 1.52, 660))) : 490,
  );
  const left = $derived(mobile ? 37 : 48);
  const right = $derived(
    w - (mobile ? Math.max(18, 82 - (w - left) * 0.21) : 18),
  );
  const top = $derived(mobile ? 89 : 57);
  const bottom = $derived(h - (mobile ? 74 : 48));
  const limit = (values: number[]) =>
    Math.ceil(Math.max(0, ...values) * 2 + 0.5) / 2;
  const gf = limit(teams.map((t) => t.scored / t.played));
  const gc = limit(teams.map((t) => t.conceded / t.played));
  const ticks = (end: number) =>
    Array.from({ length: Math.round(end * 2) + 1 }, (_, i) => i / 2);
  const pointTicks = ticks(3);
  const goalTicks = [
    ...ticks(gc)
      .slice(1)
      .reverse()
      .map((v) => -v),
    ...ticks(gf),
  ];
  const visible = $derived(teams.filter((t) => enabled.includes(t.league)));
  const active = $derived(visible.find((t) => t.id === selected) ?? visible[0]);
  const x = (v: number) =>
    left + (right - left) * (mobile ? v / 3 : (v + gc) / (gf + gc));
  const y = (v: number) =>
    bottom - (bottom - top) * (mobile ? (v + gc) / (gf + gc) : v / 3);
  const special = (id: string) => id === "1" || id === "39";
  const marks = $derived(
    visible
      .flatMap((t) =>
        [true, false].map((attack) => {
          const goal = (attack ? t.scored : -t.conceded) / t.played;
          const points = t.points / t.played;
          return {
            t,
            attack,
            x: x(mobile ? points : goal),
            y: y(mobile ? goal : points),
          };
        }),
      )
      .sort((a, b) => Number(special(a.t.id)) - Number(special(b.t.id))),
  );
  function pick(px: number, py: number) {
    const hits = marks.filter((m) => Math.hypot(m.x - px, m.y - py) < 7);
    const ids = hits
      .map((m) => m.t.id)
      .filter((id, i, all) => all.indexOf(id) === i);
    if (ids.length) selected = ids[(ids.indexOf(selected) + 1) % ids.length];
  }

  let plotElement = $state<HTMLDivElement>();
  let pointsVisible = $state(false);

  onMount(() => {
    const motion = window.matchMedia("(prefers-reduced-motion: reduce)");
    let frame = 0;
    function updateVisibility() {
      frame = 0;
      if (!plotElement) return;
      const topEdge = plotElement.getBoundingClientRect().top;
      const height = window.innerHeight;
      if (motion.matches || topEdge <= height * 0.78) {
        pointsVisible = true;
      } else if (topEdge >= height * 0.92) {
        pointsVisible = false;
      }
    }
    function scheduleVisibility() {
      if (!frame) frame = window.requestAnimationFrame(updateVisibility);
    }
    updateVisibility();
    window.addEventListener("scroll", scheduleVisibility, { passive: true });
    window.addEventListener("resize", scheduleVisibility);
    motion.addEventListener("change", scheduleVisibility);
    return () => {
      window.cancelAnimationFrame(frame);
      window.removeEventListener("scroll", scheduleVisibility);
      window.removeEventListener("resize", scheduleVisibility);
      motion.removeEventListener("change", scheduleVisibility);
    };
  });
</script>

{#if teams.length}
  <section aria-labelledby="performance-title">
    <h2 id="performance-title">
      {es ? "Ataque y defensa" : "Attack and defence"}
    </h2>
    <p>
      {es
        ? "Cada equipo aparece dos veces, una por los goles que marca y otra por los que recibe. Las medias corresponden a ligas de distinto nivel."
        : "Each team appears twice, once for goals scored and once for goals conceded. These averages come from different tiers of Spanish football."}
    </p>
    {#if !published}
      <p class="draft">
        {es
          ? "Vista previa · Clasificaciones sin sincronizar · Consulta"
          : "Preview · Standings out of sync · Retrieved"}
        {teams[0].asOf}
      </p>
    {/if}
    <div class="filters">
      {#each leagues as league, i (league)}
        <label>
          <input
            type="checkbox"
            value={league}
            bind:group={enabled}
            disabled={enabled.length === 1 && enabled.includes(league)}
          />{labels[i]}
        </label>
      {/each}
    </div>
    <div
      class="plot"
      bind:this={plotElement}
      class:pointsVisible
      bind:clientWidth={width}
      style:height={h + "px"}
    >
      <svg width="100%" height={h} aria-hidden="true">
        {#each pointTicks.filter(Number.isInteger) as v (v)}
          {#if mobile}
            <line x1={x(v)} x2={x(v)} y1={top} y2={bottom} />
            <text x={x(v)} y={40}>{number.format(v)}</text>
            <text x={x(v)} y={h - 12}>{number.format(v)}</text>
          {:else}
            <line x1={left} x2={right} y1={y(v)} y2={y(v)} />
            <text x={left - 20} y={y(v) + 4}>{number.format(v)}</text>
          {/if}
        {/each}
        {#each goalTicks.filter(Number.isInteger) as v (v)}
          {#if mobile}
            <text x={left - 9} y={y(v) + 4} text-anchor="end">
              {number.format(Math.abs(v))}
            </text>
          {:else}
            <text x={x(v)} y={bottom + 24}>{number.format(Math.abs(v))}</text>
          {/if}
        {/each}
        {#if mobile}
          <line class="axis" x1={left} x2={right} y1={y(0)} y2={y(0)} />
        {:else}
          <line class="axis" x1={x(0)} x2={x(0)} y1={top} y2={bottom} />
        {/if}
        <g class="headings">
          <text x={(left + right) / 2} y={17}>
            {es ? "Puntos por partido" : "Points per game"}
          </text>
          <text
            x={mobile ? left : (x(0) + right) / 2}
            y={mobile ? 68 : 40}
            text-anchor={mobile ? "start" : "middle"}
          >
            {es ? "Goles marcados por partido" : "Goals scored per game"}
          </text>
          <text
            x={mobile ? left : (left + x(0)) / 2}
            y={mobile ? h - 39 : 40}
            text-anchor={mobile ? "start" : "middle"}
          >
            {es ? "Goles encajados por partido" : "Goals conceded per game"}
          </text>
        </g>
      </svg>
      {#each marks as mark (mark.t.id + ":" + mark.attack)}
        <button
          type="button"
          tabindex="-1"
          aria-label={mark.t.name}
          class:focus={active?.id === mark.t.id}
          style:--reveal-delay={((Number(mark.t.id) * 137) % 401) + "ms"}
          class:star={special(mark.t.id)}
          class:blue={mark.t.id === "39"}
          class:red={mark.t.id === "1"}
          style:left={mark.x + "px"}
          style:top={mark.y + "px"}
          onpointerenter={(e) => {
            if (e.pointerType === "mouse") selected = mark.t.id;
          }}
          onclick={() => pick(mark.x, mark.y)}
        >
          {#if special(mark.t.id)}
            <span
              class:zgzAttack={mobile && mark.t.id === "39" && mark.attack}
              class:zgzDefence={mobile && mark.t.id === "39" && !mark.attack}
              class:below={!mark.attack && mobile}
              class:flip={mark.x > right - 86}
              class:start={mark.x < left + 50}
            >
              {mark.t.name}
            </span>
          {/if}
        </button>
      {/each}
    </div>
    {#if active}
      <div class="detail">
        <select
          aria-label={es ? "Equipo" : "Team"}
          value={active.id}
          onchange={(e) => (selected = e.currentTarget.value)}
        >
          {#each visible as t (t.id)}<option value={t.id}>
              {t.name}
            </option>{/each}
        </select>
        <span>
          {labels[leagues.indexOf(active.league)]} · {active.played}
          {es ? "partidos" : "matches"}
        </span>
        <div class="stats" aria-live="polite">
          {#each [active.points, active.scored, active.conceded] as total, i (i)}
            <div>
              {(es
                ? ["Puntos", "A favor", "En contra"]
                : ["Points", "Scored", "Conceded"])[i]}<b>
                {number.format(total / active.played)}
              </b>
            </div>
          {/each}
        </div>
        <small>{es ? "Medias por partido de liga" : "Per league game"}</small>
      </div>
    {/if}
  </section>
{/if}

<style>
  section {
    max-width: 62rem;
    margin: auto;
    text-align: center;
    padding-block: var(--space-6);
    font-size: var(--font-size-interface);
  }
  h2 {
    font: 700 var(--font-size-section)/1.1 var(--font-display);
    margin: 0;
  }
  p {
    max-width: 54ch;
    margin: 1.4rem auto;
    text-wrap: balance;
    font-size: 1.12rem;
  }
  .draft {
    color: var(--color-editorial-accent);
    font-size: 0.92rem;
  }
  .filters,
  label {
    display: flex;
    align-items: center;
    justify-content: center;
    flex-wrap: wrap;
    gap: 0.35rem;
  }
  .filters {
    gap: 0 1.2rem;
    margin-bottom: 1rem;
  }
  label {
    min-height: 44px;
    cursor: pointer;
  }
  input {
    accent-color: var(--color-heading);
  }
  .plot {
    position: relative;
    isolation: isolate;
  }
  svg {
    text-anchor: middle;
    fill: var(--color-text-secondary);
    font-size: 13px;
  }
  line {
    stroke: var(--color-border);
  }
  .axis {
    stroke: var(--color-border-informative);
    stroke-width: 1.4;
  }
  .headings {
    font-weight: 700;
    fill: var(--color-heading);
    font-size: 14px;
  }
  button {
    position: absolute;
    display: grid;
    place-items: center;
    transform: translate(-50%, -50%);
    width: 14px;
    height: 14px;
    padding: 0;
    border: 0;
    background: none;
    font: inherit;
    color: var(--color-text-secondary);
    cursor: pointer;
  }
  button::before {
    content: "";
    width: 7px;
    height: 7px;
    border-radius: 50%;
    background: currentColor;
    opacity: 0.55;
  }
  .star {
    z-index: 1;
  }
  .star::before,
  .focus::before {
    width: 11px;
    height: 11px;
    opacity: 1;
  }
  .focus {
    z-index: 2;
  }
  .focus::before {
    outline: 1.5px solid currentColor;
    outline-offset: 2px;
  }
  .blue {
    color: var(--color-club-zaragoza);
  }
  .red {
    color: var(--color-club-barcelona);
  }
  button span {
    position: absolute;
    bottom: 1.12rem;
    pointer-events: none;
    font: inherit;
    font-weight: 700;
    font-size: 13px;
    line-height: 1.1;
    text-shadow: 0 0 3px var(--color-background);
  }
  .below {
    bottom: auto;
    top: 1.12rem;
  }
  .flip {
    right: 0;
  }
  .start {
    left: 0;
  }
  .detail {
    max-width: 32rem;
    margin: 1rem auto 0;
    border-top: 1px solid var(--color-border);
    padding-top: 1rem;
  }
  select {
    font: inherit;
    font-weight: 700;
    color: inherit;
    background: transparent;
    border: none;
    max-width: 100%;
    height: 44px;
  }
  .detail span,
  small {
    display: block;
    color: var(--color-text-secondary);
  }
  .stats {
    display: grid;
    grid-template-columns: repeat(3, 1fr);
    margin: 1rem 0 0.4rem;
  }
  b {
    display: block;
    font: 700 2rem/1.2 var(--font-display);
    font-variant-numeric: lining-nums;
  }

  button span.zgzAttack {
    left: calc(100% + 0.32rem);
    right: auto;
    top: 50%;
    bottom: auto;
    transform: translateY(-50%);
    white-space: nowrap;
  }
  button span.zgzDefence {
    left: 50%;
    right: auto;
    bottom: 1.15rem;
    top: auto;
    transform: translateX(-50%);
    white-space: nowrap;
  }
  @media (prefers-reduced-motion: no-preference) {
    .plot button {
      opacity: 0;
      pointer-events: none;
      transition: opacity 500ms ease;
    }
    .plot button::before {
      transform: scale(0.75);
      transition: transform 500ms ease;
    }
    .plot button span {
      opacity: 0;
      transition: opacity 350ms ease;
    }
    .plot.pointsVisible button {
      opacity: 1;
      pointer-events: auto;
      transition: opacity 750ms ease var(--reveal-delay);
    }
    .plot.pointsVisible button::before {
      transform: scale(1);
      transition: transform 750ms ease var(--reveal-delay);
    }
    .plot.pointsVisible button.star,
    .plot.pointsVisible button.star::before {
      transition-delay: 500ms;
    }
    .plot.pointsVisible button span {
      opacity: 1;
      transition: opacity 500ms ease 850ms;
    }
  }
</style>
