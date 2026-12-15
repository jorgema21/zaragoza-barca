<script lang="ts">
  import type { Language } from "@app/language";

  import { trajectoryNoteCopy, trajectoryCopy } from "./copy";
  import { trajectories } from "./data";
  import TrajectoryChart from "./components/TrajectoryChart.svelte";
  import { mobileStepHeights, trajectoryStorySteps } from "./story";

  const DESKTOP_MEDIA = "(min-width: 64rem)";
  const REDUCED_MOTION_MEDIA = "(prefers-reduced-motion: reduce)";

  let { language }: { language: Language } = $props();

  let stepContainer = $state<HTMLElement>();
  let desktopLayout = $state(false);
  let storyEnabled = $state(false);
  let activeIndex = $state(-1);
  let progress = $state(0);
  let reservedHeight = $state(0);
  let chartHeight = $state(0);

  const leaders = trajectories.filter(
    (row) => row.season === "2026-27" && row.position === 1,
  );
  const showClosing = leaders.length === 2;
  const closing = $derived(
    showClosing && activeIndex === trajectoryStorySteps.length,
  );
  const closingText = $derived(
    language === "es"
      ? "Trece años después, ambos lideran sus respectivas ligas. Los separan dos categorías."
      : "Thirteen years later, both lead their respective leagues. Two tiers separate them.",
  );
  const orientation = $derived(desktopLayout ? "horizontal" : "vertical");
  const activeStep = $derived(trajectoryStorySteps[activeIndex]);
  const activePause = $derived(
    storyEnabled && activeStep?.kind === "pause" ? activeStep : undefined,
  );
  const activeMilestones = $derived(activePause?.milestones ?? []);
  let noteHeight = $state(0);
  const notes = $derived(trajectoryStorySteps.flatMap((step, index) =>
    step.kind === "pause" && step.noteId
      ? [{ index, text: trajectoryNoteCopy[language][step.noteId] }] : []
  ).concat(showClosing ? [{ index: trajectoryStorySteps.length, text: closingText }] : []));

  const revealYear = $derived.by(() => {
    if (!storyEnabled) return undefined;
    if (closing) return 2026;
    if (!activeStep) return trajectories[0].startYear - 1;

    if (activeStep.kind === "advance") {
      const { fromYear, toYear } = activeStep;
      return fromYear + (toYear - fromYear) * progress;
    }

    return activeStep.year;
  });

  $effect(() => {
    if (!stepContainer) return;

    const steps = Array.from(
      stepContainer.querySelectorAll<HTMLElement>("[data-story-step]"),
    );
    const desktop = window.matchMedia(DESKTOP_MEDIA);
    const reducedMotion = window.matchMedia(REDUCED_MOTION_MEDIA);
    let stopObserving: (() => void) | undefined;

    function configure() {
      stopObserving?.();
      stopObserving = undefined;

      desktopLayout = desktop.matches;
      storyEnabled = !reducedMotion.matches && steps.length > 0;
      activeIndex = -1;
      progress = 0;

      if (reducedMotion.matches || steps.length === 0) return;

      let frame = 0;
      let current: number | undefined;
      let last = 0;
      function draw(now: number) {
        frame = 0;
        const center = window.innerHeight / 2;
        const first = steps[0].getBoundingClientRect().top;
        const end = steps[steps.length - 1].getBoundingClientRect().bottom;
        const goal = center - first;
        if (
          current === undefined ||
          Math.abs(goal - current) > window.innerHeight * 0.8 ||
          first > center + 100 ||
          end < center - 100
        )
          current = goal;
        const dt = last ? Math.min(40, now - last) : 16;
        last = now;
        current += (goal - current) * (1 - Math.exp(-dt / 65));
        if (Math.abs(goal - current) < 0.25) current = goal;
        else schedule();
        const y = first + current;
        if (y < first) {
          activeIndex = -1;
          progress = 0;
          return;
        }
        if (y >= end) {
          activeIndex = steps.length - 1;
          progress = 1;
          return;
        }
        for (let i = 0; i < steps.length; i++) {
          const box = steps[i].getBoundingClientRect();
          if (y < box.bottom) {
            activeIndex = i;
            progress = Math.max(0, (y - box.top) / Math.max(1, box.height));
            break;
          }
        }
      }
      function schedule() {
        if (!frame) frame = requestAnimationFrame(draw);
      }
      const observer = new ResizeObserver(schedule);
      observer.observe(document.body);
      observer.observe(steps[0].parentElement!);
      window.addEventListener("scroll", schedule, { passive: true });
      window.addEventListener("resize", schedule);
      schedule();
      stopObserving = () => {
        observer.disconnect();
        cancelAnimationFrame(frame);
        window.removeEventListener("scroll", schedule);
        window.removeEventListener("resize", schedule);
      };
    }

    configure();
    desktop.addEventListener("change", configure);
    reducedMotion.addEventListener("change", configure);

    return () => {
      stopObserving?.();
      desktop.removeEventListener("change", configure);
      reducedMotion.removeEventListener("change", configure);
    };
  });
</script>

<section
  class="trajectories editorial-grid"
  aria-labelledby="trajectories-title"
>
  <h2
    class="grid-item"
    id="trajectories-title"
    style="--column-span: 4; --wide-column-start: 2; --wide-column-span: 10"
  >
    {trajectoryCopy[language].title}
  </h2>

  <div class="story-stage grid-item grid-full editorial-grid">
    <div
      class="story-chart grid-item"
      style="--column-span: 4; --wide-column-start: 5; --wide-column-span: 8"
      bind:clientHeight={chartHeight}
      style:--chart-height={`${chartHeight}px`}
    >
      <div
        class="switcher-clearance"
        aria-hidden="true"
        bind:clientHeight={reservedHeight}
      ></div>
      <TrajectoryChart
        reservedHeight={reservedHeight + (desktopLayout ? 0 : noteHeight)}
        rows={trajectories}
        {language}
        {orientation}
        {revealYear}
        {activeMilestones}
      />
    </div>

    <div class="narrative grid-item" bind:clientHeight={noteHeight}
      style="--column-span: 4; --wide-column-start: 1; --wide-column-span: 4"
      style:--caption-height={`${noteHeight}px`}>
      {#each notes as note (note.index)}
        <p class:active={activeIndex === note.index && (!closing || progress < 0.94)}
          class:past={activeIndex > note.index || (closing && progress >= 0.94)}>
          {note.text}
        </p>
      {/each}
    </div>
    <div
      class="story-steps grid-item"
      style="--column-span: 4; --wide-column-start: 1; --wide-column-span: 4"
      bind:this={stepContainer}
    >
      {#each trajectoryStorySteps as step, index (index)}
        <div
          class="story-step"
          class:pause={step.kind === "pause"}
          data-story-step
          style:--mobile-step-height={`${mobileStepHeights[index]}px`}
        >
          {#if step.kind === "pause" && step.noteId}
            <p class="story-note" class:active={index === activeIndex}>
              {trajectoryNoteCopy[language][step.noteId]}
            </p>
          {/if}
        </div>
      {/each}
      {#if showClosing}
        <div class="story-step closing-step" data-story-step>
          <p class="story-note" class:active={closing && progress < 0.94}>
            {closingText}
          </p>
        </div>
      {/if}
    </div>
  </div>

</section>

<style>
  .trajectories {
    --grid-row-gap: clamp(var(--space-8), 4vw, var(--space-12));
  }

  .switcher-clearance {
    position: absolute;
    inline-size: 0;
    block-size: calc(var(--switcher-space) + var(--space-6));
    pointer-events: none;
  }

  h2 {
    scroll-margin-block-start: var(--switcher-space);
    text-align: center;
  }

  .story-stage {
    --grid-row-gap: var(--space-4);
  }

  .story-steps {
    display: grid;
    gap: var(--space-4);
  }

  .story-step:empty {
    display: none;
  }

  .story-note {
    min-inline-size: 0;
    padding-block: var(--space-4);
    border-block-start: 1px solid var(--color-border);
    font-size: calc(var(--font-size-note) * 0.9);
    line-height: var(--line-height-note);
    text-wrap: pretty;
    overflow-wrap: anywhere;
  }

  @media (prefers-reduced-motion: no-preference) {
    .story-chart,
    .story-steps {
      --row-start: 1;
    }

    .story-chart {
      position: sticky;
      inset-block-start: max(
        var(--switcher-space),
        calc((100svh - var(--chart-height)) / 2)
      );
      align-self: start;
    }

    .story-steps {
      gap: 0;
      padding-block-end: 50dvh;
    }
  }

  @media (width < 64rem) and (min-height: 36.01rem) and (prefers-reduced-motion: no-preference) {
    .story-steps {
      padding-block-start: 52svh;
      pointer-events: none;
    }

    .story-chart,
    .story-steps {
      --column-start: 1;
    }

    .story-step,
    .story-step:empty {
      display: block;
      min-block-size: var(--mobile-step-height);
    }



  }

  @media (min-width: 64rem) and (prefers-reduced-motion: no-preference) {
    .story-step,
    .story-step:empty {
      display: grid;
      grid-template-columns: minmax(0, 1fr);
      align-items: center;
      min-block-size: 24svh;
    }

    .story-step.pause {
      min-block-size: 48svh;
    }

  }
  @media (min-height: 36.01rem) and (prefers-reduced-motion: no-preference) {
    .story-steps {
      padding-block-end: calc(50dvh + 95svh);
    }
  }
  @media (prefers-reduced-motion: no-preference) {
    .story-steps .closing-step {
      min-block-size: 70svh;
    }
  }
  .narrative { display: none; }
  @media (min-height: 36.01rem) and (prefers-reduced-motion: no-preference) {
    .story-steps .story-note { display: none; }
    .narrative {
      display: grid;
      --row-start: 1;
      grid-row: 1;
      align-self: start;
      position: sticky;
      top: calc(50svh - var(--caption-height) / 2);
      pointer-events: none;
    }
  }
  @media (width < 64rem) and (min-height: 36.01rem) and (prefers-reduced-motion: no-preference) {
    .story-chart { inset-block-start: var(--switcher-space); }
    .narrative { grid-column: 1 / -1; top: calc(100svh - var(--caption-height)); }
    .story-steps .story-step.pause { min-block-size: min(var(--mobile-step-height), 72svh); }
  }
  .narrative p {
    margin: 0;
    grid-area: 1 / 1;
    opacity: 0;
    min-inline-size: 0;
    padding-block: var(--space-4);
    border-block-start: 1px solid var(--color-border);
    font-size: calc(var(--font-size-note) * 0.9);
    line-height: var(--line-height-note);
    text-wrap: pretty;
    overflow-wrap: anywhere;
  }
  .narrative p.active { opacity: 1; }
  @media (min-width: 64rem) {
    .narrative p { padding-block: var(--space-6); }
  }
  @media (min-height: 36.01rem) {
    .narrative p:not(.active) { visibility: hidden; pointer-events: none; }
  }
  @media (min-height: 36.01rem) and (prefers-reduced-motion: no-preference) {
    .narrative p {
      transform: translateY(9px);
      transition: opacity 190ms ease-in, transform 230ms ease-in, visibility 0s 230ms;
    }
    .narrative p.past {
      transform: translateY(-9px);
    }
    .narrative p.active {
      transform: translateY(0);
      transition: opacity 290ms ease-out 150ms, transform 340ms ease-out 120ms, visibility 0s;
    }
  }
</style>
