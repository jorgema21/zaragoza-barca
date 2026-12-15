<script lang="ts">
  import type { Language } from "@app/language";
  import { clubName } from "@report/data/lastMeeting";
  import matches from "@data/currentForm.json";

  let { language }: { language: Language } = $props();
  const es = $derived(language === "es");
  const dates = $derived(
    new Intl.DateTimeFormat(language, {
      day: "numeric",
      month: "short",
      timeZone: "UTC",
    }),
  );
  function competition(name: string, spanish: boolean) {
    if (name === "Primera División") return spanish ? "Liga" : "La Liga";
    if (name === "Liga de Campeones" && !spanish) return "Champions League";
    return name;
  }
  // Converted penalties only, in home–away order.
  const penalties: Record<string, [number, number] | undefined> = {
    "2026-11-28|Alcorcón|Zaragoza": [1, 1],
    "2026-12-02|Barcelona|Atlético de Madrid": [1, 0],
    "2026-12-12|Málaga|Barcelona": [0, 1],
  };
  const teams = ["39", "1"].map((id) => {
    const games = matches.filter((g) => g.clubId === id);
    let gf = 0,
      gc = 0,
      pf = 0,
      pc = 0;
    for (const g of games) {
      const [home, away] = penalties[[g.date, g.home, g.away].join("|")] ?? [
        0, 0,
      ];
      gf += g.atHome ? g.homeGoals : g.awayGoals;
      gc += g.atHome ? g.awayGoals : g.homeGoals;
      pf += g.atHome ? home : away;
      pc += g.atHome ? away : home;
    }
    return {
      id,
      games,
      series: [
        { key: "for", total: gf, pens: pf },
        { key: "against", total: gc, pens: pc },
      ],
    };
  });
  const maximum = Math.max(
    1,
    ...teams.flatMap((t) => t.series.map((row) => row.total)),
  );
</script>

<section aria-labelledby="form-title">
  <h2 id="form-title">{es ? "¿Cómo llegan?" : "Recent form"}</h2>
  <p>
    {es
      ? "El Zaragoza llega al reencuentro con un solo gol encajado en sus últimos cinco partidos oficiales. El Barça, con cinco victorias consecutivas y 19 goles a favor."
      : "Zaragoza head into the reunion having conceded just one goal in their last five competitive matches. Barça arrive with five consecutive wins and 19 goals scored."}
  </p>
  <div class="pyramid">
    {#each ["for", "against"] as key, index (key)}
      <div class="metric">
        <span class="caption">
          {key === "for"
            ? es
              ? "A favor"
              : "Scored"
            : es
              ? "En contra"
              : "Conceded"}
        </span>
        {#each teams as team (team.id)}
          {@const row = team.series[index]}
          <div class="lane" class:blue={team.id === "39"}>
            <span class="accessible">
              {clubName(team.id)} · {row.total}
              {es ? "goles en total" : "goals in total"}, {row.pens}
              {es ? "de penalti" : "from penalties"}
            </span>
            <div
              class="measure"
              aria-hidden="true"
              style:width={(row.total / maximum) * 100 + "%"}
            >
              {#if row.pens > 0}
                <i
                  class="hatch"
                  style:width={(row.pens / row.total) * 100 + "%"}
                >
                  {#if row.pens < row.total}<span>{row.pens}</span>{/if}
                </i>
              {/if}
              <b>{row.total}</b>
            </div>
          </div>
        {/each}
      </div>
    {/each}
  </div>
  <div class="penalty-key">
    <i class="hatch" aria-hidden="true"></i>{es
      ? "De penalti"
      : "From penalties"}
  </div>
  <div class="pair">
    {#each teams as team (team.id)}
      <article class:blue={team.id === "39"}>
        <h3>{clubName(team.id)}</h3>
        <ol>
          {#each team.games as game (game.date)}
            <li>
              <div class="meta">
                <time datetime={game.date}>
                  {dates.format(new Date(game.date))}
                </time>
                · {competition(game.competition, es)}
              </div>
              <div class="score">
                <span class:own={game.atHome}>{game.home}</span>
                <strong>{game.homeGoals}–{game.awayGoals}</strong>
                <span class:own={!game.atHome}>{game.away}</span>
              </div>
            </li>
          {/each}
        </ol>
      </article>
    {/each}
  </div>
</section>

<style>
  section {
    padding-block: var(--space-6);
    max-width: 64rem;
    margin: auto;
    text-align: center;
  }
  h2 {
    font: 700 var(--font-size-section)/1.1 var(--font-display);
    margin: 0;
  }
  p {
    max-width: 48ch;
    margin: 1.5rem auto 2.5rem;
    font-size: var(--font-size-note);
    line-height: 1.5;
    text-wrap: balance;
  }

  @media (width < 48rem) {
    p {
      font-size: 0.9375rem;
      line-height: 1.4;
    }
  }
  .pair {
    display: grid;
    gap: 3rem;
  }
  article {
    --ink: var(--color-club-barcelona);
    font-size: var(--font-size-interface);
    min-width: 0;
  }
  article.blue {
    --ink: var(--color-club-zaragoza);
  }
  h3 {
    margin: 0;
    color: var(--ink);
    font: 700 clamp(1.75rem, 3vw, 2.4rem)/1.15 var(--font-display);
  }
  .pyramid {
    max-width: 54rem;
    margin: 0 auto;
    display: grid;
    row-gap: 1.75rem;
    padding-top: 1.1rem;
    font-size: var(--font-size-interface);
    font-variant-numeric: tabular-nums;
  }
  .metric {
    display: grid;
    grid-template-columns: minmax(0, 1fr) clamp(5.5rem, 15vw, 9rem) minmax(
        0,
        1fr
      );
    align-items: center;
  }
  .caption {
    grid-area: 1/2;
    font-weight: 700;
    color: var(--color-heading);
    text-align: center;
  }
  .lane {
    grid-area: 1/3;
    color: var(--color-club-barcelona);
    padding-right: 2.1em;
  }
  .lane.blue {
    grid-column: 1;
    color: var(--color-club-zaragoza);
    padding: 0 0 0 2.1em;
  }
  .measure {
    position: relative;
    height: 0.92rem;
    background: currentColor;
  }
  .blue .measure {
    margin-left: auto;
  }
  .measure b {
    position: absolute;
    left: calc(100% + 0.35em);
    top: 50%;
    transform: translateY(-50%);
    font-size: 1.08em;
  }
  .blue b {
    left: auto;
    right: calc(100% + 0.35em);
  }
  .hatch {
    background: repeating-linear-gradient(
      135deg,
      currentColor 0 3px,
      var(--color-background) 3px 4.5px
    );
  }
  .measure .hatch {
    position: absolute;
    inset: 0 0 0 auto;
    font-style: normal;
  }
  .blue .hatch {
    right: auto;
    left: 0;
  }
  .hatch span {
    position: absolute;
    left: 50%;
    bottom: calc(100% + 0.18rem);
    transform: translateX(-50%);
    font-size: 0.8125rem;
    line-height: 1.1;
  }
  @media (max-width: 50rem) {
    .pyramid {
      font-size: 0.875rem;
      row-gap: 1.4rem;
    }
    .measure {
      height: 0.78rem;
    }
  }
  .penalty-key {
    display: flex;
    align-items: center;
    justify-content: center;
    gap: 0.45rem;
    color: var(--color-text-secondary);
    font-size: var(--font-size-label);
    margin: 1.5rem auto 2.5rem;
  }
  .penalty-key i {
    width: 1rem;
    height: 0.8rem;
  }
  .accessible {
    position: absolute;
    overflow: hidden;
    clip-path: inset(50%);
    width: 1px;
    height: 1px;
    white-space: nowrap;
  }
  article h3 {
    margin-bottom: 1.25rem;
  }

  ol {
    margin: 0;
    padding: 0;
    list-style: none;
    border-bottom: 1px solid var(--color-border);
  }
  li {
    padding: 0.75rem 0;
    border-top: 1px solid var(--color-border);
  }
  .meta {
    color: var(--color-text-secondary);
  }
  .meta {
    font-size: var(--font-size-label);
  }
  .score {
    display: grid;
    grid-template-columns: 1fr 3.6rem 1fr;
    gap: 0.45rem;
    align-items: center;
    margin-top: 0.25rem;
    line-height: 1.2;
  }
  .score span:first-child {
    text-align: right;
  }
  .score span:last-child {
    text-align: left;
  }
  .own {
    font-weight: 700;
    color: var(--ink);
  }
  strong {
    font: 700 1.95rem/1.1 var(--font-display);
    font-variant-numeric: lining-nums;
    color: var(--color-heading);
  }
  @media (min-width: 52rem) {
    .pair {
      grid-template-columns: repeat(2, minmax(0, 1fr));
    }
    .score {
      min-height: 2.5rem;
    }
  }

  @keyframes reveal-left {
    from {
      clip-path: inset(-3rem 0 -3rem 100%);
    }
    to {
      clip-path: inset(-3rem 0 -3rem 0);
    }
  }
  @keyframes reveal-right {
    from {
      clip-path: inset(-3rem 100% -3rem 0);
    }
    to {
      clip-path: inset(-3rem 0 -3rem 0);
    }
  }
  @media (prefers-reduced-motion: no-preference) {
    @supports (animation-timeline: view()) and
      (animation-range: cover 0% cover 10%) {
      .metric {
        view-timeline-name: --balance;
      }
      .lane {
        animation: reveal-right 1s ease-in-out both;
        animation-timeline: --balance;
        animation-range: cover 0% cover 21%;
      }
      .lane.blue {
        animation-name: reveal-left;
      }
    }
  }
</style>
