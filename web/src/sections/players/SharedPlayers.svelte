<script lang="ts">
  import { onMount } from "svelte";
  import type { Language } from "@app/language";
  import players from "@data/sharedPlayers.json";

  let { language }: { language: Language } = $props();
  const es = $derived(language === "es");
  const scorers = players.filter((p) => p.zGoals && p.bGoals);
  const first = players[0];
  let selected = $state(first.id);
  let initialHighlight = $state(true);
  let hoveredShirt = $state<string | null>(null);
  let pinnedShirt = $state<string | null>(null);

  const activeShirt = $derived(
    hoveredShirt ?? pinnedShirt ?? (initialHighlight ? first.id : null),
  );

  function chooseShirt(id: string) {
    initialHighlight = false;
    pinnedShirt = id;
    selected = id;
  }

  $effect(() => {
    if (selected !== first.id) {
      initialHighlight = false;
    }
  });
  const current = $derived(players.find((p) => p.id === selected) ?? first);
  const max = Math.max(...players.flatMap((p) => [p.zMatches, p.bMatches]));
  let grid: HTMLDivElement;
  let stage = $state(0);

  onMount(() => {
    function update() {
      const box = grid.getBoundingClientRect();
      const height = window.innerHeight;
      const travel = height + box.height;
      const remaining = Math.max(
        0,
        document.documentElement.scrollHeight - height - window.scrollY,
      );
      const visibleTravel = height - box.top;
      const available = Math.max(1, visibleTravel + remaining);
      const progress = visibleTravel / Math.min(travel, available / 0.53);
      const entrance = Math.min(1, Math.max(0, progress / 0.29));
      grid.style.setProperty("--entrance", String(entrance));
      stage = progress >= 0.46 ? 2 : progress >= 0.31 ? 1 : 0;
    }
    update();
    window.addEventListener("scroll", update, { passive: true });
    window.addEventListener("resize", update);
    return () => {
      window.removeEventListener("scroll", update);
      window.removeEventListener("resize", update);
    };
  });
</script>

<section aria-labelledby="both-title">
  <h2 id="both-title">{es ? "Las dos camisetas" : "Both shirts"}</h2>
  <div class="spread">
    <div class="copy">
      <p>
        {es
          ? "A lo largo de la historia, 25 futbolistas han defendido ambos escudos en estos enfrentamientos."
          : "Over the years, 25 players have represented both clubs in these encounters."}
      </p>
      <p>
        {es
          ? "Ninguno lo hizo tantas veces como"
          : "None did so more often than"}
        <span class:initial-highlight={initialHighlight}>{first.name}</span>.
        {es
          ? "Disputó siete partidos como zaragocista y quince como azulgrana."
          : "He played seven matches for Zaragoza and fifteen for Barcelona."}
      </p>
      <p>
        <strong>
          {es
            ? "Solo cinco marcaron con las dos camisetas."
            : "Only five scored for both sides."}
        </strong>
      </p>
    </div>
    <div
      class="shirts"
      bind:this={grid}
      class:changed={stage >= 1}
      class:highlight={stage === 2}
    >
      {#each players as player, i (player.id)}
        <button
          type="button"
          class:chosen={activeShirt === player.id}
          class:shirtSelected={pinnedShirt === player.id &&
            activeShirt === player.id}
          aria-label={player.name}
          style:--row={Math.floor(i / 5)}
          style:--shirt-share={player.zMatches === player.bMatches
            ? "0.5"
            : player.zMatches > player.bMatches
              ? "1"
              : "0"}
          onpointerenter={(event) => {
            if (event.pointerType !== "mouse") return;
            if (player.id !== first.id) initialHighlight = false;
            hoveredShirt = player.id;
            selected = player.id;
          }}
          onpointerleave={(event) => {
            if (event.pointerType !== "mouse") return;
            initialHighlight = false;
            hoveredShirt = null;
            if (pinnedShirt !== null) selected = pinnedShirt;
          }}
          aria-pressed={activeShirt === player.id}
          onclick={() => chooseShirt(player.id)}
        >
          <svg
            aria-hidden="true"
            viewBox="0 0 64 58"
            class:both={player.zGoals > 0 && player.bGoals > 0}
            style:--delay={i * 16 + "ms"}
          >
            <defs>
              <clipPath id={"shirt-" + player.id}>
                <path
                  d="M22 3 Q32 14 42 3 L53 7 63 21 51 29 47 24 48 55 16 55 17 24 13 29 1 21 11 7Z"
                />
              </clipPath>
            </defs>
            <g clip-path={"url(#shirt-" + player.id + ")"}>
              <rect width="64" height="58" fill="#fff" />
              <g class="stripes">
                <rect
                  width="64"
                  height="58"
                  fill="var(--color-club-barcelona)"
                />
                <path
                  stroke="var(--color-club-zaragoza)"
                  stroke-width="8"
                  d="M8 0V58M24 0V58M40 0V58M56 0V58"
                />
              </g>
              <rect class="white-panel" width="64" height="58" fill="white" />
              <path
                d="M19 1 Q32 19 45 1M1 17L15 26M49 26L63 17"
                fill="none"
                stroke="var(--color-club-zaragoza)"
                stroke-width="3"
              />
            </g>
            <path
              d="M22 3 Q32 14 42 3 L53 7 63 21 51 29 47 24 48 55 16 55 17 24 13 29 1 21 11 7Z"
              fill="none"
              stroke="var(--color-club-zaragoza)"
              stroke-width="1.5"
              stroke-linejoin="round"
            />
          </svg>
        </button>
      {/each}
      <p class="shirts-caption">
        {es
          ? "De más a menos partidos, de izquierda a derecha y de arriba abajo."
          : "Most to fewest matches, from left to right and top to bottom."}
      </p>
    </div>
  </div>
  <div class="info">
    <div class="names">
      {#each scorers as p (p.id)}
        <button
          type="button"
          aria-pressed={activeShirt === p.id}
          onclick={() => chooseShirt(p.id)}
        >
          {p.name}
        </button>
      {/each}
    </div>
    <select
      aria-label={es
        ? "Elegir entre los 25 jugadores"
        : "Choose from all 25 players"}
      value={selected}
      onchange={(event) => chooseShirt(event.currentTarget.value)}
    >
      {#each players as p (p.id)}<option value={p.id}>{p.name}</option>{/each}
    </select>
    <div aria-live="polite" aria-atomic="true">
      <div class="duel">
        {#each [{ club: "Zaragoza", games: current.zMatches, goals: current.zGoals, years: current.zYears }, { club: "Barcelona", games: current.bMatches, goals: current.bGoals, years: current.bYears }] as side (side.club)}
          <div>
            <strong>{side.club}</strong>
            <span>{side.years}</span>
            <p>
              {side.games}
              {es
                ? side.games === 1
                  ? "partido"
                  : "partidos"
                : side.games === 1
                  ? "match"
                  : "matches"}
            </p>
            <i style:width={(side.games / max) * 100 + "%"}></i>
            <b>
              {side.goals}
              {es
                ? side.goals === 1
                  ? "gol"
                  : "goles"
                : side.goals === 1
                  ? "goal"
                  : "goals"}
            </b>
          </div>
        {/each}
      </div>
    </div>
    <small>
      {es
        ? "Años en que disputó este duelo con cada club."
        : "Years in which the player appeared in this fixture for each club."}
    </small>
  </div>
</section>

<style>
  section {
    max-width: 57rem;
    margin: auto;
    padding-block: var(--space-6);
  }
  h2 {
    font: 700 var(--font-size-section)/1.1 var(--font-display);
    text-align: center;
    margin: 0 0 2rem;
  }
  .spread {
    display: grid;
    align-items: center;
    gap: 2rem;
    margin-bottom: 2.5rem;
  }
  .copy {
    max-width: 38ch;
    margin: auto;
  }
  p {
    margin: 0 0 1em;
  }
  p:last-child {
    margin: 0;
  }
  .shirts {
    display: grid;
    grid-template-columns: repeat(5, 1fr);
    gap: clamp(0.2rem, 1.4vw, 1rem);
    width: min(100%, 25rem);
    margin: auto;
  }
  svg {
    display: block;
    width: 100%;
    transition: opacity 0.55s;
  }
  .stripes {
    opacity: 0;
    transition: opacity 0.55s var(--delay);
  }
  .changed .stripes {
    opacity: 1;
  }
  .highlight svg:not(.both) {
    opacity: 0.32;
    transition-delay: 0.32s;
  }

  .white-panel {
    transform-origin: 0 0;
    transform: scaleX(0);
    transition: transform 0.75s ease-in-out;
    pointer-events: none;
  }
  .highlight .white-panel {
    transform: scaleX(0.5);
  }
  @media (hover: hover) and (pointer: fine) {
    .highlight button:hover .white-panel {
      transform: scaleX(var(--shirt-share, 0.5));
    }
  }
  .highlight button:focus-visible .white-panel {
    transform: scaleX(var(--shirt-share, 0.5));
  }

  button,
  select {
    background: transparent;
    color: inherit;
    font: inherit;
    border: 0;
    cursor: pointer;
    padding: 0;
  }
  .shirts button {
    min-width: 0;
    min-height: 44px;
  }
  .shirts button:is(:hover, :focus-visible) svg {
    opacity: 1;
    transition-delay: 0s;
  }

  .chosen {
    box-shadow: 0 2px var(--color-editorial-accent);
  }
  .info {
    max-width: 34rem;
    text-align: center;
    margin: auto;
    font-size: var(--font-size-interface);
  }
  .names {
    display: flex;
    flex-wrap: wrap;
    justify-content: center;
    gap: 0 1rem;
  }
  .names button {
    min-height: 44px;
  }
  .names button[aria-pressed="true"] {
    color: var(--color-link);
    text-decoration: underline;
    text-underline-offset: 0.3em;
  }
  select {
    font: 700 1.65rem var(--font-display);
    max-width: 100%;
    margin: 0.5rem auto 1rem;
    border-bottom: 1px solid var(--color-border);
    padding: 0.3rem;
  }
  .duel {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 1.5rem;
  }
  .duel > div {
    text-align: left;
    color: var(--color-club-barcelona);
  }
  .duel > div:first-child {
    text-align: right;
    color: var(--color-club-zaragoza);
  }
  .duel span,
  small {
    display: block;
    color: var(--color-text-secondary);
  }
  .duel p {
    margin: 0.5rem 0 0;
  }
  i {
    display: block;
    height: 0.38rem;
    background: currentColor;
    margin: 0.35rem 0;
  }
  .duel > div:first-child i {
    margin-left: auto;
  }
  small {
    margin-top: 1rem;
  }
  @media (min-width: 48rem) {
    .spread {
      grid-template-columns: 1fr 1fr;
      gap: 4rem;
      margin-block: 3rem;
    }
  }
  @media (prefers-reduced-motion: reduce) {
    svg,
    .stripes {
      transition: none;
    }
    .shirts .stripes {
      opacity: 1;
    }
    .shirts .white-panel {
      transition: none;
      transform: scaleX(0.5);
    }
    .shirts svg:not(.both) {
      opacity: 0.32;
    }
  }
  @media (prefers-reduced-motion: no-preference) {
    .shirts button:not(:focus-visible) {
      --appear: clamp(0, calc(var(--entrance, 1) * 2 - var(--row) * 0.25), 1);
      opacity: var(--appear);
      translate: 0 calc((1 - var(--appear)) * 0.85rem);
    }
  }

  .copy {
    font-size: var(--font-size-note);
    line-height: 1.5;
  }

  .shirts-caption {
    grid-column: 1 / -1;
    margin: 0.4rem 0 0;
    font-size: var(--font-size-label);
    line-height: 1.4;
    text-align: center;
    text-wrap: balance;
    color: var(--color-text-secondary);
  }

  @media (width < 46rem) {
    .copy {
      font-size: 0.9375rem;
      line-height: 1.4;
    }

    .shirts-caption {
      font-size: 0.8125rem;
    }
  }

  .initial-highlight {
    text-decoration-line: underline;
    text-decoration-color: var(--color-editorial-accent);
    text-decoration-thickness: 2px;
    text-underline-offset: 0.22em;
    text-decoration-skip-ink: none;
  }

  @media (hover: none), (pointer: coarse) {
    .shirts button.shirtSelected .white-panel {
      transform: scaleX(var(--shirt-share, 0.5));
    }

    .shirts button.shirtSelected svg {
      opacity: 1;
      transition-delay: 0s;
    }
  }

  @media (width < 32rem) {
    .spread {
      margin-bottom: 1.25rem;
    }

    .names {
      column-gap: 0.4rem;
      row-gap: 0;
      justify-content: center;
    }

    .names button {
      flex-basis: 30%;
      min-width: 0;
      min-height: 44px;
      padding-inline: 0;
      line-height: 1.2;
    }
  }
</style>
