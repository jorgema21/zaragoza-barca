<script lang="ts">
  import type { Language } from "@app/language";

  import { author, portfolioUrl } from "./credits";

  import matches from "@data/matches.json";

  let { language }: { language: Language } = $props();
  const es = $derived(language === "es");
  const portfolio = /^https?:\/\//i.test(portfolioUrl) ? portfolioUrl : "";
  function returnHome() {
    const heading = document.querySelector("h1");
    if (heading) {
      if (!heading.hasAttribute("tabindex")) heading.tabIndex = -1;
      heading.focus({ preventScroll: true });
    }
    if (window.location.hash)
      window.history.replaceState(
        window.history.state,
        "",
        window.location.pathname + window.location.search,
      );
    window.scrollTo({ top: 0, behavior: "instant" });
  }
</script>

<footer aria-label={es ? "Sobre el reportaje" : "About this story"}>
  <details>
    <summary>{es ? "Fuentes" : "Sources"}</summary>
    <div>
      <p>
        <a href="https://www.bdfutbol.com/">BDFutbol</a>
        {es ? "y elaboración propia." : "and our own analysis."}
      </p>
    </div>
  </details>
  <details>
    <summary>{es ? "Metodología" : "Methodology"}</summary>
    <div>
      {#if es}
        <p>
          El archivo reúne {matches.length} partidos oficiales entre los primeros
          equipos masculinos del Real Zaragoza y el FC Barcelona, del 7 de enero de
          1940 al 14 de abril de 2013. El calendario agrupa los partidos por el año
          en que termina cada temporada. Un encuentro de diciembre de 2007, por ejemplo,
          aparece en 2008.
        </p>
        <p>
          Cada partido cuenta por separado en el balance de victorias y empates.
          En los cruces de Copa, una eliminatoria a doble partido cuenta una
          sola vez. Las distintas denominaciones históricas del torneo se
          agrupan bajo «Copa del Rey».
        </p>
        <p>
          Solo cuentan los jugadores que saltaron al campo. Para figurar con
          ambas camisetas tuvieron que disputar este duelo con cada club. Los
          goles en propia puerta suman para el equipo beneficiado y se excluyen
          de los rankings individuales. Los rankings incluyen los empates en el
          último puesto mostrado.
        </p>
      {:else}
        <p>
          The archive covers {matches.length} competitive matches between the men’s
          first teams of Real Zaragoza and FC Barcelona from 7 January 1940 to 14
          April 2013. The calendar groups games by the year each season ends. A match
          played in December 2007, for example, appears under 2008.
        </p>
        <p>
          Each game counts separately in the win and draw totals. A two-legged
          cup tie counts once in the knockout record. The competition’s
          historical names are grouped under Copa del Rey.
        </p>
        <p>
          Only players who took the field count. To feature for both clubs, a
          player must have played in this fixture for each side. Own goals count
          towards the benefiting team’s total and are excluded from individual
          scoring tables. Rankings include all players tied for the last place
          shown.
        </p>
      {/if}
    </div>
  </details>
  <details>
    <summary>{es ? "Créditos" : "Credits"}</summary>
    <div>
      <h3>{author}</h3>
      <p>
        {es
          ? "Investigación, redacción, análisis de datos, diseño, ilustración y desarrollo web."
          : "Reporting, writing, data analysis, design, illustration and web development."}
      </p>
      {#if portfolio}<a href={portfolio}>
          {es ? "Porfolio" : "Portfolio"}
        </a>{/if}
      <p>
        {es
          ? "Los datos se procesaron con R. La web y los gráficos interactivos se desarrollaron con Svelte y D3. Para las ilustraciones se utilizó Photoshop. La IA apoyó la investigación, la programación, la revisión de textos y la traducción al inglés."
          : "The data was processed in R. The website and interactive graphics were developed with Svelte and D3. The illustrations were created in Photoshop. AI assisted with research, coding, editing and translation into English."}
      </p>
      {#if import.meta.env.DEV}
        <p class="review">
          Antes de publicar · Revisar firma, porfolio, ilustraciones y
          procedencia de ambos escudos.
        </p>
      {/if}
    </div>
  </details>
  <button type="button" onclick={returnHome}>
    {es ? "Volver al inicio" : "Back to top"} ↑
  </button>
</footer>

<style>
  footer {
    max-width: 44rem;
    margin: 0 auto;
    padding-block: 2rem 3rem;
    font-size: var(--font-size-interface);
    border-top: 1px solid var(--color-border);
    text-align: left;
  }
  details {
    border-bottom: 1px solid var(--color-border);
  }
  summary {
    display: flex;
    align-items: center;
    justify-content: space-between;
    cursor: pointer;
    list-style: none;
    padding: 1rem 0;
    color: var(--color-heading);
    font-weight: 700;
  }
  summary::-webkit-details-marker {
    display: none;
  }
  summary::after {
    content: "";
    width: 0.55rem;
    height: 0.55rem;
    transform: rotate(45deg);
    border-right: 1.5px solid var(--color-editorial-accent);
    border-bottom: 1.5px solid var(--color-editorial-accent);
    margin-right: 0.5rem;
  }
  details[open] summary::after {
    transform: rotate(225deg);
  }
  details div {
    max-width: 68ch;
    line-height: 1.6;
    padding-bottom: 1rem;
  }
  h3 {
    font: inherit;
    font-weight: 700;
    margin: 1.2rem 0 0.4rem;
  }
  p {
    margin: 0 0 1rem;
  }
  a + p {
    margin-top: 1rem;
  }

  a,
  button {
    color: var(--color-link);
    text-decoration: underline;
    text-underline-offset: 0.2em;
  }
  button {
    display: block;
    margin: 2rem auto 0;
    border: 0;
    background: transparent;
    cursor: pointer;
    font: inherit;
    min-height: 44px;
  }
  .review {
    color: var(--color-editorial-accent);
  }
</style>
