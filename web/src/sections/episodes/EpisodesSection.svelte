<script lang="ts">
  import { onMount } from "svelte";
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
  let root: HTMLElement, pin: HTMLElement, viewport: HTMLElement;
  let sliding = $state(false);
  let current = $state(0);
  let stops: number[] = [];
  function go(i: number) {
    if (!sliding || stops[i] === undefined) return;
    window.scrollTo({
      top: window.scrollY + root.getBoundingClientRect().top + stops[i],
      behavior: "instant",
    });
  }
  const clamp = (n: number) => Math.max(0, Math.min(1, n));
  const ease = (n: number) => clamp(n) ** 2 * (3 - 2 * clamp(n));
  onMount(() => {
    const motion = matchMedia(
      "(prefers-reduced-motion:no-preference) and (min-height:36.01rem)",
    );
    const cards = Array.from(root.querySelectorAll("article"));
    const anchors = Array.from(root.querySelectorAll<HTMLElement>(".anchor"));
    const symbols = Array.from(root.querySelectorAll<HTMLElement>(".token"));
    const ghosts = Array.from(root.querySelectorAll<HTMLElement>(".ghost"));
    const calendar = document.querySelector<HTMLElement>(".calendar .stage");
    const explorer = document.getElementById("explorer");
    let frame = 0,
      dirty = true,
      span = 0,
      dwell = 0;
    let overflow: number[] = [];
    const marks: Element[] = [];
    function reset() {
      for (const m of marks) m.classList.remove("in-transit");
      marks.length = 0;
      ghosts.forEach((g) => (g.hidden = true));
      root.classList.remove("flying");
      calendar?.style.removeProperty("opacity");
      explorer?.style.removeProperty("opacity");
    }
    function flight(entry: boolean, t: number) {
      root.classList.add("flying");
      const q = ease(t);
      if (entry && calendar) calendar.style.opacity = String(1 - ease(t * 2));
      if (!entry && explorer)
        explorer.style.opacity = String(ease((t - 0.53) / 0.45));
      items.forEach((item, i) => {
        const id = item.main.id;
        const mark = entry
          ? document.querySelector('[data-story-match="' + id + '"]')
          : explorer?.querySelector('[data-match="' + id + '"] .symbol');
        const ghost = ghosts[i];
        if (!mark) {
          ghost.hidden = true;
          return;
        }
        if (!marks.includes(mark)) {
          mark.classList.add("in-transit");
          marks.push(mark);
        }
        const a = mark.getBoundingClientRect(),
          b = symbols[i].getBoundingClientRect();
        const originX = a.left + a.width / 2;
        const originY =
          a.top +
          a.height / 2 +
          (entry
            ? Math.max(0, -(calendar?.getBoundingClientRect().top ?? 0))
            : 0);
        const rowY = b.top + b.height / 2 - pin.getBoundingClientRect().top;
        const k = entry ? q : 1 - q;
        const x = originX + (b.left + b.width / 2 - originX) * k;
        const y = originY + (rowY - originY) * k;
        ghost.hidden = false;
        ghost.style.left = x + "px";
        ghost.style.top = y + "px";
        ghost.style.fontSize = Math.max(5, a.height) * (1 - k) + 12 * k + "px";
      });
    }
    function draw() {
      frame = 0;
      if (!sliding) return;
      const r = root.getBoundingClientRect(),
        h = pin.offsetHeight;
      if (dirty) {
        dirty = false;
        span = h * 0.58;
        dwell = h * 0.42;
        overflow = cards.map((card) =>
          Math.max(0, card.offsetHeight - viewport.clientHeight),
        );
        let y = 0;
        stops = cards.map((_, i) => {
          const at = y;
          anchors[i].style.top = y + "px";
          y += dwell + overflow[i] + (i === cards.length - 1 ? 0 : span);
          return at;
        });
        root.style.height = y + h + "px";
      }
      const top = -r.top;
      const end = stops[7] + overflow[7] + dwell;
      const arrival = h * 0.8;
      if (top <= -h || top >= end + arrival) {
        if (root.classList.contains("flying")) reset();
        return;
      }
      const entry = top < -1,
        exit = top > end + 1;
      if (
        root.classList.contains("flying") &&
        ((!entry && !exit) || entry !== root.classList.contains("entering"))
      )
        reset();
      root.classList.toggle("entering", entry);
      if (entry || exit)
        flight(entry, entry ? 1 + top / h : (top - end) / arrival);
      const alpha = entry
        ? ease(1 + (top / h) * 2)
        : exit
          ? 1 - ease(((top - end) / h) * 2)
          : 1;
      pin.style.opacity = String(alpha);
      let i = 0;
      while (i < 7 && top >= stops[i + 1]) i++;
      const part =
        i === 7 ? 0 : ease((top - stops[i] - dwell - overflow[i]) / span);
      current = i + Number(part >= 0.5);
      cards.forEach((card, j) => {
        const dx = j - i - part;
        const dy = Math.max(
          0,
          Math.min(overflow[j], top - stops[j] - dwell / 2),
        );
        card.style.transform = "translate3d(" + dx * 112 + "%," + -dy + "px,0)";
        card.style.visibility = Math.abs(dx) * 1.12 >= 1 ? "hidden" : "visible";
        card.style.setProperty("--drift", Math.sin(dx * Math.PI) * 3 + "%");
        card.style.setProperty("--art", String(1 - ease(Math.abs(dx))));
      });
    }
    function schedule() {
      if (!frame) frame = requestAnimationFrame(draw);
    }
    function measure() {
      dirty = true;
      schedule();
    }
    function setup() {
      sliding = motion.matches;
      if (!sliding) {
        reset();
        root.style.removeProperty("height");
        pin.style.removeProperty("opacity");
        cards.forEach((c) => c.removeAttribute("style"));
      }
      measure();
    }
    const observer = new ResizeObserver(measure);
    [pin, viewport, ...cards, document.body].forEach((el) =>
      observer.observe(el),
    );
    setup();
    const initialHash = location.hash;
    let jump = 0,
      cancelled = false;
    const index = items.findIndex((item) => "#" + item.id === initialHash);
    if (index >= 0) {
      void document.fonts.ready.then(() => {
        if (cancelled) return;
        jump = requestAnimationFrame(() => {
          jump = requestAnimationFrame(() => {
            if (cancelled || location.hash !== initialHash) return;
            document
              .getElementById(items[index].id)
              ?.scrollIntoView({ behavior: "instant", block: "start" });
          });
        });
      });
    }
    motion.addEventListener("change", setup);
    window.addEventListener("resize", measure);
    window.addEventListener("scroll", schedule, { passive: true });
    return () => {
      reset();
      cancelled = true;
      cancelAnimationFrame(jump);
      observer.disconnect();
      cancelAnimationFrame(frame);
      motion.removeEventListener("change", setup);
      window.removeEventListener("resize", measure);
      window.removeEventListener("scroll", schedule);
    };
  });
</script>

{#snippet glyph(game: ReturnType<typeof findMatch>)}
  <i
    class="glyph"
    class:zgz={(game.homeGoals > game.awayGoals
      ? game.homeClubId
      : game.awayClubId) === "39"}
    class:league={game.competition === "Primera División"}
    class:cup={game.competition === "Copa del Rey"}
    class:fairs={game.competition === "Copa de Ferias"}
  ></i>
{/snippet}
<section class="reel" bind:this={root} aria-labelledby="episodes-title">
  {#each items as item (item.id)}
    <span tabindex="-1" class="anchor" id={sliding ? item.id : undefined}
    ></span>
    <span class="ghost" hidden aria-hidden="true">
      {@render glyph(item.main)}
    </span>
  {/each}
  <div bind:this={pin} class:pinned={sliding}>
    <h2 id="episodes-title">{labels[0]}</h2>
    <nav style:display={sliding ? undefined : "none"} aria-label={labels[0]}>
      {#each items as item, i (item.id)}
        <button
          type="button"
          class:selected={current === i}
          aria-current={current === i ? "step" : undefined}
          aria-label={item.main.date.slice(0, 4) +
            " · " +
            stories[language][item.id][0]}
          onclick={() => go(i)}
        >
          <span class="token">{@render glyph(item.main)}</span><small>
            {item.main.date.slice(0, 4)}
          </small>
        </button>
      {/each}
    </nav>
    <div class="window" bind:this={viewport}>
      {#each items as item, index (item.id)}
        {@const story = stories[language][item.id]}
        {@const main = item.main}
        <article
          id={sliding ? undefined : item.id}
          aria-hidden={sliding && index !== current}
          class="editorial-grid"
          class:reverse={sliding || index % 2 === 1}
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
    </div>
  </div>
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
  .reel {
    position: relative;
  }
  .anchor {
    position: absolute;
    left: 0;
    width: 1px;
    height: 1px;
  }
  .pinned {
    position: sticky;
    top: 0;
    height: 100svh;
    display: flex;
    flex-direction: column;
    align-items: center;
    padding: clamp(4.2rem, 10svh, 6rem) 0 1rem;
  }
  .pinned h2 {
    font-size: clamp(2rem, 5.4svh, 3.8rem);
    margin: 0 0 0.45rem;
  }
  nav {
    display: flex;
    width: min(100%, 42rem);
    margin: 0 auto 0.65rem;
  }
  button {
    flex: 1;
    min-width: 0;
    min-height: 45px;
    padding: 0;
    background: none;
    border: none;
    cursor: pointer;
    display: grid;
    justify-items: center;
    align-content: center;
    gap: 6px;
    color: var(--color-text-secondary);
    font-size: 0.82rem;
  }
  button:focus-visible {
    outline-offset: -2px;
  }
  .token {
    display: grid;
    place-items: center;
    position: relative;
    font-size: 12px;
    opacity: 0.43;
    transition:
      opacity 0.28s,
      scale 0.28s;
  }
  .selected .token {
    opacity: 1;
    scale: 1.15;
  }
  .selected .token::after {
    content: "";
    position: absolute;
    inset: -5px;
    border: 1.5px solid var(--color-editorial-accent);
    border-radius: 50%;
  }
  .selected {
    color: var(--color-editorial-accent);
    font-weight: 700;
  }
  .glyph {
    display: block;
    width: 1em;
    height: 1em;
    background: var(--color-club-barcelona);
  }
  .zgz {
    background: var(--color-club-zaragoza);
  }
  .league {
    border-radius: 50%;
  }
  .cup {
    transform: rotate(45deg) scale(0.91);
  }
  .fairs {
    clip-path: polygon(50% 0, 100% 100%, 0 100%);
    transform: scale(1.14);
  }
  .ghost {
    position: fixed;
    translate: -50% -50%;
    pointer-events: none;
    z-index: 4;
  }
  :global(.flying) nav {
    opacity: 0;
    pointer-events: none;
  }
  :global(.in-transit) {
    visibility: hidden;
  }
  .pinned .window {
    width: 100%;
    position: relative;
    overflow: clip;
    flex: 1;
    min-height: 0;
  }
  .pinned article {
    position: absolute;
    inset: 0 0 auto;
    align-content: start;
    padding: clamp(0.65rem, 2svh, 1.6rem) 0 0.4rem;
    border: 0;
    row-gap: 0.8rem;
  }
  .pinned h3 {
    margin: 0.8rem 0;
    font-size: clamp(1.8rem, 3.25vw, 3rem);
  }
  .pinned .illustration {
    translate: var(--drift) 0;
    opacity: var(--art);
    align-self: center;
  }
  .pinned .score {
    margin: 0.4rem 0;
  }
  .pinned .meta {
    line-height: 1.35;
  }
  @media (min-width: 64rem) {
    .pinned {
      justify-content: safe center;
    }

    .pinned .window {
      display: grid;
      grid-template-columns: 100%;
      flex: 0 1 auto;
    }

    .pinned article {
      position: relative;
      grid-area: 1 / 1;
      align-self: center;
    }
  }

  @media (width < 64rem) {
    .pinned article {
      display: flex;
      flex-direction: column;
      align-items: stretch;
      justify-content: flex-start;
      padding-top: 0.1rem;
      gap: 0.45rem;
    }
    .pinned .words {
      display: contents;
    }
    .pinned h3 {
      margin: 0.22rem 0;
      font-size: clamp(1.52rem, 3.75svh, 2.2rem);
    }
    .pinned .words p:last-child {
      order: 2;
      font-size: 1.03rem;
      line-height: 1.42;
    }
    .pinned .illustration {
      order: 1;
      max-width: min(100%, 42svh);
      flex: none;
    }
    .pinned strong {
      font-size: 2.6rem;
    }
    .pinned .score {
      margin: 0;
      font-size: 0.81rem;
      gap: 0.45rem;
    }
    .pinned .meta {
      font-size: 0.8rem;
    }
    button:not(.selected) small {
      visibility: hidden;
    }
    button {
      font-size: 0.9rem;
    }
    .pinned h2 {
      font-size: 2rem;
    }
  }
</style>
