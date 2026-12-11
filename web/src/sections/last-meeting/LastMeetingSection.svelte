<script lang="ts">
  import type { Language } from "../../app/language";
  import { lastMeetingCopy } from "./copy";
  import { onMount } from "svelte";
  import { observeSteps } from "../../shared/scrollytelling/observeSteps";

  let { language }: { language: Language } = $props();

  const copy = $derived(lastMeetingCopy[language]);
  let section: HTMLElement;
  let revealed = $state(false);

  function revealFromAnchor() {
    if (window.location.hash === "#last-meeting") {
      revealed = true;
    }
  }

  onMount(() => {
    const stopObserving = observeSteps(
      [section],
      {
        onEnter: () => {
          revealed = true;
        },
      },
      0.8,
    );

    revealFromAnchor();

    return stopObserving;
  });
</script>

<svelte:window onhashchange={revealFromAnchor} />
<section
  class="last-meeting editorial-grid"
  class:revealed
  id="last-meeting"
  bind:this={section}
>
  <p class="meeting-text grid-item" style="--column-span: 4">
    {copy.text}
  </p>

  <div
    class="score grid-item"
    style="--column-span: 4; --wide-column-span: 8"
    role="img"
    aria-label={copy.scoreLabel}
  >
    0–3
  </div>
</section>

<style>
  .last-meeting {
    --meeting-space: clamp(7rem, 24svh, 50rem);

    align-items: center;
    padding-block: var(--meeting-space);
  }

  .meeting-text {
    margin: 0;
    max-inline-size: 38ch;
  }

  .score {
    color: var(--color-heading);
    font-family: var(--font-display);
    font-size: clamp(5rem, 14vw, 12rem);
    font-weight: 700;
    line-height: 1;
    text-align: center;
  }

  @media (prefers-reduced-motion: no-preference) {
    .meeting-text,
    .score {
      opacity: 0;
    }

    .revealed .meeting-text {
      animation: meeting-reveal 650ms ease-out 1s both;
    }

    .revealed .score {
      animation: meeting-reveal 800ms ease-out 1.5s both;
    }
  }

  @keyframes meeting-reveal {
    from {
      opacity: 0;
      transform: translateY(var(--space-3));
    }

    to {
      opacity: 1;
      transform: translateY(0);
    }
  }
</style>
