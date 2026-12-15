<script lang="ts">
  import type { Language } from "@app/language";
  import { stories } from "@sections/episodes/copy";
  import { author, portfolioUrl } from "./credits";
  import scorers from "@data/currentScorers.json";
  import matches from "@data/matches.json";

  let { language }: { language: Language } = $props();
  const es = $derived(language === "es");
  const cutoff = scorers[0].cutoffDate;
  const formatted = $derived(
    new Intl.DateTimeFormat(language, {
      dateStyle: "long",
      timeZone: "UTC",
    }).format(new Date(cutoff)),
  );
  const references = [
    {
      id: "copa_1965",
      source: "ADN Zaragocista",
      url: "https://adnzaragocista.com/partidos-historicos/",
    },
    {
      id: "ferias_1966",
      source: "FC Barcelona",
      url: "https://www.fcbarcelona.es/es/club/noticias/4579316/60-anos-de-la-conquista-de-la-copa-de-ferias-de-1966",
    },
    {
      id: "copa_1986",
      source: "Real Zaragoza",
      url: "https://www.realzaragoza.com/campeones-copa-1986",
    },
    {
      id: "liga_1994",
      source: "FC Barcelona Players",
      url: "https://players.fcbarcelona.com/en/match/19229-zaragoza-barcelona",
    },
    {
      id: "supercopa_1994",
      source: "RFEF",
      url: "https://rfef.es/sites/default/files/pdf/revista/revista_rfef_203_agosto_2016.pdf",
    },
    {
      id: "liga_1996",
      source: "RTVE",
      url: "https://www.rtve.es/play/audios/joyas-del-archivo-sonoro/rafa-guerrero-jodas-mejuto-gonzalez-futbol-fc-barcelona-zaragoza-1996/17238383/",
    },
    {
      id: "copa_2006",
      source: "UEFA",
      url: "https://www.uefa.com/news-media/news/01b1-0e6d5d6d91f2-7a3dd8e4ba33-1000--barca-run-ended-in-copa-del-rey-coup/",
    },
    {
      id: "liga_2010",
      source: "RTVE",
      url: "https://www.rtve.es/deportes/20100321/pulga-se-hace-gigante-romareda/324582.shtml",
    },
  ];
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
        {es
          ? "es la fuente principal de los resultados, las clasificaciones, las alineaciones y los goles."
          : "is the main source for results, league tables, line-ups and goals."}
      </p>

      <p>
        <a href="https://www.laliga.com/">LaLiga</a>
        {es
          ? "se utilizó para contrastar los resultados y las clasificaciones de Primera y Segunda División al cierre del reportaje."
          : "was used to cross-check results and standings in Spain’s top two divisions at the reporting cutoff."}
      </p>
      <h3>{es ? "Resultados de diciembre" : "December results"}</h3>
      <ul>
        <li>
          <a
            href="https://www.mancity.com/matchday/fixtures/mens/2026/champions-league/barcelona-v-man-city-8-dec-2026"
          >
            Barcelona – Manchester City
          </a> · Manchester City
        </li>
        <li>
          <a
            href="https://www.realzaragoza.com/videos/resumen-real-madrid-castilla-0-2-real-zaragoza-primera-federacion-iwnnmfc2kee"
          >
            Real Madrid Castilla – Zaragoza
          </a> · Real Zaragoza
        </li>
        <li>
          <a
            href="https://www.malagacf.com/noticias/el-lider-se-impone-en-la-rosaleda-0-6"
          >
            Málaga – Barcelona
          </a> · Málaga CF
        </li>
        <li>
          <a href="https://www.fcbarcelona.es/es/football/first-team/results">
            {es ? "Resultados del Barcelona" : "Barcelona results"}
          </a> · FC Barcelona
        </li>
      </ul>
      <h3>{es ? "Las ocho historias" : "The eight stories"}</h3>
      <ul>
        {#each references as ref (ref.id)}
          <li>
            <a href={ref.url}>{stories[language][ref.id][0]}</a> · {ref.source}{ref.url.endsWith(
              ".pdf",
            )
              ? " (PDF)"
              : ""}
          </li>
        {/each}
      </ul>
      <h3>{es ? "Viejos conocidos" : "Familiar faces"}</h3>
      <ul>
        <li>
          <a
            href="https://www.realzaragoza.com/noticias/ander-herrera-regresa-al-real-zaragoza"
          >
            {es ? "El regreso de Ander Herrera" : "Ander Herrera’s return"}
          </a> · Real Zaragoza
        </li>
        <li>
          <a href="https://www.fcbarcelona.es/es/club/organigramas/futbol">
            {es ? "Área de fútbol" : "Football department"}
          </a> · FC Barcelona
        </li>
      </ul>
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
        <p>
          Los últimos cinco partidos y los goleadores de esta temporada incluyen
          todas las competiciones oficiales. Resultados hasta el <time
            datetime={cutoff}
          >
            {formatted}
          </time>. En las barras, la trama representa los goles de penalti y
          forma parte del total.
        </p>
        <p>
          El análisis de «Ataque y defensa» incluye a los 82 equipos de Primera
          División, Segunda División y los dos grupos de Primera Federación. Se
          dividen los puntos y los goles marcados y encajados por los partidos
          de liga disputados por cada equipo. Las medias permiten comparar
          ritmos de anotación, aunque los rivales y el nivel de las categorías
          difieren.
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
        <p>
          Recent form and this season’s scoring records cover all competitive
          matches through <time datetime={cutoff}>{formatted}</time>. Hatched
          areas show goals scored from penalties, included in the totals.
        </p>
        <p>
          “Attack and defence” covers all 82 clubs in La Liga, the second
          division and both groups of Primera Federación. Points and goals
          scored and conceded are divided by each team’s league games played.
          The averages show scoring rates across divisions with different
          opponents and standards of play.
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
          {es ? "Porfolio" : "Portfolio"} ↗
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
  ul {
    padding: 0;
    list-style: none;
    margin: 0 0 1rem;
  }
  li {
    padding: 0.25rem 0;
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
