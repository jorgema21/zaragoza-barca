<script lang="ts">
  import { onMount } from "svelte";
  import type { Language } from "@app/language";
  import { lastMeeting, homeName, awayName } from "@report/data/lastMeeting";
  import { lastMeetingCopy } from "./copy";
  let { language }: { language: Language } = $props();
  const es = $derived(language === "es");
  const date = $derived(
    new Intl.DateTimeFormat(language, {
      dateStyle: "long",
      timeZone: "UTC",
    }).format(new Date(lastMeeting.date)),
  );
  let scene: HTMLElement,
    joint: HTMLElement,
    blue: HTMLElement,
    red: HTMLElement;
  const ease = (v: number) => {
    const t = Math.min(1, Math.max(0, v));
    return t * t * (3 - 2 * t);
  };
  function center(el: Element) {
    const r = el.getBoundingClientRect();
    return { x: r.left + r.width / 2, y: r.top + r.height / 2, size: r.width };
  }
  type Spot = ReturnType<typeof center>;
  function move(dot: HTMLElement, a: Spot, b: Spot, t: number) {
    const mix = (x: number, y: number) => x + (y - x) * t;
    dot.style.transform =
      "translate3d(" +
      mix(a.x, b.x) +
      "px," +
      mix(a.y, b.y) +
      "px,0) translate(-50%,-50%) scale(" +
      mix(a.size, b.size) / 10 +
      ")";
  }
  onMount(() => {
    const source = document.querySelector(".history .recent");
    if (!source) return;
    const origin = source;
    const motion = matchMedia("(prefers-reduced-motion: reduce)");
    let frame = 0;
    function update() {
      frame = 0;
      const r = scene.getBoundingClientRect(),
        h = innerHeight;
      const incoming = 1 - r.top / h;
      const outgoing = 1 - r.bottom / h;
      const active =
        !motion.matches && scrollY > 0 && incoming > 0 && outgoing < 1.1;
      document.body.classList.toggle("meeting-motion", active);
      if (!active) {
        document.body.classList.remove("meeting-flight");
        return;
      }
      const mid = center(joint);
      const start = center(origin);
      start.y += scrollY;
      const landing = { ...mid, y: mid.y - Math.max(0, r.top) };
      const travel = ease(incoming / 0.95);
      const split = ease(outgoing / 0.32);
      const tint = (club: string, amount: number) =>
        `color-mix(in srgb, var(--color-editorial-accent), var(--color-club-${club}) ${amount * 100}%)`;
      red.style.backgroundColor = tint(
        "barcelona",
        outgoing > 0 ? split : 1 - travel,
      );
      blue.style.backgroundColor = tint("zaragoza", split);
      const landed = outgoing >= 0.81;
      const a = document.querySelector('[data-origin="39"]');
      const b = document.querySelector('[data-origin="1"]');
      const arrive = !!(a && b && outgoing > 0);
      const fade = ease((incoming - 0.74) / 0.25) * (1 - ease(outgoing / 0.36));
      scene.style.setProperty("--fade", String(fade));
      document.body.style.setProperty(
        "--history-ink",
        String(
          (0.085 + 0.43 * ease(incoming / 0.24)) *
            (1 - ease((incoming - 0.24) / 0.36)),
        ),
      );
      document.body.style.setProperty(
        "--cover-exit",
        String(1 - ease(incoming / 0.28)),
      );
      if (arrive) {
        red.style.boxShadow = "none";
        const destA = center(a),
          destB = center(b);
        const fly = (dot: HTMLElement, dest: Spot, sign: number) => {
          const lift = mid.y + Math.max(0, h - r.bottom);
          const t = ease((outgoing - 0.18) / 0.62);
          const target = {
            ...dest,
            y: Math.min(dest.y, h * 0.88) + Math.max(0, dest.y - h * 0.88) * t,
          };
          move(
            dot,
            { x: mid.x, y: lift + sign * split * 72, size: mid.size },
            target,
            t,
          );
          dot.style.opacity = landed ? "0" : "1";
        };
        fly(blue, destA, 1);
        fly(red, destB, -1);
      } else {
        move(red, start, landing, travel);
        red.style.boxShadow =
          "0 0 0 5px rgba(121,43,59," + 0.2 * Math.sin(Math.PI * travel) + ")";
        red.style.opacity = String(ease(incoming / 0.09));
        blue.style.opacity = "0";
      }
      document.body.classList.toggle("meeting-flight", !landed);
    }
    function schedule() {
      if (!frame) frame = requestAnimationFrame(update);
    }
    const resize = new ResizeObserver(schedule);
    resize.observe(scene);
    resize.observe(document.body);
    window.addEventListener("scroll", schedule, { passive: true });
    window.addEventListener("resize", schedule);
    motion.addEventListener("change", schedule);
    update();
    return () => {
      resize.disconnect();
      cancelAnimationFrame(frame);
      window.removeEventListener("scroll", schedule);
      window.removeEventListener("resize", schedule);
      motion.removeEventListener("change", schedule);
      document.body.classList.remove("meeting-motion", "meeting-flight");
    };
  });
</script>

<section id="last-meeting" class="last-meeting" bind:this={scene} tabindex="-1">
  <div class="stage">
    <time datetime={lastMeeting.date}>{date}</time>
    <p class="venue">
      La Romareda · {es ? "Liga · Jornada 31" : "La Liga · Matchday 31"}
    </p>
    <div
      class="board"
      role="img"
      aria-label={lastMeetingCopy[language].scoreLabel}
    >
      <strong>{homeName}</strong><b>{lastMeeting.homeGoals}</b><i
        bind:this={joint}
      ></i><b>{lastMeeting.awayGoals}</b><strong>{awayName}</strong>
    </div>
    <p class="story">
      {es
        ? "Thiago abrió el marcador y Tello lo cerró con un doblete. Aquella temporada terminó con el Barça campeón de Liga y el Zaragoza en Segunda. Era el comienzo de una larga separación."
        : "Thiago opened the scoring and Tello added two more. By the end of the season, Barça were league champions and Zaragoza had been relegated to the second tier. It was the beginning of a long separation."}
    </p>
  </div>
  <span bind:this={blue} aria-hidden="true"></span><span
    bind:this={red}
    aria-hidden="true"
  ></span>
</section>

<style>
  section {
    text-align: center;
    min-height: 145svh;
  }
  .stage {
    position: sticky;
    top: 0;
    min-height: 100svh;
    display: flex;
    flex-direction: column;
    justify-content: center;
    align-items: center;
    padding: 5rem 0 2rem;
  }
  time {
    font: 700 clamp(1.75rem, 4vw, 3rem)/1.2 var(--font-display);
    color: var(--color-editorial-accent);
  }
  .venue {
    font-size: var(--font-size-legend);
    color: var(--color-text-secondary);
    margin-top: 0.45rem;
  }
  .board {
    display: grid;
    grid-template-columns: 1fr auto auto auto 1fr;
    width: 100%;
    align-items: center;
    gap: clamp(0.65rem, 2vw, 2rem);
    margin: clamp(2rem, 6svh, 4rem) 0;
  }
  strong {
    color: var(--color-club-zaragoza);
    text-align: right;
    font-size: clamp(1rem, 2.4vw, 1.8rem);
  }
  strong:last-child {
    text-align: left;
    color: var(--color-club-barcelona);
  }
  b {
    font: 700 clamp(6rem, 14vw, 11rem)/1 var(--font-display);
    color: var(--color-heading);
  }
  i {
    translate: 0 clamp(8px, 1.45vw, 18px);
  }
  :global(body.meeting-motion .history b:not(.trail):not(.recent)) {
    opacity: var(--history-ink) !important;
  }
  :global(body.meeting-motion section:has(.history) .cover),
  :global(body.meeting-motion section:has(.history) footer) {
    opacity: var(--cover-exit);
  }
  i,
  span {
    display: block;
    width: clamp(0.75rem, 1.4vw, 1.25rem);
    aspect-ratio: 1;
    border-radius: 50%;
    background: var(--color-editorial-accent);
  }
  .story {
    max-width: 39ch;
    text-wrap: balance;
    font-size: calc(var(--font-size-lead) * 0.9);
    line-height: 1.55;
  }
  span {
    display: none;
    position: fixed;
    top: 0;
    left: 0;
    width: 10px;
    pointer-events: none;
    z-index: 3;
  }
  span:first-of-type {
    background: var(--color-club-zaragoza);
  }
  :global(body.meeting-motion) span {
    display: block;
  }
  :global(body.meeting-motion) i {
    visibility: hidden;
  }
  :global(body.meeting-motion) .stage {
    opacity: var(--fade, 1);
  }
  :global(body.meeting-motion .history .recent) {
    visibility: hidden;
  }
  :global(body.meeting-motion.meeting-flight .trajectories .milestone),
  :global(body.meeting-motion.meeting-flight [data-origin]) {
    opacity: 0;
  }
  @media (max-width: 42rem) {
    .board {
      grid-template-columns: 1fr auto 1fr;
      gap: 0.55rem;
    }
    strong {
      grid-row: 2;
      text-align: center;
      font-size: 0.96rem;
    }
    strong:last-child {
      grid-column: 3;
      text-align: center;
    }
    b {
      grid-row: 1;
    }
    i {
      grid-column: 2;
      grid-row: 1;
    }
    .story {
      font-size: 1.1rem;
    }
  }
  @media (prefers-reduced-motion: reduce) {
    section {
      min-height: 0;
    }
    .stage {
      position: static;
      min-height: 75svh;
    }
  }
  @media (min-width: 64rem) {
    .story {
      white-space: pre-line;
      max-width: 44ch;
    }
  }
</style>
