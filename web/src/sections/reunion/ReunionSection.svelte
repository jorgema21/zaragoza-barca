<script lang="ts">
  import { onMount } from "svelte";
  import type { Language } from "@app/language";
  import barcelonaCrest from "@assets/crests/fc-barcelona.svg";
  import zaragozaCrest from "@assets/crests/real-zaragoza.svg";
  import { introCopy } from "@sections/intro/copy";
  import { clubName, nextMeeting } from "@report/data/lastMeeting";
  import scorers from "@data/currentScorers.json";

  let { language }: { language: Language } = $props();
  const es = $derived(language === "es");
  const copy = $derived(introCopy[language]);
  const dates = $derived(
    new Intl.DateTimeFormat(language, { dateStyle: "long", timeZone: "UTC" }),
  );
  const cutoff = scorers[0].cutoffDate;
  let mistTitle = $state<HTMLHeadingElement>();
  let revealed = $state(false);
  const testing =
    import.meta.env.DEV &&
    new URLSearchParams(window.location.search).has("pruebaCierre");
  let restart = $state(0);

  onMount(() => {
    const title = mistTitle;
    if (!title) {
      revealed = true;
      return;
    }
    let frame = 0;
    function measure() {
      frame = 0;
      const rect = title?.getBoundingClientRect();
      if (!rect) return;
      const y = rect.top + rect.height / 2;
      const h = window.innerHeight;
      const end =
        window.scrollY + h >= document.documentElement.scrollHeight - 2;
      if (y <= h * 0.72 || end) revealed = true;
      else if (y >= h * 0.87) revealed = false;
    }
    function schedule() {
      if (!frame) frame = requestAnimationFrame(measure);
    }
    window.addEventListener("scroll", schedule, { passive: true });
    window.addEventListener("resize", schedule);
    schedule();
    return () => {
      window.removeEventListener("scroll", schedule);
      window.removeEventListener("resize", schedule);
      cancelAnimationFrame(frame);
    };
  });
</script>

<section aria-labelledby="reunion-title">
  <div class="finale" class:revealed>
    <p class="date">
      <time datetime={nextMeeting.date}>
        {dates.format(new Date(nextMeeting.date))}
      </time> · Copa del Rey
    </p>
    <h2 id="reunion-title" bind:this={mistTitle}>
      {#key restart}<span>{copy.title}</span><i class="mist" aria-hidden="true"
        ></i>{/key}
    </h2>
    {#key restart}
      <div class="board">
        <div class="club">
          <img src={zaragozaCrest} alt="" width="140" height="140" />
          <span>{clubName("39")}</span>
        </div>
        <div class="score" aria-hidden="true">
          <span>—</span><i>·</i><span>—</span>
        </div>
        <div class="club">
          <img src={barcelonaCrest} alt="" width="140" height="140" />
          <span>{clubName("1")}</span>
        </div>
      </div>
      <p class="last">
        {copy.elapsedValues[0]}{es
          ? " después, otra vez frente a frente."
          : " later, they meet again."}
      </p>
    {/key}
    {#if testing}
      <button
        type="button"
        onclick={() => {
          revealed = true;
          restart += 1;
        }}
      >
        Repetir animación
      </button>
    {/if}
  </div>
  <p class="cutoff">
    {es ? "Resultados hasta el" : "Results through"}
    <time datetime={cutoff}>{dates.format(new Date(cutoff))}</time>
  </p>
</section>

<style>
  section {
    border-block-start: 1px solid var(--color-border);
    margin-block-start: var(--space-6);
    min-height: calc(100svh - 5rem);
    display: grid;
    grid-template-rows: 1fr auto;
    align-items: center;
    text-align: center;
    container-type: inline-size;
  }
  .finale {
    padding: clamp(3rem, 9svh, 7rem) 0;
  }
  p {
    margin: 0;
    text-wrap: balance;
  }
  .date,
  .cutoff {
    font-size: var(--font-size-interface);
    color: var(--color-text-secondary);
  }
  h2 {
    margin: 1rem 0 0;
    color: var(--color-heading);
    font: 700 clamp(1.6rem, 9cqw, 6.6rem)/1.07 var(--font-display);
    text-transform: uppercase;
    scroll-margin-top: 6rem;
  }
  .board {
    --crest: clamp(3.75rem, 19cqw, 9rem);
    display: grid;
    grid-template-columns: 1fr auto 1fr;
    gap: clamp(0.25rem, 3cqw, 2rem);
    align-items: start;
    max-width: 42rem;
    margin: clamp(2rem, 6svh, 4rem) auto;
  }
  .club {
    display: grid;
    justify-items: center;
    gap: 1rem;
    font-weight: 700;
    font-size: clamp(0.78rem, 3.55cqw, 1.1rem);
    line-height: 1.25;
    text-wrap: balance;
  }
  img {
    width: var(--crest);
    height: var(--crest);
    object-fit: contain;
    filter: saturate(0.78);
  }
  .score {
    display: flex;
    align-items: center;
    justify-content: center;
    gap: 0.12em;
    height: var(--crest);
    font: 700 clamp(2rem, 11cqw, 5.75rem)/1 var(--font-display);
  }
  i {
    color: var(--color-editorial-accent);
    font-style: normal;
  }
  .last {
    font: 700 clamp(1.45rem, 4.7cqw, 2.4rem)/1.18 var(--font-display);
    font-variant-numeric: lining-nums;
    color: var(--color-editorial-accent);
    max-width: 32ch;
    margin-inline: auto;
  }
  .cutoff {
    padding-block-end: 2rem;
  }

  button {
    margin-top: 1rem;
    font: inherit;
    color: var(--color-editorial-accent);
    background: transparent;
    border: 1px solid currentColor;
    padding: 0.45rem;
    cursor: pointer;
  }
  h2 {
    position: relative;
    isolation: isolate;
  }
  h2 span {
    display: block;
  }
  .mist {
    display: none;
  }
  @media (prefers-reduced-motion: no-preference) {
    h2 span {
      opacity: 0;
      filter: blur(16px);
      transition:
        opacity 0.65s 0.22s,
        filter 0.85s 0.22s;
    }
    .mist {
      display: block;
      position: absolute;
      inset: -25% 0;
      pointer-events: none;
      background:
        radial-gradient(
          ellipse at 30% 54%,
          var(--color-background) 12%,
          transparent 55%
        ),
        radial-gradient(
          ellipse at 74% 44%,
          var(--color-background) 9%,
          transparent 54%
        );
      opacity: 0.8;
      transition: opacity 0.75s;
    }
    .club {
      opacity: 0;
      transform: translateY(38px);
      transition:
        opacity 0.48s 0.12s,
        transform 0.7s 0.12s;
    }
    .score span,
    .score i,
    .last {
      opacity: 0;
      transition: opacity 0.35s;
    }
    .revealed h2 span {
      opacity: 1;
      filter: none;
      animation: clear-title 2.5s ease-in-out both;
      transition: none;
    }
    .revealed .mist {
      animation: drift 2.6s ease-in-out both;
      transition: none;
    }
    .revealed .club {
      opacity: 1;
      transform: none;
      animation: rise 1.65s 0.95s cubic-bezier(0.2, 0.7, 0.25, 1) both;
      transition: none;
    }
    .revealed .score span,
    .revealed .score i,
    .revealed .last {
      opacity: 1;
      animation: appear 0.85s 2s both;
      transition: none;
    }
    .revealed .last {
      animation-delay: 2.55s;
    }
    @keyframes clear-title {
      0% {
        opacity: 0;
        filter: blur(20px);
      }
      35% {
        opacity: 0.72;
        filter: blur(10px);
      }
      100% {
        opacity: 1;
        filter: blur(0);
      }
    }
    @keyframes drift {
      from {
        opacity: 0.9;
        transform: scaleX(0.82);
      }
      to {
        opacity: 0;
        transform: scaleX(1);
      }
    }
    @keyframes rise {
      from {
        opacity: 0;
        transform: translateY(38px);
      }
      to {
        opacity: 1;
        transform: translateY(0);
      }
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
</style>
