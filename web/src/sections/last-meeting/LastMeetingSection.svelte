<script lang="ts">
  import type { Language } from "../../app/language";
  import { lastMeetingCopy } from "./copy";
  import { onMount } from "svelte";
  import { lastMeeting } from "../../shared/matches/lastMeeting";

  let { language }: { language: Language } = $props();

  const copy = $derived(lastMeetingCopy[language]);
  let section: HTMLElement;
  let revealed = $state(false);

  onMount(() => {
    const observer = new IntersectionObserver(
      ([entry]) => {
        if (entry.intersectionRatio >= 0.15) {
          revealed = true;
          observer.disconnect();
        }
      },
      { threshold: 0.15 },
    );

    observer.observe(section);
    return () => observer.disconnect();
  });
</script>

<section
  class="last-meeting editorial-grid"
  class:revealed
  id="last-meeting"
  tabindex="-1"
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
    {lastMeeting.homeGoals}–{lastMeeting.awayGoals}
  </div>
</section>

<style>
  .last-meeting {
    align-items: center;
    align-content: center;
    min-block-size: 100svh;
    padding-block: var(--space-3);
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
      animation: meeting-reveal 650ms ease-out both;
    }

    .revealed .score {
      animation: meeting-reveal 800ms ease-out 150ms both;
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
