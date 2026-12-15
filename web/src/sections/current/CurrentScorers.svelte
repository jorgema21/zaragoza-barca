<script lang="ts">
  import type { Language } from "@app/language";
  import { clubName } from "@report/data/lastMeeting";
  import scorers from "@data/currentScorers.json";

  let { language }: { language: Language } = $props();
  const es = $derived(language === "es");
  const teams = ["39", "1"].map((id) => ({
    id,
    players: scorers.filter((p) => p.clubId === id),
  }));
  const maximum = Math.max(...scorers.map((p) => p.goals));
  const tournaments = ["league", "cup", "europe"] as const;
  const labels = $derived({
    league: es ? "Liga" : "League",
    cup: "Copa del Rey",
    europe: es ? "Liga de Campeones" : "Champions League",
  });
</script>

<section aria-labelledby="current-scorers-title">
  <h2 id="current-scorers-title">
    {es ? "Los artilleros" : "The sharpshooters"}
  </h2>
  <p>
    {es
      ? "Raphinha lleva más goles esta temporada que los tres máximos goleadores del Zaragoza juntos. El brasileño suma 27, ocho más que Sans, Jardí y Espiau entre los tres."
      : "Raphinha has scored more goals this season than Zaragoza’s three leading scorers combined. The Brazilian has 27, eight more than Sans, Jardí and Espiau between them."}
  </p>
  <div class="clubs">
    {#each teams as team (team.id)}
      <article class:blue={team.id === "39"}>
        <h3>{clubName(team.id)}</h3>
        <ol>
          {#each team.players as player (player.playerId)}
            <li>
              <div class="name">
                {player.name}<strong>{player.goals}</strong>
              </div>
              <div class="marks" aria-hidden="true" style:--count={maximum}>
                {#each tournaments as key (key)}
                  {#each Array.from({ length: player[key] }, (_, index) => index) as i (i)}
                    {@const order =
                      i +
                      (key === "league" ? 0 : player.league) +
                      (key === "europe" ? player.cup : 0)}
                    <i class={key} style:--start={(12 * order) / maximum + "%"}
                    ></i>
                  {/each}
                {/each}
              </div>
              <div class="breakdown">
                {#each tournaments as key (key)}
                  {#if player[key] > 0}
                    <span>
                      <i class={key} aria-hidden="true"></i>{player[key]}
                      {labels[key]}
                    </span>
                  {/if}
                {/each}
              </div>
            </li>
          {/each}
        </ol>
      </article>
    {/each}
  </div>

  <p class="goals-note">
    {es
      ? "Cada símbolo representa un gol en competición oficial."
      : "Each symbol represents one goal in a competitive match."}
  </p>
</section>

<style>
  section {
    padding-block: var(--space-6);
    max-width: 60rem;
    margin: auto;
    text-align: center;
  }
  h2 {
    font: 700 var(--font-size-section)/1.1 var(--font-display);
    margin: 0;
    text-wrap: balance;
  }
  p {
    margin: 1rem auto 2.4rem;
    color: var(--color-text-secondary);
    font-size: var(--font-size-interface);
  }
  .clubs {
    display: grid;
    gap: 2.5rem 4rem;
  }
  article {
    --ink: var(--color-club-barcelona);
    min-width: 0;
  }
  .blue {
    --ink: var(--color-club-zaragoza);
  }
  h3 {
    margin: 0 0 1rem;
    color: var(--ink);
    font: 700 clamp(1.75rem, 3vw, 2.4rem)/1.15 var(--font-display);
  }
  ol {
    margin: 0;
    padding: 0;
    list-style: none;
  }
  li {
    padding: 1rem 0;
    border-top: 1px solid var(--color-border);
  }
  .name,
  .breakdown,
  .breakdown span {
    display: flex;
    align-items: center;
  }
  .name {
    justify-content: space-between;
    font-weight: 700;
  }
  strong {
    font: 700 2rem/1 var(--font-display);
    color: var(--ink);
    font-variant-numeric: lining-nums;
  }
  .marks {
    display: grid;
    grid-template-columns: repeat(var(--count), minmax(0, 1fr));
    align-items: center;
    margin: 0.75rem 0;
  }
  i {
    display: block;
    aspect-ratio: 1;
    width: 65%;
    background: var(--ink);
  }
  i.league {
    border-radius: 50%;
  }
  i.cup {
    transform: rotate(45deg) scale(0.9);
  }
  i.europe {
    background: transparent;
    border: 1.5px solid var(--ink);
    border-radius: 50%;
    box-sizing: border-box;
  }
  .breakdown {
    flex-wrap: wrap;
    gap: 0.35rem 1rem;
    color: var(--color-text-secondary);
    font-size: var(--font-size-label);
  }
  .breakdown span {
    gap: 0.4rem;
  }
  .breakdown i {
    width: 0.58rem;
  }
  @media (min-width: 48rem) {
    .clubs {
      grid-template-columns: repeat(2, minmax(0, 1fr));
    }
  }

  @keyframes show-goal {
    from {
      opacity: 0;
      scale: 0.6;
    }
    to {
      opacity: 1;
      scale: 1;
    }
  }
  @media (prefers-reduced-motion: no-preference) {
    @supports (animation-timeline: view()) and
      (animation-range: cover 0% cover 10%) {
      .marks {
        view-timeline-name: --goals;
      }
      .marks i {
        animation: show-goal 1s ease-out both;
        animation-timeline: --goals;
        animation-range: cover var(--start) cover calc(var(--start) + 10%);
      }
    }
  }

  section > p:not(.goals-note) {
    max-width: 54ch;
    margin: 1.4rem auto 2rem;
    color: var(--color-heading);
    font-size: var(--font-size-note);
    line-height: 1.5;
    text-wrap: balance;
  }

  .goals-note {
    margin: 1.25rem auto 0;
    font-size: var(--font-size-label);
    color: var(--color-text-secondary);
    text-wrap: balance;
  }

  @media (width < 48rem) {
    section > p:not(.goals-note) {
      font-size: 0.9375rem;
      line-height: 1.4;
    }
  }
</style>
