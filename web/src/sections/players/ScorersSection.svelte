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
</script>

<section aria-labelledby="scorers-title">
  <h2 id="scorers-title">{es ? "Los máximos goleadores" : "Top scorers"}</h2>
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
  <p class="story">
    {es
      ? "Murillo y Messi marcaron en ocho partidos cada uno. El argentino anotó cinco goles más que el zaragocista."
      : "Murillo and Messi each scored in eight matches. Messi scored five more goals than Murillo."}
  </p>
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
</section>

<style>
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
    background: color-mix(in srgb, var(--ink) 6%, transparent);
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
  .story {
    margin: 2rem auto;
    max-width: 46ch;
    font-size: clamp(1.1rem, 2vw, 1.4rem);
    line-height: 1.5;
    text-wrap: balance;
    color: var(--color-heading);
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
</style>
