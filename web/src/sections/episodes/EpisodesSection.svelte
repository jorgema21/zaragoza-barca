<script lang="ts">
  import type { Language } from "@app/language";
  import episodes from "@data/episodes.json";
  import matches from "@data/matches.json";
  import { clubName } from "@report/data/lastMeeting";
  import { stories } from "./copy";

  let { language }: { language: Language } = $props();

  const art = import.meta.glob<string>("/src/assets/images/episodes/*.webp", {
    eager: true,
    query: "?url",
    import: "default",
  });
  const dates = $derived(
    new Intl.DateTimeFormat(language, { dateStyle: "long", timeZone: "UTC" }),
  );
  const labels = $derived(
    language === "es"
      ? [
          "Ocho historias",
          "Ida",
          "Vuelta",
          "Global",
          "Tras la prórroga",
          "Campo neutral",
        ]
      : [
          "Eight stories",
          "First leg",
          "Second leg",
          "Aggregate",
          "After extra time",
          "Neutral venue",
        ],
  );
  function findMatch(id: string) {
    const match = matches.find((row) => row.id === id);
    if (!match) throw new Error(`Missing episode match ${id}`);
    return match;
  }
  const items = episodes.map((episode) => {
    const legs = episode.matchIds.map(findMatch);
    const main = findMatch(episode.mainMatchId);
    const other = legs.find((game) => game.id !== main.id);
    const total = (id: string) =>
      legs.reduce(
        (sum, game) =>
          sum + (game.homeClubId === id ? game.homeGoals : game.awayGoals),
        0,
      );
    return {
      ...episode,
      main,
      other,
      first: legs[0].id === main.id,
      home: total(main.homeClubId),
      away: total(main.awayClubId),
      image: art[`/src/assets/images/episodes/${episode.id}.webp`],
    };
  });
</script>

<section aria-labelledby="episodes-title">
  <h2 id="episodes-title">{labels[0]}</h2>
  {#each items as item, index (item.id)}
    {@const story = stories[language][item.id]}
    {@const main = item.main}
    <article
      id={item.id}
      class="editorial-grid"
      class:reverse={index % 2 === 1}
    >
      <div
        class="grid-item words"
        style="--column-span:4; --wide-column-span:5"
      >
        <p class="meta">
          <time datetime={main.date}>
            {dates.format(new Date(main.date))}
          </time><br />
          {story[1]}{item.other
            ? " · " + labels[item.first ? 1 : 2]
            : ""}{item.neutralVenue ? " · " + labels[5] : ""}
        </p>
        <p class="score">
          <span>{clubName(main.homeClubId)}</span>
          <strong>{main.homeGoals}–{main.awayGoals}</strong>
          <span>{clubName(main.awayClubId)}</span>
        </p>
        {#if item.id === "ferias_1966"}<p class="meta">{labels[4]}</p>{/if}
        {#if item.other}
          <p class="meta">
            {labels[item.first ? 2 : 1]} · {clubName(item.other.homeClubId)}
            {item.other.homeGoals}–{item.other.awayGoals}
            {clubName(item.other.awayClubId)}<br />
            {labels[3]} · {clubName(main.homeClubId)}
            {item.home}–{item.away}
            {clubName(main.awayClubId)}
          </p>
        {/if}
        <h3>{story[0]}</h3>
        <p>{story[2]}</p>
      </div>
      <div
        class="grid-item illustration"
        style="--column-span:4; --wide-column-span:7"
      >
        {#if item.image}
          <img
            src={item.image}
            alt=""
            width="1920"
            height="1080"
            loading="lazy"
            decoding="async"
          />
        {/if}
      </div>
    </article>
  {/each}
</section>

<style>
  h2,
  h3 {
    font-family: var(--font-display);
    line-height: 1.04;
    color: var(--color-heading);
  }
  h2 {
    text-align: center;
    font-size: clamp(2.8rem, 7vw, 6rem);
    margin: var(--space-6) 0;
  }
  h3 {
    font-size: clamp(2rem, 4vw, 3rem);
    margin: 1.4rem 0 0.8rem;
  }
  article {
    align-items: center;
    align-content: center;
    row-gap: 2rem;
    padding-block: clamp(3rem, 8vw, 7rem);
    border-block-start: 1px solid var(--color-border);
    scroll-margin-top: 4rem;
  }
  p {
    margin: 0;
  }
  .meta {
    font-size: var(--font-size-interface);
    color: var(--color-text-secondary);
  }
  .score {
    display: flex;
    align-items: center;
    gap: 0.7rem;
    margin-block: 0.8rem;
    font-weight: 700;
    font-size: var(--font-size-interface);
    line-height: 1.15;
  }
  strong {
    font-family: var(--font-display);
    font-size: clamp(3rem, 6vw, 5rem);
    white-space: nowrap;
    line-height: 1;
  }
  .illustration {
    aspect-ratio: 16/9;
    width: 100%;
    background: color-mix(in srgb, var(--color-border) 28%, transparent);
  }
  img {
    display: block;
    width: 100%;
    height: 100%;
    object-fit: contain;
  }
  @media (min-width: 64rem) {
    article {
      padding-block: clamp(3rem, 5vw, 5rem);
    }
    .reverse .illustration {
      grid-column: 1 / span 7;
      grid-row: 1;
    }
    .reverse .words {
      grid-column: 8 / span 5;
      grid-row: 1;
    }
  }
</style>
