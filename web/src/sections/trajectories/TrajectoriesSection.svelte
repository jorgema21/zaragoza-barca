<script lang="ts">
  import type { Language } from "../../app/language";
  import { observeSteps } from "../../shared/scrollytelling/observeSteps";
  import { trajectoryCopy } from "./copy";
  import { trajectories } from "./data";
  import { trajectoryStorySteps } from "./storySteps";
  import TrajectoryChart from "./TrajectoryChart.svelte";

  const STORY_MEDIA =
    "(min-width: 64rem) and (prefers-reduced-motion: no-preference)";
  const PREVIEW_END_YEAR = 2014;

  const previewSteps = trajectoryStorySteps.filter(
    (step) =>
      (step.kind === "advance" ? step.toYear : step.year) <= PREVIEW_END_YEAR,
  );

  const pauseCopy = {
    es: {
      2012: "Aquella temporada, el Barça ganó la Liga y el Real Zaragoza descendió. Desde entonces, no ha vuelto a Primera.",
      2014: "El Barça ganó la Liga. El Zaragoza se quedó sin ascenso en la final del playoff ante Las Palmas.",
    },
    "en-GB": {
      2012: "Barcelona won La Liga that season, while Real Zaragoza were relegated. Zaragoza have yet to return to the top flight.",
      2014: "Barcelona won La Liga. Real Zaragoza missed out on promotion in the play-off final against Las Palmas.",
    },
  } satisfies Record<Language, Readonly<Record<number, string>>>;

  let { language }: { language: Language } = $props();

  let stepContainer = $state<HTMLElement>();
  let storyEnabled = $state(false);
  let activeIndex = $state(-1);
  let progress = $state(0);

  let chartHeight = $state(0);

  const revealYear = $derived.by(() => {
    if (!storyEnabled) return undefined;

    const step = previewSteps[activeIndex];
    if (!step) return trajectories[0].startYear - 1;

    return step.kind === "advance"
      ? step.fromYear + (step.toYear - step.fromYear) * progress
      : step.year;
  });

  $effect(() => {
    if (!stepContainer) return;

    const steps = Array.from(
      stepContainer.querySelectorAll<HTMLElement>("[data-story-step]"),
    );
    const media = window.matchMedia(STORY_MEDIA);
    let stopObserving: (() => void) | undefined;

    function configure() {
      stopObserving?.();
      stopObserving = undefined;
      storyEnabled = media.matches;
      activeIndex = -1;
      progress = 0;

      if (!media.matches) return;

      stopObserving = observeSteps(steps, {
        onEnter: ({ index, direction }) => {
          activeIndex = index;
          progress = direction === "up" ? 1 : 0;
        },
        onProgress: ({ index, progress: value }) => {
          if (index === activeIndex) progress = value;
        },
        onExit: ({ index, direction }) => {
          if (index !== activeIndex) return;

          if (direction === "up" && index === 0) {
            activeIndex = -1;
          } else {
            progress = direction === "down" ? 1 : 0;
          }
        },
      });
    }

    configure();
    media.addEventListener("change", configure);

    return () => {
      stopObserving?.();
      media.removeEventListener("change", configure);
    };
  });
</script>

<section class="editorial-grid" aria-labelledby="trajectories-title">
  <h2 class="grid-item grid-full" id="trajectories-title">
    {trajectoryCopy[language].title}
  </h2>

  <div class="story grid-item grid-full editorial-grid">
    <div
      class="story-chart grid-item"
      style="--column-span: 4; --wide-column-start: 5; --wide-column-span: 8"
      bind:clientHeight={chartHeight}
      style:--chart-height={`${chartHeight}px`}
    >
      <TrajectoryChart rows={trajectories} {language} {revealYear} />
    </div>

    <div
      class="story-steps grid-item"
      style="--column-span: 4; --wide-column-start: 1; --wide-column-span: 4"
      bind:this={stepContainer}
    >
      {#each previewSteps as step, index (index)}
        <div class="story-step" data-story-step>
          {#if step.kind === "pause" && (step.year === 2012 || step.year === 2014)}
            <p class="story-note" class:active={index === activeIndex}>
              {pauseCopy[language][step.year]}
            </p>
          {/if}
        </div>
      {/each}
    </div>
  </div>
</section>

<style>
  h2,
  .story-note {
    margin: 0;
  }

  .story-note {
    padding-block: var(--space-2);
    border-block-start: 1px solid var(--color-border);
    min-inline-size: 0;
    white-space: normal;
    overflow-wrap: anywhere;
  }

  @media (min-width: 64rem) and (prefers-reduced-motion: no-preference) {
    .story-chart,
    .story-steps {
      --row-start: 1;
    }

    .story-chart {
      position: sticky;
      inset-block-start: max(
        var(--space-3),
        calc((100svh - var(--chart-height)) / 2)
      );
      align-self: start;
    }

    .story-step {
      display: grid;
      grid-template-columns: minmax(0, 1fr);
      align-items: center;
      min-block-size: 48svh;
    }

    .story-note {
      opacity: 0;
      transition: opacity 250ms ease-out;
    }

    .story-note.active {
      opacity: 1;
    }
  }
</style>
