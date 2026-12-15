<script lang="ts">
  import type { Language } from "@app/language";
  import barcelonaCrest from "@assets/crests/fc-barcelona.svg";
  import zaragozaCrest from "@assets/crests/real-zaragoza.svg";
  import { introCopy } from "./copy";
  import { startIntroTiming } from "./timing";
  import { lastMeeting, nextMeeting } from "@report/data/lastMeeting";
  import { untrack } from "svelte";

  let {
    language,
    contentReady,
    skipAnimation,
    onContentReady,
  }: {
    language: Language;
    contentReady: boolean;
    skipAnimation: boolean;
    onContentReady: () => void;
  } = $props();

  const copy = $derived(introCopy[language]);
  import { games } from "@sections/calendar/data";
  import { cellOffset } from "@sections/calendar/layout";
  const points = [...games]
    .sort((a, b) => a.date.localeCompare(b.date))
    .map((g) => {
      const winner =
        g.homeGoals === g.awayGoals
          ? null
          : g.homeGoals > g.awayGoals
            ? g.homeClubId
            : g.awayClubId;
      const offset = cellOffset(g.cellOrder, g.cellCount);
      return {
        id: g.id,
        year: g.endYear,
        offset,
        ink:
          winner === null
            ? "draw"
            : winner === "39"
              ? "club-zaragoza"
              : "club-barcelona",
        competition: g.competition,
      };
    });
  const startYear = Math.floor(points[0].year / 10) * 10;
  const fromYear = points[points.length - 1].year;
  const toYear = Number(nextMeeting.date.slice(0, 4)) + 1;
  const left = (y: number) => ((y % 10) + 0.5) * 10 + "%";
  const top = (y: number) =>
    ((Math.floor((y - startYear) / 10) + 0.5) * 100) /
      (Math.floor((toYear - startYear) / 10) + 1) +
    "%";
  const gapYears = Array.from(
    { length: toYear - fromYear - 1 },
    (_, i) => fromYear + i + 1,
  );
  let skipped = $state(false);
  const dates = $derived(
    new Intl.DateTimeFormat(language, {
      day: "numeric",
      month: "short",
      year: "numeric",
      timeZone: "UTC",
    }),
  );
  let elapsedIndex = $state(0);
  let titleVisible = $state(false);
  let crestsVisible = $state(false);
  let bylineVisible = $state(false);
  let scrollY = $state(0);
  let introHeight = $state(0);

  $effect(() => {
    if (scrollY > 8 && !bylineVisible) skipped = true;
  });

  const exitProgress = $derived(
    contentReady && introHeight > 0
      ? Math.min(1, Math.max(0, scrollY / introHeight))
      : 0,
  );

  $effect(() =>
    startIntroTiming({
      skipAnimation: skipAnimation || skipped,
      valueCount: untrack(() => copy.elapsedValues.length),
      onValueChange: (index) => {
        elapsedIndex = index;
      },
      onTitleReady: () => {
        titleVisible = true;
      },
      onCrestsReady: () => {
        crestsVisible = true;
      },
      onBylineReady: () => {
        bylineVisible = true;
      },
      onContentReady,
    }),
  );
</script>

<svelte:window bind:scrollY />

<section
  class:titleVisible
  class:crestsVisible
  class:bylineVisible
  class:skipped={skipped || skipAnimation}
  bind:clientHeight={introHeight}
  style:--opacity={1 - exitProgress}
  aria-labelledby="intro-title"
>
  <div class="history" aria-hidden="true">
    {#each points as point, k (point.id)}
      <b
        class:recent={point.id === lastMeeting.id}
        style:left={left(point.year)}
        style:top={top(point.year)}
        style:--delay={(k * 2650) / (points.length - 1) + "ms"}
        style:--ink={"var(--color-" + point.ink + ")"}
        style:margin-left={point.offset.x * 1.52 + "em"}
        style:margin-top={point.offset.y * 1.52 + "em"}
      >
        <span
          class:round={point.competition === "Primera División"}
          class:diamond={point.competition === "Copa del Rey"}
          class:triangle={point.competition === "Copa de Ferias"}
        ></span>
      </b>
    {/each}
    {#each gapYears as year, k (year)}
      <b
        class="trail"
        style:left={left(year)}
        style:top={top(year)}
        style:--delay={3450 + (k * 1650) / gapYears.length + "ms"}
      ></b>
    {/each}
    <b class="next" style:left={left(toYear)} style:top={top(toYear)}>
      <span class="diamond"></span>
    </b>
  </div>
  <svg width="0" height="0" aria-hidden="true">
    {#each ["blue", "red"] as ink (ink)}
      <filter id={"ink-" + ink} color-interpolation-filters="sRGB">
        <feColorMatrix type="saturate" values="0" />
        <feComponentTransfer>
          <feFuncR
            type="linear"
            slope={ink === "blue" ? 0.845 : 0.505}
            intercept={ink === "blue" ? 0.135 : 0.475}
          />
          <feFuncG
            type="linear"
            slope={ink === "blue" ? 0.66 : 0.795}
            intercept={ink === "blue" ? 0.3 : 0.17}
          />
          <feFuncB
            type="linear"
            slope={ink === "blue" ? 0.47 : 0.705}
            intercept={ink === "blue" ? 0.467 : 0.232}
          />
        </feComponentTransfer>
      </filter>
    {/each}
  </svg>
  <div class="cover">
    <div class="interval">
      <time datetime={lastMeeting.date}>
        {dates.format(new Date(lastMeeting.date))}
      </time>
      <i></i>
      <p>
        {copy.elapsedPrefix}
        <strong>
          {#each copy.elapsedValues as value, index (value)}
            <span
              class:active={index === elapsedIndex}
              aria-hidden={index !== elapsedIndex}
            >
              {value}
            </span>
          {/each}
        </strong>
        {copy.elapsedSuffix}
      </p>
      <i></i>
      <time datetime={nextMeeting.date}>
        {dates.format(new Date(nextMeeting.date))}
      </time>
    </div>
    <h1 id="intro-title">{copy.title}</h1>
    <div class="clubs">
      <div><img src={zaragozaCrest} alt="" />Real Zaragoza</div>
      <div><img src={barcelonaCrest} alt="" />FC Barcelona</div>
    </div>
  </div>
  <footer>
    <p>{copy.byline}</p>
    {#if contentReady}
      <a id="intro-next" href="#last-meeting" aria-label={copy.continueLabel}>
        ↓
      </a>
    {/if}
  </footer>
</section>

<style>
  section {
    min-height: 100svh;
    display: grid;
    grid-template-rows: 1fr auto;
    justify-items: center;
    align-items: center;
    text-align: center;
    padding: clamp(4rem, 9svh, 7rem) var(--page-gutter)
      max(1rem, env(safe-area-inset-bottom));
    gap: 2rem;
  }
  svg {
    position: absolute;
  }
  .cover {
    width: 100%;
    display: grid;
    justify-items: center;
    gap: clamp(1.7rem, 5svh, 4rem);
  }
  .interval {
    display: grid;
    align-items: center;
    grid-template-columns: auto 1fr auto 1fr auto;
    gap: clamp(0.65rem, 1.8vw, 1.5rem);
    width: min(100%, 54rem);
    color: var(--color-text-secondary);
    font-size: clamp(0.94rem, 1.45vw, 1.15rem);
  }
  time {
    font-size: var(--font-size-legend);
    font-variant-numeric: tabular-nums;
  }
  i {
    height: 1px;
    background: var(--color-border-informative);
    display: flex;
    align-items: center;
  }
  i::before {
    content: "";
    height: 6px;
    width: 6px;
    border-radius: 50%;
    background: var(--color-editorial-accent);
  }
  i:last-of-type {
    justify-content: end;
  }
  strong {
    display: grid;
    margin-block-end: 6px;
    color: var(--color-editorial-accent);
    font: 700 clamp(2.8rem, min(6vw, 8svh), 5rem)/1.07 var(--font-display);
  }
  strong span {
    grid-area: 1/1;
    opacity: 0;
  }
  strong .active {
    opacity: 1;
  }
  h1 {
    visibility: hidden;
    opacity: 0;
    font-size: clamp(1.5rem, min(9.4vw, 12svh), 6.75rem);
    text-transform: uppercase;
    line-height: 1.04;
  }
  .clubs {
    display: grid;
    grid-template-columns: 1fr 1fr;
    width: min(100%, 25rem);
    position: relative;
    font-size: clamp(0.875rem, 1.5vw, 1.1rem);
    font-weight: 700;
    color: var(--color-club-zaragoza);
  }
  .clubs::before {
    content: "";
    width: 1px;
    height: 65%;
    position: absolute;
    left: 50%;
    top: 12%;
    background: var(--color-border);
  }
  .clubs div {
    display: grid;
    align-items: end;
    justify-items: center;
    gap: 0.8rem;
  }
  .clubs div + div {
    color: var(--color-club-barcelona);
  }
  img {
    height: clamp(4.5rem, 15vmin, 9rem);
    width: auto;
    filter: url(#ink-blue);
  }
  div + div > img {
    height: clamp(3.8rem, 12.7vmin, 7.63rem);
    filter: url(#ink-red);
  }
  footer {
    color: var(--color-text-secondary);
    font-size: var(--font-size-byline);
  }
  a {
    display: inline-grid;
    place-items: center;
    min-height: 44px;
    min-width: 44px;
    color: var(--color-editorial-accent);
    border: 0;
    background: none;
    cursor: pointer;
    text-decoration: none;
  }
  section:not(.bylineVisible) footer a:not(:focus-visible) {
    opacity: 0;
    pointer-events: none;
  }
  a {
    font-size: 1.8rem;
    line-height: 1;
  }
  section:not(.titleVisible) h1,
  section:not(.crestsVisible) .clubs,
  section:not(.bylineVisible) footer p {
    opacity: 0;
  }
  @media (max-width: 42rem) {
    .interval {
      grid-template-columns: auto 1fr 1fr auto;
      row-gap: 1rem;
      width: min(100%, 22rem);
    }
    .interval p {
      grid-area: 1/1/2/-1;
    }
    i {
      grid-row: 2;
    }
    i:first-of-type {
      grid-column: 2;
      margin-right: -0.7rem;
    }
    i:last-of-type {
      grid-column: 3;
    }
    time {
      grid-row: 2;
      font-size: 0.81rem;
    }
    time:last-child {
      grid-column: 4;
    }
  }
  @media (prefers-reduced-motion: no-preference) {
    section {
      opacity: var(--opacity);
    }
    .interval {
      animation: appear 0.98s 3.17s ease-out both;
    }
    strong span {
      transition: opacity 0.8s;
    }

    section.titleVisible:not(.skipped) h1 {
      animation: revealIntroTitle 1.33s ease-out both;
    }

    @keyframes revealIntroTitle {
      from {
        opacity: 0;
        filter: blur(14px);
        transform: translateY(0.12em);
      }
      to {
        opacity: 1;
        filter: blur(0);
        transform: translateY(0);
      }
    }
    section:not(.skipped) .clubs {
      transition:
        opacity 1.01s,
        transform 1.01s;
    }
    section:not(.crestsVisible) .clubs {
      transform: translateY(1.3rem);
    }
    footer a,
    footer p {
      transition: opacity 0.66s;
    }
    @keyframes appear {
      from {
        opacity: 0;
      }
      to {
        opacity: 1;
      }
    }
  }

  section {
    position: relative;
    isolation: isolate;
  }
  .history {
    position: absolute;
    inset: clamp(3.6rem, 7svh, 6rem) 2% 5rem;
    pointer-events: none;
    z-index: -1;
    font-size: clamp(5px, 1.46vmin, 16px);
  }
  .history b {
    position: absolute;
    translate: -50% -50%;
    width: 1em;
    height: 1em;
    color: var(--ink);
    opacity: 0.085;
  }
  .history span {
    display: block;
    width: 100%;
    height: 100%;
    background: currentColor;
  }
  .history .round {
    border-radius: 50%;
  }
  .history .diamond {
    transform: rotate(45deg) scale(0.91);
  }
  .history .triangle {
    clip-path: polygon(50% 0, 100% 100%, 0 100%);
    transform: scale(1.3);
  }
  .history .trail {
    opacity: 0;
    background: var(--color-editorial-accent);
    border-radius: 50%;
    width: 0.55em;
    height: 0.55em;
  }
  .history .next {
    color: var(--color-editorial-accent);
    opacity: 0.38;
    width: 1.35em;
    height: 1.35em;
  }
  .next .diamond {
    background: transparent;
    border: max(1.5px, 0.2em) solid;
  }
  .recent::after,
  .next::after {
    content: "";
    position: absolute;
    inset: -0.55em;
    border: 1.5px solid;
    border-radius: 50%;
    opacity: 0;
  }
  .skipped .interval {
    animation: none;
  }
  @media (prefers-reduced-motion: no-preference) {
    section:not(.skipped) .history b {
      animation:
        mark 0.27s var(--delay) both,
        dim 0.7s 2.99s forwards;
    }
    section:not(.skipped) .history .recent {
      animation:
        mark 0.27s 2.61s both,
        dim 0.7s 5.69s forwards;
    }
    section:not(.skipped) .recent::after {
      animation: ring 2.66s 2.85s both;
    }
    section:not(.skipped) .history .trail {
      animation: glow 0.48s var(--delay) both;
    }
    section:not(.skipped) .history .next {
      animation:
        mark 0.39s 5.2s both,
        rest 1.12s 6.32s forwards;
    }
    section:not(.skipped) .next::after {
      animation: ring 1.15s 5.3s both;
    }
  }
  @keyframes mark {
    from {
      opacity: 0;
      scale: 0.35;
    }
    to {
      opacity: 1;
      scale: 1;
    }
  }
  @keyframes dim {
    from {
      opacity: 1;
    }
    to {
      opacity: 0.085;
    }
  }
  @keyframes rest {
    from {
      opacity: 1;
    }
    to {
      opacity: 0.38;
    }
  }
  @keyframes ring {
    0% {
      opacity: 0;
      scale: 0.55;
    }
    20%,
    70% {
      opacity: 1;
      scale: 1;
    }
    100% {
      opacity: 0;
      scale: 1.5;
    }
  }
  @keyframes glow {
    0%,
    100% {
      opacity: 0;
    }
    40% {
      opacity: 0.8;
    }
  }

  section.titleVisible h1 {
    visibility: visible;
    opacity: 1;
  }
</style>
