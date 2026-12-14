<script lang="ts">
  import { onMount } from "svelte";
  import type { Language } from "./language";

  let { language }: { language: Language } = $props();

  type Chapter = {
    id: string;
    es: string;
    en: string;
    start: number;
    target: number;
  };
  const chapters: Chapter[] = [
    { id: "home", es: "Inicio", en: "Home", start: 0, target: 0 },
    {
      id: "last-meeting",
      es: "Último partido",
      en: "Last meeting",
      start: 0,
      target: 0,
    },
    {
      id: "trajectories-title",
      es: "Trayectorias",
      en: "League paths",
      start: 0,
      target: 0,
    },
    {
      id: "calendar-title",
      es: "Historial",
      en: "History",
      start: 0,
      target: 0,
    },
    {
      id: "calendar-title",
      es: "Copa",
      en: "Cup ties",
      start: 10.5,
      target: 11.6,
    },
    {
      id: "calendar-title",
      es: "Rachas",
      en: "Streaks",
      start: 16.5,
      target: 17.1,
    },
    {
      id: "episodes-title",
      es: "Historias",
      en: "Stories",
      start: 0,
      target: 0,
    },
    { id: "explorer", es: "Explorar", en: "Explore", start: 0, target: 0 },
    {
      id: "scorers-title",
      es: "Goleadores",
      en: "Top scorers",
      start: 0,
      target: 0,
    },
    {
      id: "both-title",
      es: "Dos camisetas",
      en: "Both shirts",
      start: 0,
      target: 0,
    },
    {
      id: "faces-title",
      es: "Conocidos",
      en: "Familiar faces",
      start: 0,
      target: 0,
    },
    {
      id: "form-title",
      es: "Actualidad",
      en: "Recent form",
      start: 0,
      target: 0,
    },
    {
      id: "performance-title",
      es: "Ataque y defensa",
      en: "Attack & defence",
      start: 0,
      target: 0,
    },
    {
      id: "current-scorers-title",
      es: "Artilleros",
      en: "This season",
      start: 0,
      target: 0,
    },
    {
      id: "reunion-title",
      es: "Reencuentro",
      en: "Reunion",
      start: 0,
      target: 0,
    },
  ];
  let rail = $state<HTMLDivElement>();
  let list = $state<Chapter[]>([]);
  let active = $state(0);
  let shown = $state(false);
  let fill = $state(0);
  let pauseUntil = 0;
  let reduced = false;
  let drag: { x: number; left: number; moved: boolean } | undefined;
  let ignoreClick = false;

  function position(ch: Chapter, jump: boolean) {
    if (ch.id === "home") return 0;
    const element = document.getElementById(ch.id);
    if (!element) return Infinity;
    if (ch.id === "calendar-title") {
      const calendar = element.closest(".calendar");
      const stage = calendar?.querySelector<HTMLElement>(".stage");
      if (calendar && stage) {
        const rect = calendar.getBoundingClientRect();
        const unit = Math.max(0, rect.height - stage.offsetHeight) / 23;
        return (
          window.scrollY +
          rect.top +
          unit * (jump ? ch.target : ch.start) -
          (jump ? 0 : 1)
        );
      }
    }
    if (ch.id === "episodes-title" && element.closest(".pinned"))
      return (
        window.scrollY + element.closest(".reel")!.getBoundingClientRect().top
      );
    const offset = (rail?.offsetHeight ?? 56) + 16;
    return Math.max(
      0,
      window.scrollY +
        element.getBoundingClientRect().top -
        (jump ? offset : Math.max(offset + 2, window.innerHeight * 0.24)),
    );
  }

  function center(index: number, instant = false) {
    const container = rail;
    const item = container?.querySelectorAll("button")[index];
    if (!container || !item) return;
    container.scrollTo({
      left:
        container.scrollLeft +
        item.getBoundingClientRect().left -
        container.getBoundingClientRect().left +
        (item.offsetWidth - container.clientWidth) / 2,
      behavior: instant || reduced ? "instant" : "smooth",
    });
  }

  function jump(ch: Chapter, i: number, event: MouseEvent) {
    if (ignoreClick && event.detail) {
      ignoreClick = false;
      return;
    }
    const top = position(ch, true);
    if (!Number.isFinite(top)) return;
    pauseUntil = 0;
    window.scrollTo({ top, behavior: "instant" });
    center(i);
    if (event.detail === 0 || ch.id === "home") {
      const dest =
        ch.id === "home"
          ? document.querySelector("h1")
          : document.getElementById(ch.id);
      if (dest instanceof HTMLElement) {
        if (!dest.hasAttribute("tabindex")) dest.tabIndex = -1;
        dest.focus({ preventScroll: true });
      }
    }
  }

  function pause() {
    pauseUntil = performance.now() + 2200;
  }
  function wheel(e: WheelEvent) {
    if (e.deltaX || e.shiftKey) pause();
  }
  function begin(e: PointerEvent) {
    pause();
    ignoreClick = false;
    if (e.pointerType === "mouse" && e.button === 0 && rail)
      drag = { x: e.clientX, left: rail.scrollLeft, moved: false };
  }
  function move(e: PointerEvent) {
    if (!drag || !rail || !e.buttons) return;
    const dx = e.clientX - drag.x;
    if (Math.abs(dx) > 5 && !drag.moved) {
      drag.moved = true;
      rail.setPointerCapture(e.pointerId);
      ignoreClick = true;
    }
    if (drag.moved) {
      rail.scrollLeft = drag.left - dx;
      pause();
    }
  }
  function finish() {
    drag = undefined;
  }
  function keys(event: KeyboardEvent, i: number) {
    const next =
      event.key === "ArrowLeft"
        ? i - 1
        : event.key === "ArrowRight"
          ? i + 1
          : event.key === "Home"
            ? 0
            : event.key === "End"
              ? list.length - 1
              : null;
    if (next === null) return;
    event.preventDefault();
    pause();
    rail?.querySelectorAll("button")[next]?.focus({ preventScroll: true });
    if (next >= 0 && next < list.length) center(next);
  }

  onMount(() => {
    const motion = window.matchMedia("(prefers-reduced-motion: reduce)");
    let frame = 0;
    let previous = -1;
    let manual = false;
    let lastY = window.scrollY;
    function measure() {
      frame = 0;
      reduced = motion.matches;
      const y = window.scrollY;
      const vertical = Math.abs(y - lastY) > 0.5;
      lastY = y;
      const locations = list.map((ch) => position(ch, false));
      const end = Math.max(
        0,
        document.documentElement.scrollHeight - window.innerHeight,
      );
      if (locations.length < 2) return;
      const last = locations.length - 1;
      locations[last] = Math.min(locations[last], end);
      let i = 0;
      while (i < last && y >= locations[i + 1]) i++;
      if (y >= end - 1 && end > 0) i = last;
      active = i;
      shown =
        y > 0 && y >= Math.max(1, locations[1] - window.innerHeight * 0.08);
      const part =
        i === last
          ? 0
          : Math.min(
              1,
              Math.max(
                0,
                (y - locations[i]) /
                  Math.max(1, locations[i + 1] - locations[i]),
              ),
            );
      fill = (100 * (i + part)) / last;
      if ((performance.now() < pauseUntil || drag) && previous >= 0) {
        manual = true;
      } else if (previous !== i || (manual && vertical)) {
        center(i, previous < 0);
        manual = false;
      }
      previous = i;
    }
    function schedule() {
      if (!frame) frame = requestAnimationFrame(measure);
    }
    function refresh() {
      list = chapters.filter(
        (ch) => ch.id === "home" || document.getElementById(ch.id),
      );
      previous = -1;
      schedule();
    }
    const observer = new ResizeObserver(refresh);
    observer.observe(document.body);
    const container = rail;
    if (container) {
      observer.observe(container);
      container.addEventListener("pointerdown", begin);
      container.addEventListener("pointermove", move);
      container.addEventListener("wheel", wheel, { passive: true });
    }
    refresh();
    window.addEventListener("scroll", schedule, { passive: true });
    window.addEventListener("resize", refresh);
    window.addEventListener("pointerup", finish);
    window.addEventListener("pointercancel", finish);
    motion.addEventListener("change", schedule);
    return () => {
      observer.disconnect();
      container?.removeEventListener("pointerdown", begin);
      container?.removeEventListener("pointermove", move);
      container?.removeEventListener("wheel", wheel);
      window.removeEventListener("scroll", schedule);
      window.removeEventListener("resize", refresh);
      window.removeEventListener("pointerup", finish);
      window.removeEventListener("pointercancel", finish);
      motion.removeEventListener("change", schedule);
      cancelAnimationFrame(frame);
    };
  });
</script>

<nav
  class:shown
  aria-label={language === "es" ? "Capítulos del reportaje" : "Report chapters"}
  inert={!shown}
>
  <div class="rail" bind:this={rail}>
    <div class="track" style:--filled={fill + "%"}>
      {#each list as ch, i (ch.es)}
        <button
          type="button"
          class:passed={i < active}
          aria-current={i === active ? "step" : undefined}
          onclick={(event) => jump(ch, i, event)}
          onkeydown={(event) => keys(event, i)}
        >
          <span>{language === "es" ? ch.es : ch.en}</span>
        </button>
      {/each}
    </div>
  </div>
</nav>

<style>
  nav {
    position: fixed;
    inset: 0 0 auto;
    z-index: 9;
    padding-top: max(var(--space-2), env(safe-area-inset-top, 0px));
    background: var(--color-background);
    visibility: hidden;
    opacity: 0;
    transition:
      opacity 0.28s,
      visibility 0.28s;
    --reserve: calc(
      max(var(--page-gutter), env(safe-area-inset-right, 0px)) + 7rem
    );
  }
  nav.shown {
    visibility: visible;
    opacity: 1;
  }
  .rail {
    --gap: 7.6rem;
    position: relative;
    max-width: calc(7 * var(--gap));
    margin: auto;
    width: calc(100% - 2 * var(--reserve));
    overflow-x: auto;
    overflow-y: hidden;
    scrollbar-width: none;
    overscroll-behavior-x: contain;
    user-select: none;
    mask-image: linear-gradient(
      to right,
      transparent,
      #000 5%,
      #000 95%,
      transparent
    );
  }
  .rail::-webkit-scrollbar {
    display: none;
  }
  .track {
    display: flex;
    width: max-content;
    position: relative;
    margin-inline: calc(50% - var(--gap) / 2);
  }
  .track::before {
    content: "";
    position: absolute;
    inset-inline: calc(var(--gap) / 2);
    top: 0.62rem;
    height: 2px;
    background: linear-gradient(
      to right,
      var(--color-editorial-accent) var(--filled),
      var(--pending) var(--filled)
    );
  }
  .track {
    --pending: color-mix(
      in srgb,
      var(--color-editorial-accent) 35%,
      var(--color-background)
    );
  }
  button {
    position: relative;
    width: var(--gap);
    height: 3.4rem;
    display: flex;
    flex-direction: column;
    align-items: center;
    padding: 0 0.14rem;
    border: none;
    background: none;
    cursor: pointer;
    color: var(--color-text-secondary);
    font: inherit;
    font-size: 0.81rem;
    line-height: 1.08;
  }
  button::before {
    content: "";
    flex: none;
    width: 0.5rem;
    height: 0.5rem;
    border-radius: 50%;
    background: var(--pending);
    margin: calc(0.37rem + 1px) auto 0.36rem;
    transition:
      transform 0.28s,
      background 0.28s;
  }
  button.passed::before,
  button[aria-current]::before {
    background: var(--color-editorial-accent);
  }
  button.passed {
    color: var(--color-heading);
  }
  button[aria-current] {
    color: var(--color-editorial-accent);
    font-weight: 700;
  }
  button[aria-current]::before {
    transform: scale(1.55);
  }
  button:focus-visible {
    outline-offset: -2px;
  }
  span {
    text-wrap: balance;
  }
  @media (hover: hover) {
    button:hover {
      color: var(--color-editorial-accent);
    }
  }
  @media (max-width: 55rem) {
    .rail {
      width: calc(100% - var(--reserve));
      margin-left: 0;
      --gap: clamp(4.5rem, calc((100vw - var(--reserve)) / 3), 6.5rem);
    }
    button {
      font-size: 0.75rem;
    }
  }
  @media (prefers-reduced-motion: reduce) {
    nav,
    button::before {
      transition: none;
    }
  }

  /* navigation-alignment */
  .rail {
    max-width: 57rem;
    --gap: calc(57rem / 7);
  }

  button:focus:not(:focus-visible) {
    outline: none;
  }

  @media (max-width: 55rem) {
    .rail {
      margin-inline-start: var(--page-gutter);
      width: calc(100% - var(--reserve) - var(--page-gutter));
      --gap: clamp(
        4.25rem,
        calc((100vw - var(--reserve) - var(--page-gutter)) / 3),
        6.5rem
      );
    }
  }
</style>
