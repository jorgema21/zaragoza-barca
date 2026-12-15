<script lang="ts">
  import MatchGoals from "./MatchGoals.svelte";
  import type { Language } from "@app/language";
  import { clubName } from "@report/data/lastMeeting";
  import { stories } from "@sections/episodes/copy";
  import {
    competitions,
    filterGames,
    translatedRound,
    years,
  } from "./explorer";

  let { language }: { language: Language } = $props();
  function openStory(event: MouseEvent) {
    if (
      event.defaultPrevented ||
      event.button !== 0 ||
      event.ctrlKey ||
      event.metaKey ||
      event.shiftKey ||
      event.altKey
    )
      return;
    const link = event.currentTarget as HTMLAnchorElement;
    const target = document.getElementById(link.hash.slice(1));
    if (!target) return;
    event.preventDefault();
    if (location.hash !== link.hash)
      history.pushState(history.state, "", link.hash);
    target.scrollIntoView({ behavior: "instant", block: "start" });
    target.focus({ preventScroll: true });
  }
  let competition = $state(-1);
  let result = $state(-1);
  let selected = $state("27328");
  const es = $derived(language === "es");
  const tournaments = $derived(
    es
      ? competitions
      : ["La Liga", "Copa del Rey", "Fairs Cup", "Spanish Super Cup"],
  );
  const results = $derived(
    es
      ? ["Gana el Zaragoza", "Empate", "Gana el Barça"]
      : ["Zaragoza win", "Draw", "Barcelona win"],
  );
  const dates = $derived(
    new Intl.DateTimeFormat(language, { dateStyle: "long", timeZone: "UTC" }),
  );
  const visible = $derived(filterGames(competition, result));
  const cells = $derived(
    years.map((year) => ({
      year,
      items: visible.filter((g) => g.endYear === year),
    })),
  );
  const current = $derived(
    visible.find((g) => g.id === selected) ?? visible[0],
  );
  const index = $derived(visible.indexOf(current));
  const season = $derived(
    current ? visible.filter((g) => g.endYear === current.endYear) : [],
  );
  function reset() {
    competition = -1;
    result = -1;
    selected = "27328";
  }
  function step(delta: number) {
    const game = visible[index + delta];
    if (game) selected = game.id;
  }
  function pick(event: MouseEvent, items: typeof visible) {
    const hit =
      event.target instanceof Element
        ? event.target.closest("[data-match]")?.getAttribute("data-match")
        : null;
    const pos = items.indexOf(current);
    selected = hit ?? items[(pos + 1) % items.length].id;
  }
  function navigate(event: KeyboardEvent) {
    const delta =
      event.key === "ArrowLeft" ? -1 : event.key === "ArrowRight" ? 1 : 0;
    if (!delta) return;
    event.preventDefault();
    const next = visible[index + delta];
    if (!next) return;
    selected = next.id;
    const grid = (event.currentTarget as HTMLElement).parentElement;
    grid
      ?.querySelector<HTMLButtonElement>('[data-year="' + next.endYear + '"]')
      ?.focus();
  }
  function hover(event: PointerEvent) {
    if (event.pointerType !== "mouse" || !(event.target instanceof Element))
      return;
    const id = event.target.closest("[data-match]")?.getAttribute("data-match");
    if (id) selected = id;
  }
</script>

<section id="explorer" aria-labelledby="explorer-title">
  <h2 id="explorer-title">
    {es ? "Explora los enfrentamientos" : "Explore the matches"}
  </h2>
  <div class="editorial-grid">
    <div
      class="grid-item chart"
      style="--column-span:4;--wide-column-start:5;--wide-column-span:8"
    >
      <div class="filters">
        <select
          aria-label={es ? "Competición" : "Competition"}
          bind:value={competition}
        >
          <option value={-1}>
            {es ? "Competiciones" : "All competitions"}
          </option>
          {#each tournaments as name, i (name)}<option value={i}>
              {name}
            </option>{/each}
        </select>
        <select aria-label={es ? "Resultado" : "Result"} bind:value={result}>
          <option value={-1}>{es ? "Resultados" : "All results"}</option>
          {#each results as name, i (name)}<option value={i}>
              {name}
            </option>{/each}
        </select>
        <button onclick={reset} class="reset-button">
          <svg
            width="16"
            height="16"
            viewBox="0 0 24 24"
            fill="none"
            stroke="currentColor"
            stroke-width="1.7"
            stroke-linecap="round"
            stroke-linejoin="round"
            aria-hidden="true"
          >
            <path d="M3 11a9 9 0 1 1 2.8 7" />
            <path d="M3 4v7h7" />
          </svg>
          {es ? "Restablecer" : "Reset"}
        </button>
      </div>
      <p class="axis">
        {es ? "Año de finalización de la temporada" : "Year the season ended"}
      </p>
      <div class="matrix">
        <span></span>
        {#each years.slice(0, 10) as year (year)}<span>{year % 10}</span>{/each}
        {#each cells as cell (cell.year)}
          {#if cell.year % 10 === 0}<span class="decade">{cell.year}</span>{/if}
          {#if cell.items.length}
            <button
              class="cell"
              data-year={cell.year}
              tabindex={current?.endYear === cell.year ? 0 : -1}
              onkeydown={navigate}
              aria-label={cell.items[0].season.replace("-", "/") +
                " · " +
                cell.items.length +
                (cell.items.length === 1
                  ? es
                    ? " partido"
                    : " match"
                  : es
                    ? " partidos"
                    : " matches")}
              aria-pressed={current?.endYear === cell.year}
              onpointermove={hover}
              onclick={(event) => pick(event, cell.items)}
            >
              {#each cell.items as game (game.id)}
                <span
                  data-match={game.id}
                  aria-hidden="true"
                  class="mark"
                  class:special={game.special}
                  class:chosen={game.id === current?.id}
                  style:left={`calc(50% + ${game.offset.x} * var(--pitch))`}
                  style:top={`calc(50% + ${game.offset.y} * var(--pitch))`}
                >
                  <span
                    class={"symbol shape" +
                      game.shape +
                      " result" +
                      game.result}
                  ></span>
                </span>
              {/each}
            </button>
          {:else}<span></span>{/if}
        {/each}
      </div>
      <div class="legend">
        {#each tournaments as name, i (name)}<span>
            <i class={"symbol shape" + i}></i>{name}
          </span>{/each}
        <span><i class="outline"></i>{es ? "Destacado" : "Highlight"}</span>
      </div>
    </div>
    <div class="grid-item details" style="--column-span:4;--wide-column-span:4">
      <div class="controls">
        <button
          aria-label={es ? "Partido anterior" : "Previous match"}
          disabled={index <= 0}
          onclick={() => step(-1)}
        >
          ←
        </button>
        <span>
          {es ? "Partido" : "Match"}
          {index + 1}
          {es ? "de" : "of"}
          {visible.length}
        </span>
        <button
          aria-label={es ? "Partido siguiente" : "Next match"}
          disabled={index >= visible.length - 1}
          onclick={() => step(1)}
        >
          →
        </button>
      </div>
      <div aria-live="polite" aria-atomic="true" class="card">
        {#if current}
          <time datetime={current.date}>
            {dates.format(new Date(current.date))}
          </time>
          <div class="score">
            <span>{clubName(current.homeClubId)}</span><strong>
              {current.homeGoals}–{current.awayGoals}
            </strong><span>{clubName(current.awayClubId)}</span>
          </div>
          <p>
            {tournaments[current.shape]} · {es
              ? current.round
              : translatedRound(current.round)}
          </p>
          <p>
            {es ? "Temporada" : "Season"}
            {current.season.replace("-", "/")}
          </p>
          <MatchGoals
            matchId={current.id}
            {language}
            homeName={clubName(current.homeClubId)}
            awayName={clubName(current.awayClubId)}
          />
          {#if current.episode}
            <a href={"#" + current.episode.id} onclick={openStory}>
              {stories[language][current.episode.id][0]} ↑
            </a>
          {:else if current.id === "1034"}
            <p>
              {es
                ? "Primer encuentro del archivo."
                : "First match in the archive."}
            </p>
          {:else if current.special}
            <p>
              {es
                ? "Una de las dos victorias por ocho goles de diferencia."
                : "One of two wins by an eight-goal margin."}
            </p>
          {/if}
        {:else}
          <p>
            {es
              ? "Ningún partido coincide con los filtros."
              : "No matches found."}
          </p>
        {/if}
      </div>
      {#if season.length > 1}
        <p class="season-label">
          {es ? "Partidos de esta temporada" : "Matches this season"}
        </p>
        <div
          class="choices"
          role="group"
          aria-label={es ? "Partidos de la temporada" : "Matches that season"}
        >
          {#each season as game, i (game.id)}
            <button
              aria-pressed={game.id === current.id}
              aria-label={dates.format(new Date(game.date))}
              onclick={() => (selected = game.id)}
            >
              {i + 1}
            </button>
          {/each}
        </div>
      {/if}
    </div>
  </div>
</section>

<style>
  section {
    padding-block: var(--space-6);
    scroll-margin-top: 4rem;
    font-size: var(--font-size-interface);
  }
  h2 {
    font: 700 var(--font-size-section)/1.1 var(--font-display);
    text-align: center;
    margin: 0 0 2rem;
  }
  .chart {
    container-type: inline-size;
  }
  button,
  select {
    font: inherit;
    color: inherit;
    background: var(--color-background);
    border: 0;
    cursor: pointer;
    padding: 0;
    min-width: 0;
  }
  button:focus-visible,
  select:focus-visible {
    outline: 2px solid var(--color-focus);
    outline-offset: 1px;
  }
  .filters {
    display: grid;
    grid-template-columns: 1fr 1fr auto;
    gap: 0.65rem;
    align-items: center;
  }
  select {
    width: 100%;
    height: 2.75rem;
    border-bottom: 1px solid var(--color-border-informative);
  }
  a {
    color: var(--color-link);
    text-decoration: underline;
    text-underline-offset: 0.2em;
  }
  .filters .reset-button {
    display: inline-flex;
    align-items: center;
    justify-content: center;
    gap: 0.4rem;
    min-height: 2.75rem;
    padding: 0 0.5rem;
    border: 0;
    background: transparent;
    color: var(--color-editorial-accent);
    font-size: 1em;
    font-weight: 400;
    text-decoration: none;
    text-underline-offset: 0.25em;
    text-decoration-thickness: 1px;
    white-space: nowrap;
  }

  .reset-button svg {
    flex-shrink: 0;
  }

  @media (hover: hover) {
    .filters .reset-button:hover {
      text-decoration-line: underline;
    }
  }

  @container (max-width: 32rem) {
    .filters .reset-button {
      padding-inline: 0.25rem;
      gap: 0.25rem;
    }

    .reset-button svg {
      display: none;
    }
  }

  p {
    margin: 0;
  }
  .axis {
    margin: 1rem 0 0.4rem;
    color: var(--color-text-secondary);
  }
  .matrix {
    --pitch: min(15px, calc((100cqw - 43px) / 34));
    display: grid;
    grid-template-columns: 43px repeat(10, minmax(0, 1fr));
    grid-auto-rows: clamp(28px, 8cqw, 52px);
    font-size: clamp(12px, 2.4cqw, 15px);
    color: var(--color-text-secondary);
  }
  .matrix > span {
    align-self: center;
    text-align: center;
  }
  .matrix > .decade {
    text-align: left;
  }
  .cell {
    position: relative;
    background: transparent;
  }
  .mark {
    position: absolute;
    transform: translate(-50%, -50%);
    width: var(--pitch);
    height: var(--pitch);
    display: grid;
    place-items: center;
  }
  .symbol,
  .outline {
    display: inline-block;
    width: 0.62em;
    height: 0.62em;
    background: currentColor;
  }
  .mark .symbol {
    font-size: var(--pitch);
  }
  .shape0,
  .outline {
    border-radius: 50%;
  }
  .shape1 {
    transform: rotate(45deg) scale(0.91);
  }
  .shape2 {
    clip-path: polygon(50% 0, 100% 100%, 0 100%);
    transform: scale(1.14);
  }
  .result0 {
    color: var(--color-club-zaragoza);
  }
  .result1 {
    color: var(--color-draw);
  }
  .result2 {
    color: var(--color-club-barcelona);
  }
  .special::after,
  .chosen::after {
    content: "";
    position: absolute;
    inset: 0;
    border: 1px solid var(--color-heading);
    border-radius: 50%;
  }
  .chosen {
    z-index: 1;
    transform: translate(-50%, -50%) scale(1.5);
    background: var(--color-background);
    border-radius: 50%;
  }
  .chosen::after {
    border-color: var(--color-editorial-accent);
  }
  .legend,
  .legend span,
  .choices,
  .controls,
  .score {
    display: flex;
    align-items: center;
  }
  .legend {
    flex-wrap: wrap;
    gap: 0.3rem 1rem;
    margin-top: 0.55rem;
    font-size: var(--font-size-label);
  }
  .legend span {
    gap: 0.4rem;
  }
  .outline {
    background: transparent;
    border: 1px solid currentColor;
  }
  .details {
    align-self: center;
    min-height: 21rem;
  }
  .controls {
    justify-content: space-between;
    border-block: 1px solid var(--color-border);
    margin-bottom: 1rem;
  }
  .controls button,
  .choices button {
    height: 2.75rem;
    width: 2.75rem;
  }
  .controls button {
    font-size: 1.4rem;
  }
  button:disabled {
    opacity: 0.35;
    cursor: default;
  }
  .card {
    min-height: 13rem;
  }
  .score {
    gap: 0.65rem;
    font-weight: 700;
    line-height: 1.15;
    margin: 0.7rem 0;
  }
  strong {
    font: 700 clamp(2.5rem, 5vw, 4rem)/1 var(--font-display);
    white-space: nowrap;
  }
  a {
    display: inline-block;
    margin-top: 0.7rem;
  }
  .season-label {
    margin: 1rem 0 0.35rem;
    font-size: var(--font-size-label);
    color: var(--color-text-secondary);
    line-height: 1.35;
  }
  .choices button[aria-pressed="true"] {
    background: var(--color-heading);
    color: var(--color-background);
    border-radius: 50%;
  }
  @media (min-width: 64rem) {
    .details {
      grid-row: 1;
      grid-column: 1 / span 4;
    }
    .chart {
      grid-row: 1;
    }
  }
  @media (max-width: 25rem) {
    .filters {
      font-size: 0.79rem;
      gap: 0.35rem;
    }
  }
  @media (min-width: 64rem) {
    .details,
    .chart {
      align-self: start;
    }
  }

  /* PF01: selectores planos */
  .filters select {
    -webkit-appearance: none;
    appearance: none;
    border: 0;
    border-radius: 0;
    border-bottom: 1px solid var(--color-border-informative);
    box-shadow: none;
    background-color: transparent;
    background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='12' height='8' viewBox='0 0 12 8'%3E%3Cpath d='M1 1L6 6L11 1' fill='none' stroke='%23332e28' stroke-width='1.3'/%3E%3C/svg%3E");
    background-repeat: no-repeat;
    background-position: right 0.2rem center;
    background-size: 0.65rem auto;
    padding-inline-start: 0;
    padding-inline-end: 1.15rem;
    min-width: 0;
  }
</style>
