<script lang="ts">
  import type { Language } from "@app/language";
  import barcelonaCrest from "@assets/crests/fc-barcelona.svg";
  import zaragozaCrest from "@assets/crests/real-zaragoza.svg";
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
      <a class="scroll-cue" href="#last-meeting" aria-label={copy.continueLabel}
      ></a>
    {/if}
  </div>
</section>

<style>
  .intro {
    position: relative;
    grid-template-rows: minmax(0, 1fr);
    row-gap: 0;
    align-items: center;
    min-block-size: 100svh;
    padding-inline: var(--page-gutter);
    padding-block-start: var(--space-6);
    padding-block-end: max(var(--space-6), env(safe-area-inset-bottom, 0px));
    text-align: center;
  }

  .elapsed,
  h1,
  .crests,
  .intro-footer {
    --row-start: 1;
  }

  .elapsed {
    font-size: var(--font-size-lead);
    line-height: var(--line-height-lead);
    text-wrap: balance;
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
    font-size: var(--font-size-counter);
    font-weight: var(--font-weight-bold);
    line-height: var(--line-height-section);
    white-space: nowrap;
  }

  .elapsed-value span {
    grid-area: 1 / 1;
    transition: opacity 900ms ease-in-out;
  }

  h1 {
    text-transform: uppercase;
    transition: opacity 1400ms ease-out;
  }

  .crests {
    --crest-height: clamp(5rem, 18vmin, 12rem);
    --zaragoza-height: calc(var(--crest-height) * 1.18);
    --crest-gap: clamp(var(--space-6), 5vw, var(--space-16));
    --crest-clearance: clamp(3.5rem, 9vmin, var(--space-24));
    --crest-rule-offset: var(--space-12);

    position: relative;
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
  }

  .crests .crest-zaragoza {
    block-size: var(--zaragoza-height);
  }

  .crests::after {
    content: "";
    position: absolute;
    inset-block-start: calc(100% + var(--crest-rule-offset));
    inset-inline-start: 50%;
    inline-size: 80vw;
    block-size: 1px;
    background: var(--color-border);
    transform: translateX(-50%);
    pointer-events: none;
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
    --scroll-cue-size: var(--space-12);

    align-self: end;
    display: grid;
    grid-template-rows: auto var(--scroll-cue-size);
    justify-items: center;
  }

  .intro-byline {
    grid-row: 1;
    color: var(--color-text-secondary);
    font-size: var(--font-size-byline);
    line-height: var(--line-height-compact);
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
    inline-size: var(--space-3);
    block-size: var(--space-3);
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
      row-gap: var(--space-4);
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
