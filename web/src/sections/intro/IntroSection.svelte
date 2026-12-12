<script lang="ts">
  import type { Language } from "../../app/language";
  import barcelonaCrest from "../../assets/crests/fc-barcelona.svg";
  import zaragozaCrest from "../../assets/crests/real-zaragoza.svg";
  import { introCopy } from "./copy";
  import { startIntroTiming } from "./timing";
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
  let elapsedIndex = $state(0);
  let titleVisible = $state(false);
  let crestsVisible = $state(false);
  let bylineVisible = $state(false);
  let scrollY = $state(0);
  let introHeight = $state(0);

  const exitProgress = $derived(
    contentReady && introHeight > 0
      ? Math.min(1, Math.max(0, scrollY / introHeight))
      : 0,
  );

  $effect(() =>
    startIntroTiming({
      skipAnimation,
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
  class="intro editorial-grid"
  class:title-visible={titleVisible}
  bind:clientHeight={introHeight}
  style:--intro-opacity={1 - exitProgress}
  aria-labelledby="intro-title"
>
  <p class="sr-only">
    {copy.elapsedPrefix}
    {copy.elapsedValues[0]}
    {copy.elapsedSuffix}
  </p>

  <p class="elapsed grid-item grid-full" aria-hidden="true">
    {copy.elapsedPrefix}
    <span class="elapsed-value">
      {#each copy.elapsedValues as value, index (value)}
        <span class:visible={index === elapsedIndex}>{value}</span>
      {/each}
    </span>
    {copy.elapsedSuffix}
  </p>

  <h1 class="grid-item grid-full" id="intro-title" lang="es">
    {copy.title}
  </h1>

  <div class="crests grid-item grid-full" class:visible={crestsVisible}>
    <img class="crest-zaragoza" src={zaragozaCrest} alt="Real Zaragoza" />
    <img src={barcelonaCrest} alt="FC Barcelona" />
  </div>

  <div class="intro-footer grid-item grid-full">
    {#if bylineVisible}
      <p class="intro-byline">{copy.byline}</p>
    {/if}

    {#if contentReady}
      <a
        class="scroll-cue"
        href="#last-meeting"
        aria-label={copy.continueLabel}
      ></a>
    {/if}
  </div>
</section>

<style>
  .intro {
    --intro-title-size: clamp(2rem, 10vw, 7rem);

    position: relative;
    grid-template-rows: minmax(0, 1fr);
    row-gap: 0;
    align-items: center;
    min-block-size: 100svh;
    padding-inline: var(--page-gutter);
    padding-block-start: var(--space-3);
    padding-block-end: max(var(--space-3), env(safe-area-inset-bottom, 0px));
    text-align: center;
  }

  .elapsed,
  h1,
  .crests,
  .intro-footer {
    --row-start: 1;
  }

  .elapsed,
  h1,
  .intro-byline {
    margin: 0;
  }

  .elapsed {
    font-size: clamp(1rem, 3vw, 1.5rem);
    animation: fade-in 1100ms ease-out both;
    transition: transform 1000ms ease;
  }

  .title-visible .elapsed {
    transform: translateY(calc(-1 * clamp(5rem, 14svh, 8rem)));
  }

  .elapsed-value {
    display: inline-grid;
    color: var(--color-editorial-accent);
    font-family: var(--font-display);
    font-size: 1.3em;
    font-weight: 700;
    white-space: nowrap;
  }

  .elapsed-value span {
    grid-area: 1 / 1;
    transition: opacity 900ms ease-in-out;
  }

  h1 {
    color: var(--color-heading);
    font-family: var(--font-display);
    font-size: var(--intro-title-size);
    font-weight: 700;
    line-height: 0.95;
    text-transform: uppercase;
    text-wrap: balance;
    transition: opacity 1400ms ease-out;
  }

  .crests {
    --crest-height: clamp(5rem, 18vmin, 12rem);
    --zaragoza-height: calc(var(--crest-height) * 1.18);
    --crest-gap: clamp(var(--space-3), 5vw, 4rem);
    --crest-clearance: clamp(3.5rem, 9vmin, 6rem);
    --crest-rule-offset: 50px;

    position: relative;
    isolation: isolate;
    display: flex;
    align-items: flex-end;
    justify-content: center;
    gap: var(--crest-gap);
    transform: translateY(
      calc(var(--crest-clearance) + var(--zaragoza-height) / 2)
    );
    transition: opacity 800ms ease-out;
  }

  .crests img {
    display: block;
    inline-size: auto;
    block-size: var(--crest-height);
    filter: drop-shadow(0 2px 2px rgb(29 25 23 / 14%))
      drop-shadow(0 12px 10px rgb(29 25 23 / 12%)) saturate(0.8);
  }

  .crests .crest-zaragoza {
    block-size: var(--zaragoza-height);
  }

  .crests::before,
  .crests::after {
    content: "";
    position: absolute;
    inset-inline-start: 50%;
    transform: translateX(-50%);
    pointer-events: none;
  }

  .crests::before {
    z-index: -1;
    inset-block-start: -20%;
    inline-size: min(80vw, 34rem);
    block-size: 125%;
    background: radial-gradient(
      ellipse at 50% 35%,
      rgb(255 255 255 / 65%),
      transparent 72%
    );
  }

  .crests::after {
    inset-block-start: calc(100% + var(--crest-rule-offset));
    inline-size: 80vw;
    block-size: 1px;
    background: var(--color-border);
  }

  .elapsed-value span,
  h1,
  .crests {
    opacity: 0;
  }

  .elapsed-value .visible,
  .title-visible h1,
  .crests.visible {
    opacity: 1;
  }

  .intro-footer {
    --scroll-cue-size: 3rem;

    align-self: end;
    display: grid;
    grid-template-rows: auto var(--scroll-cue-size);
    justify-items: center;
  }

  .intro-byline {
    grid-row: 1;
    color: var(--color-text);
    font-size: 0.8125rem;
    animation: fade-in 600ms ease-out both;
  }

  .scroll-cue {
    grid-row: 2;
    display: grid;
    place-items: center;
    inline-size: var(--scroll-cue-size);
    block-size: var(--scroll-cue-size);
    animation: fade-in 500ms ease-out both;
  }

  .scroll-cue::before {
    content: "";
    inline-size: 0.85rem;
    block-size: 0.85rem;
    border-inline-end: 2px solid currentColor;
    border-block-end: 2px solid currentColor;
    transform: rotate(45deg);
    animation: chevron-bob 2s ease-in-out infinite;
  }

  .sr-only {
    position: absolute;
    inline-size: 1px;
    block-size: 1px;
    overflow: hidden;
    clip-path: inset(50%);
    white-space: nowrap;
  }

  @keyframes fade-in {
    from {
      opacity: 0;
    }
    to {
      opacity: 1;
    }
  }

  @keyframes chevron-bob {
    50% {
      transform: translateY(0.3rem) rotate(45deg);
    }
  }

  @media (prefers-reduced-motion: no-preference) {
    .intro {
      opacity: var(--intro-opacity, 1);
    }
  }

  @media (prefers-reduced-motion: reduce) {
    .intro {
      grid-template-rows: repeat(4, auto);
      align-content: center;
      row-gap: var(--space-2);
    }

    .elapsed,
    h1,
    .crests,
    .intro-footer {
      --row-start: auto;
    }

    .elapsed,
    .elapsed-value span,
    h1,
    .crests {
      transition: none;
    }

    .title-visible .elapsed,
    .crests {
      transform: none;
    }

    .crests {
      margin-block-end: calc(var(--crest-rule-offset) + 1px);
    }

    h1,
    .crests {
      opacity: 1;
    }

    .elapsed,
    .intro-byline,
    .scroll-cue,
    .scroll-cue::before {
      animation: none;
    }
  }
</style>
