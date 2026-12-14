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
      <a href="#liga_2010">{es ? "La noche de Messi" : "Messi’s night"} ↑</a>
    </article>
    <article>
      <h3>Deco</h3>
      <p>
        {es
          ? "En 2006, Deco fue titular en el Camp Nou cuando el Barça intentó remontar el 4–2 de La Romareda. Ganó 2–1, pero el Zaragoza pasó a semifinales de Copa. Hoy, Deco dirige el área de fútbol del Barcelona."
          : "In 2006, Deco started at Camp Nou as Barça tried to overturn a 4–2 defeat at La Romareda. They won 2–1, but Zaragoza went through to the Copa del Rey semi-finals. Deco is now Barcelona’s director of football."}
      </p>
      <a href="#copa_2006">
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
</style>
