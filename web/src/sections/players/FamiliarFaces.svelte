<script lang="ts">
  import type { Language } from "@app/language";
  import report from "@data/report.json";
  let { language }: { language: Language } = $props();
  const es = $derived(language === "es");
  const date = $derived(
    new Intl.DateTimeFormat(language, {
      dateStyle: "long",
      timeZone: "UTC",
    }).format(new Date(report.nextMeeting.date)),
  );
  function openStory(event: MouseEvent) {
    if (
      event.defaultPrevented ||
      event.button !== 0 ||
      event.ctrlKey ||
      event.metaKey ||
      event.shiftKey ||
      event.altKey
    )
      return;
    const link = event.currentTarget as HTMLAnchorElement;
    const target = document.getElementById(link.hash.slice(1));
    if (!target) return;
    event.preventDefault();
    if (location.hash !== link.hash)
      history.pushState(history.state, "", link.hash);
    target.scrollIntoView({ behavior: "instant", block: "start" });
    target.focus({ preventScroll: true });
  }
</script>

<section aria-labelledby="faces-title">
  <h2 id="faces-title">{es ? "Viejos conocidos" : "Familiar faces"}</h2>
  <div class="pair">
    <article>
      <h3>Ander Herrera</h3>
      <p>
        {es
          ? "La noche en que Messi marcó tres goles en La Romareda, Ander Herrera salió de inicio con el Zaragoza. Fue titular en los cuatro partidos que disputó contra el Barça con la camiseta blanquilla entre 2009 y 2011. Este verano volvió al club donde se formó."
          : "Ander Herrera started for Zaragoza the night Messi scored a hat-trick at La Romareda. He started all four games he played against Barça for Zaragoza between 2009 and 2011. This summer he returned to his boyhood club."}
      </p>
      <a onclick={openStory} href="#liga_2010">
        {es ? "La noche de Messi" : "Messi’s night"} ↑
      </a>
    </article>
    <article>
      <h3>Deco</h3>
      <p>
        {es
          ? "Hace veinte años, Deco intentaba remontar sobre el césped del Camp Nou los cuatro goles que el Zaragoza había marcado en La Romareda. Aquella noche se quedó a las puertas de las semifinales de Copa. Hoy dirige el área de fútbol del Barça."
          : "Twenty years ago, Deco was on the pitch at Camp Nou trying to overturn a 4–2 defeat at La Romareda. That night, he fell just short of the Copa del Rey semi-finals. Today, he is Barça’s director of football."}
      </p>
      <a onclick={openStory} href="#copa_2006">
        {es ? "Tres goles en cinco minutos" : "Three goals in five minutes"} ↑
      </a>
    </article>
  </div>
  <div class="bridge">
    <time datetime={report.nextMeeting.date}>{date}</time>
  </div>
</section>

<style>
  section {
    max-width: 57rem;
    margin: auto;
    padding-block: var(--space-6);
  }
  h2,
  h3 {
    font: 700 var(--font-size-section)/1.1 var(--font-display);
    margin: 0;
    text-align: center;
  }
  .pair {
    display: grid;
    gap: 2.4rem;
    margin: clamp(2rem, 4vw, 3rem) auto 0;
  }
  article {
    display: flex;
    flex-direction: column;
    max-width: 39ch;
    margin-inline: auto;
    align-items: flex-start;
  }
  h3 {
    font-size: clamp(1.8rem, 3vw, 2.4rem);
    color: var(--color-club-zaragoza);
  }
  article + article h3 {
    color: var(--color-club-barcelona);
  }
  p {
    margin: 0.8rem 0 1rem;
    font-size: var(--font-size-note);
    line-height: 1.5;
  }

  @media (width < 48rem) {
    p {
      font-size: 0.9375rem;
      line-height: 1.4;
    }
  }
  a {
    margin-top: auto;
    color: var(--color-link);
    font-size: var(--font-size-interface);
    text-underline-offset: 0.2em;
  }
  .bridge {
    display: grid;
    justify-items: center;
    margin-top: 3rem;
    color: var(--color-editorial-accent);
  }
  .bridge::before,
  .bridge::after {
    content: "";
    display: block;
  }
  .bridge::before {
    height: 4rem;
    border-left: 1px solid currentColor;
  }
  .bridge::after {
    grid-row: 2;
    width: 0.7rem;
    height: 0.7rem;
    border: 1.5px solid currentColor;
    border-radius: 50%;
  }
  time {
    grid-row: 3;
    margin-top: 1rem;
    font: 700 clamp(1.7rem, 3vw, 2.4rem)/1.15 var(--font-display);
    font-variant-numeric: lining-nums;
  }
  @media (min-width: 48rem) {
    .pair {
      grid-template-columns: 1fr 1fr;
      gap: 4rem;
    }
  }

  @keyframes trace {
    from {
      transform: scaleY(0);
    }
    to {
      transform: scaleY(1);
    }
  }
  @keyframes arrive {
    from {
      opacity: 0;
      translate: 0 0.45rem;
    }
    to {
      opacity: 1;
      translate: 0 0;
    }
  }
  @media (prefers-reduced-motion: no-preference) {
    @supports (animation-timeline: view()) and
      (animation-range: cover 0% cover 10%) {
      .bridge {
        view-timeline-name: --meeting;
      }
      .bridge::before {
        transform-origin: top;
        animation: trace 1s ease-in-out both;
        animation-timeline: --meeting;
        animation-range: cover 1% cover 15%;
      }
      .bridge::after,
      time {
        animation: arrive 1s ease-out both;
        animation-timeline: --meeting;
        animation-range: cover 13% cover 20%;
      }
      time {
        animation-range: cover 17% cover 28%;
      }
    }
  }
</style>
