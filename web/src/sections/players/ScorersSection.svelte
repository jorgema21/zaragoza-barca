<script lang="ts">
  import type { Language } from "@app/language";
  import scorers from "@data/historicalScorers.json";
  import { clubName } from "@report/data/lastMeeting";

  let { language }: { language: Language } = $props();
  const es = $derived(language === "es");
  const pictures = import.meta.glob<string>(
    "/src/assets/images/players/*.webp",
    {
      eager: true,
      import: "default",
    },
  );
  const teams = ["39", "1"].map((id) => {
    const rows = scorers.filter((row) => row.clubId === id);
    const leader = rows[0];
    return {
      id,
      rows,
      leader,
      image:
        pictures["/src/assets/images/players/" + leader.playerId + ".webp"],
    };
  });
  const max = Math.max(...scorers.map((row) => row.goals));
  import { onMount } from "svelte";
  import { matches } from "@sections/explorer/explorer";
  import goals from "@data/matchGoals.json";
  const groups = teams.map(({ leader, id }) =>
    matches
      .filter((m) =>
        goals.some(
          (g) =>
            g.matchId === m.id &&
            !g.ownGoal &&
            g.player === leader.name &&
            (g.home ? m.homeClubId : m.awayClubId) === id,
        ),
      )
      .map((m) => m.id),
  );
  const dots = matches.map((game) => {
    const team = groups.findIndex((ids) => ids.includes(game.id));
    return { game, team, slot: team < 0 ? -1 : groups[team].indexOf(game.id) };
  });
  let scene: HTMLElement, layer: HTMLElement, block: HTMLElement;
  onMount(() => {
    const explorer = document.querySelector<HTMLElement>("#explorer");
    const matrix = explorer?.querySelector<HTMLElement>(".matrix");
    if (
      !explorer ||
      !matrix ||
      groups.some((ids, i) => ids.length !== teams[i].leader.scoringMatches)
    )
      return;
    const motion = matchMedia(
      "(prefers-reduced-motion:no-preference) and (min-height:36rem)",
    );
    const nodes = Array.from(layer.querySelectorAll("span"));
    const portraits = Array.from(block.querySelectorAll(".portrait"));
    const bars = Array.from(block.querySelectorAll<HTMLElement>("li"));
    const smooth = (x: number) => {
      const a = Math.min(1, Math.max(0, x));
      return a * a * (3 - 2 * a);
    };
    const mix = (a: number, b: number, q: number) => a + (b - a) * q;
    let frame = 0,
      active = false;
    const reset = () => {
      active = false;
      layer.hidden = true;
      explorer.style.removeProperty("--departure");
      explorer.classList.remove("passing");
    };
    const draw = () => {
      frame = 0;
      if (!motion.matches) return;
      const h = innerHeight,
        r = scene.getBoundingClientRect();
      const end = block.getBoundingClientRect();
      if (end.bottom < 0 || r.top > h) {
        if (active) reset();
        block.style.removeProperty("--show");
        block.style.removeProperty("--headline");
        return;
      }
      const p = (h - r.top) / h;
      block.style.setProperty("--headline", String(smooth((p - 0.98) / 0.2)));
      const reveal = smooth((p - 1.18) / 0.26);
      block.style.setProperty("--show", String(reveal));
      const tops = bars.map((b) => b.getBoundingClientRect().top);
      bars.forEach((b, i) =>
        b.style.setProperty(
          "--grow",
          String(smooth((h - tops[i]) / (h * 0.23))),
        ),
      );
      if (p <= 0 || p >= 1.51) {
        if (active) reset();
        return;
      }
      const grid = matrix.getBoundingClientRect();
      const bounds = portraits.map((el) => el.getBoundingClientRect());
      const stacked = Math.abs(bounds[0].top - bounds[1].top) > 1;
      const seen = new Set(
        Array.from(
          matrix.querySelectorAll<HTMLElement>("[data-match]"),
          (m) => m.dataset.match,
        ),
      );
      const pitch =
        matrix.querySelector(".mark")?.getBoundingClientRect().width || 10;
      const cells = Array.from(matrix.children, (el) =>
        el.getBoundingClientRect(),
      );
      const center = smooth(p / 0.4),
        spotlight = smooth((p - 0.38) / 0.18),
        travel = smooth((p - 0.58) / 0.44),
        land = smooth((p - 0.95) / 0.33);
      const step = Math.min(23, innerWidth * 0.049);
      const zoom = Math.min(1, (h * 0.68) / grid.height);
      active = true;
      layer.hidden = false;
      explorer.classList.add("passing");
      explorer.style.setProperty("--departure", String(1 - smooth(p / 0.24)));
      dots.forEach(({ game, team, slot }, i) => {
        const yr = game.endYear - 1940;
        const cell = cells[12 + 11 * Math.floor(yr / 10) + (yr % 10)];
        const x = cell.left + cell.width / 2 + game.offset.x * pitch;
        const y = cell.top + cell.height / 2 + game.offset.y * pitch;
        const node = nodes[i];
        let cx = mix(
          x,
          innerWidth / 2 + (x - grid.left - grid.width / 2) * zoom,
          center,
        );
        let cy = mix(
          y + h - r.top,
          h * 0.51 + (y - grid.top - grid.height / 2) * zoom,
          center,
        );
        let alpha = seen.has(game.id) ? 1 : center;
        if (team >= 0) {
          const target = bounds[team];
          cx = mix(
            cx,
            target.left + target.width / 2 + ((slot % 4) - 1.5) * step,
            travel,
          );
          cy = mix(
            cy,
            mix(
              h * 0.46 + (stacked ? (team === 0 ? 2 : -2) * step : 0),
              target.top + target.height / 2,
              land,
            ) +
              (Math.floor(slot / 4) - 0.5) * step,
            travel,
          );
          alpha *= 1 - smooth((p - 1.02) / 0.18);
        } else alpha *= 1 - smooth((p - 0.4) / 0.27);
        node.style.opacity = String(alpha);
        node.style.transform =
          "translate3d(" +
          cx +
          "px," +
          cy +
          "px,0) translate(-50%,-50%) scale(" +
          mix(
            pitch * 0.062,
            team < 0 ? 0.65 : Math.min(1.25, step * 0.065),
            spotlight,
          ) +
          ")";
      });
      layer.style.setProperty("--tint", spotlight * 100 + "%");
    };
    function schedule() {
      if (!frame) frame = requestAnimationFrame(draw);
    }
    function setup() {
      scene.style.height = motion.matches ? "55svh" : "0";
      if (!motion.matches) {
        reset();
        block.style.removeProperty("--show");
        block.style.removeProperty("--headline");
        bars.forEach((b) => b.style.removeProperty("--grow"));
      }
      schedule();
    }
    const observer = new ResizeObserver(schedule);
    [matrix, block, document.body].forEach((el) => observer.observe(el));
    setup();
    motion.addEventListener("change", setup);
    window.addEventListener("scroll", schedule, { passive: true });
    window.addEventListener("resize", schedule);
    return () => {
      reset();
      cancelAnimationFrame(frame);
      observer.disconnect();
      motion.removeEventListener("change", setup);
      window.removeEventListener("scroll", schedule);
      window.removeEventListener("resize", schedule);
    };
  });
</script>

<div bind:this={scene} aria-hidden="true">
  <div class="flight" bind:this={layer} hidden>
    {#each dots as d (d.game.id)}
      <span
        class={"r" + d.game.result}
        class:murillo={d.team === 0}
        class:messi={d.team === 1}
      >
        <em class={"f" + d.game.shape}></em>
      </span>
    {/each}
  </div>
</div>
<section bind:this={block} aria-labelledby="scorers-title">
  <h2 id="scorers-title">{es ? "Los máximos goleadores" : "Top scorers"}</h2>
  <p class="scorers-subtitle">
    {es ? "Marcaron en 8 partidos cada uno" : "They each scored in 8 matches"}
  </p>
  <div class="duo">
    {#each teams as team (team.id)}
      <div class:blue={team.id === "39"}>
        <div class="portrait">
          {#if team.image}
            <img
              src={team.image}
              alt=""
              loading="lazy"
              width="1920"
              height="1080"
            />
          {/if}
        </div>
        <h3>{team.leader.name}</h3>
        <span class="club-accessible">{clubName(team.id)}</span>
        <p><strong>{team.leader.goals}</strong> {es ? "goles" : "goals"}</p>
      </div>
    {/each}
  </div>
  <div class="duo ranks">
    {#each teams as team (team.id)}
      <div class:blue={team.id === "39"}>
        <h3><span class="club-accessible">{clubName(team.id)}</span></h3>
        <ul>
          {#each team.rows as row (row.playerId)}
            <li>
              <div class="label">
                <span>{row.name}</span><small>
                  {row.firstYear === row.lastYear
                    ? row.firstYear
                    : row.firstYear + "–" + row.lastYear}
                </small>
              </div>
              <div class="track">
                <i
                  aria-hidden="true"
                  style:width={(row.goals / max) * 100 + "%"}
                ></i><b>{row.goals}</b>
              </div>
            </li>
          {/each}
        </ul>
      </div>
    {/each}
  </div>

  <p class="scorers-note">
    {es
      ? "Los años indican cuándo marcó cada jugador su primer y último gol en estos enfrentamientos."
      : "The years indicate when each player scored their first and last goals in these meetings."}
  </p>
</section>

<style>
  @media (prefers-reduced-motion: no-preference) and (min-height: 36rem) {
    :global(#explorer) {
      min-block-size: 100dvh;
    }
  }
  section {
    padding-block: var(--space-6);
    text-align: center;
    font-size: var(--font-size-interface);
  }
  h2 {
    font: 700 var(--font-size-section)/1.1 var(--font-display);
    margin: 0 0 2rem;
  }
  .duo {
    display: grid;
    grid-template-columns: repeat(2, minmax(0, 1fr));
    gap: clamp(1rem, 4vw, 4rem);
    max-width: 60rem;
    margin: auto;
  }
  .duo > div {
    --ink: var(--color-club-barcelona);
  }
  .duo > .blue {
    --ink: var(--color-club-zaragoza);
  }
  .portrait {
    aspect-ratio: 16/9;
    background: transparent;
  }
  img {
    width: 100%;
    height: 100%;
    display: block;
    object-fit: contain;
  }
  h3 {
    margin: 1rem 0 0.25rem;
    color: var(--ink);
    font: 700 clamp(1.7rem, 4vw, 3rem)/1 var(--font-display);
  }
  p {
    margin: 0.5rem 0;
    color: var(--ink);
  }
  strong {
    font: 700 clamp(3rem, 7vw, 5.5rem)/1 var(--font-display);
    font-variant-numeric: lining-nums;
  }
  .ranks {
    font-size: clamp(0.8125rem, 1.5vw, 1rem);
  }
  .ranks h3 {
    font: inherit;
    font-weight: 700;
    padding-bottom: 0.6rem;
    border-bottom: 1px solid var(--color-border);
  }
  ul {
    padding: 0;
    margin: 0;
    list-style: none;
  }
  li {
    padding-top: 0.85rem;
    line-height: 1.25;
    text-align: left;
  }
  .label {
    display: flex;
    flex-direction: column;
    justify-content: flex-end;
    min-height: 3.85em;
  }
  small {
    color: var(--color-text-secondary);
    font-size: max(0.78rem, 0.88em);
    white-space: nowrap;
  }
  .track {
    display: flex;
    gap: 0.4rem;
    align-items: center;
    padding-inline-end: calc(2ch + 0.4rem);
    font-variant-numeric: tabular-nums;
  }
  i {
    flex: none;
    background: var(--ink);
    height: 0.35rem;
  }
  b {
    color: var(--ink);
  }
  .blue .track {
    flex-direction: row-reverse;
    padding-inline: calc(2ch + 0.4rem) 0;
  }
  .blue .label {
    text-align: right;
  }
  @media (min-width: 46rem) {
    .label {
      min-height: 0;
      flex-direction: row;
      align-items: baseline;
      justify-content: flex-start;
      gap: 0.55rem;
    }
    .blue .label {
      flex-direction: row-reverse;
    }
  }

  .club-accessible {
    position: absolute;
    width: 1px;
    height: 1px;
    overflow: hidden;
    clip-path: inset(50%);
    white-space: nowrap;
  }
  :global(#explorer.passing) {
    opacity: var(--departure);
  }
  :global(#explorer.passing .mark) {
    opacity: 0;
  }
  .flight {
    position: fixed;
    inset: 0;
    pointer-events: none;
    z-index: 3;
    overflow: clip;
  }
  .flight span {
    position: absolute;
    left: 0;
    top: 0;
    width: 10px;
    height: 10px;
    --base: var(--color-draw);
    --player: var(--base);
  }
  .flight .r0 {
    --base: var(--color-club-zaragoza);
  }
  .flight .r2 {
    --base: var(--color-club-barcelona);
  }
  .flight .murillo {
    --player: var(--color-club-zaragoza);
  }
  .flight .messi {
    --player: var(--color-club-barcelona);
  }
  .flight em {
    display: block;
    width: 100%;
    height: 100%;
    background: color-mix(in srgb, var(--player) var(--tint), var(--base));
  }
  .f0 {
    border-radius: 50%;
  }
  .f1 {
    transform: rotate(45deg) scale(0.91);
  }
  .f2 {
    clip-path: polygon(50% 0, 100% 100%, 0 100%);
    transform: scale(1.14);
  }
  .duo:not(.ranks),
  .track i {
    transform-origin: left;
    transform: scaleX(var(--grow, 1));
  }
  .blue .track i {
    transform-origin: right;
  }
  .track b {
    opacity: var(--grow, 1);
  }
  h2 {
    opacity: var(--headline, 1);
  }
  @media (width < 46rem) {
    h2 {
      margin-bottom: 1.15rem;
    }
    .duo:not(.ranks) {
      grid-template-columns: minmax(0, 1fr);
      gap: 1rem;
    }
    .duo:not(.ranks) > .blue {
      order: 1;
    }
    .portrait {
      width: 100%;
      margin-inline: auto;
    }
    .duo:not(.ranks) > div {
      display: grid;
      grid-template-columns: minmax(0, 1fr) auto;
      align-items: baseline;
      column-gap: 0.75rem;
      row-gap: 0.45rem;
      width: 100%;
      margin-inline: auto;
    }
    .duo:not(.ranks) .portrait {
      grid-column: 1 / -1;
      width: 100%;
      margin: 0;
      align-self: start;
    }
    .duo:not(.ranks) h3 {
      margin: 0;
      justify-self: start;
      text-align: left;
    }
    .duo:not(.ranks) p {
      margin: 0;
      justify-self: end;
      white-space: nowrap;
    }
    .duo:not(.ranks) strong {
      font-size: 2.65rem;
    }
    .ranks h3 {
      margin: 0;
      padding-bottom: 0;
    }
    .ranks li {
      padding-top: 0.65rem;
    }
    @supports (grid-template-rows: subgrid) {
      .ranks {
        grid-template-rows: auto repeat(12, auto);
        row-gap: 0;
      }
      .ranks > div {
        display: grid;
        grid-row: 1 / -1;
        grid-template-rows: subgrid;
      }
      .ranks ul {
        display: grid;
        grid-row: 2 / -1;
        grid-template-rows: subgrid;
      }
      .ranks li {
        display: flex;
        flex-direction: column;
        justify-content: flex-end;
      }
      .ranks .label {
        min-height: 0;
      }
    }
  }

  #scorers-title {
    margin-bottom: 0.4rem;
  }

  .scorers-subtitle {
    margin: 0 auto 1.75rem;
    color: var(--color-text-secondary);
    font-size: var(--font-size-note);
    font-weight: 400;
    line-height: 1.4;
    text-align: center;
    opacity: var(--headline, 1);
  }

  .duo.ranks {
    margin-top: 2rem;
  }

  @media (width < 46rem) {
    .scorers-subtitle {
      font-size: 0.9375rem;
      margin-bottom: 1.15rem;
    }

    .duo.ranks {
      margin-top: 1.25rem;
    }
  }

  .scorers-note {
    max-width: 62ch;
    margin: 1.5rem auto 0;
    font-size: var(--font-size-label);
    line-height: 1.4;
    text-align: center;
    text-wrap: balance;
    color: var(--color-text-secondary);
  }
</style>
