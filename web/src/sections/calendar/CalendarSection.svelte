<script lang="ts">
  import episodes from "@data/episodes.json";
  import streaks from "@data/streaks.json";
  import Cup from "./Cup.svelte";
  import { range, scaleLinear } from "d3";
  import type { Language } from "@app/language";
  import { onMount } from "svelte";
  import { SvelteMap } from "svelte/reactivity";
  import { steps, visibility } from "./story";
  import { games } from "./data";
  import { cellOffset } from "./layout";

  let { language }: { language: Language } = $props();
  let width = $state(0);
  import { lastMeeting } from "@report/data/lastMeeting";
  let homeDot: HTMLElement, awayDot: HTMLElement;
  let section: HTMLElement;
  let stage: HTMLDivElement;
  let progress = $state(0);
  let viewport = $state(800);
  let reduced = $state(false);
  const scene = $derived(Math.min(4, Math.max(0, Math.floor(progress) - 1)));

  onMount(() => {
    const chart = document.querySelector<HTMLElement>(
      ".trajectories .story-chart",
    );
    if (!chart) return;
    const enabled = matchMedia(
      "(min-height:36.01rem) and (prefers-reduced-motion:no-preference)",
    );
    let frame = 0;
    const ease = (v: number) => {
      const t = Math.min(1, Math.max(0, v));
      return t * t * (3 - 2 * t);
    };
    const mix = (a: number, b: number, t: number) => a + (b - a) * t;
    let active = false;
    function clear() {
      if (!active) return;
      active = false;
      chart!.style.removeProperty("opacity");
      section.classList.remove("returning", "pinned");
      stage.style.removeProperty("opacity");
      section.style.removeProperty("--stage-height");
      section.style.removeProperty("--stage-left");
      section.style.removeProperty("--stage-width");
      stage.style.removeProperty("pointer-events");
      homeDot.hidden = awayDot.hidden = true;
    }
    function draw() {
      frame = 0;
      const {
        top,
        left,
        width: sectionWidth,
      } = section.getBoundingClientRect();
      const h = innerHeight;
      const t = 1 - top / (1.68 * h);
      if (!enabled.matches || t <= 0 || t >= 1.32) {
        clear();
        return;
      }
      const home = chart!.querySelector('[data-origin="39"]');
      const away = chart!.querySelector('[data-origin="1"]');
      const goal = section.querySelector("[data-meeting]");
      if (!home || !away || !goal) {
        clear();
        return;
      }
      section.style.setProperty("--stage-left", left + "px");
      section.style.setProperty("--stage-width", sectionWidth + "px");
      section.style.setProperty(
        "--stage-height",
        stage.getBoundingClientRect().height + "px",
      );
      const dest = goal.getBoundingClientRect();
      if (!dest.width) {
        clear();
        return;
      }
      active = true;
      section.classList.add("pinned");
      section.classList.toggle("returning", t < 1);
      if (t >= 1) {
        chart!.style.opacity = "0";
        stage.style.opacity = "1";
        stage.style.removeProperty("pointer-events");
        homeDot.hidden = awayDot.hidden = true;
        return;
      }
      const fade = ease(t / 0.21);
      chart!.style.opacity = String(1 - fade);
      stage.style.opacity = String(ease((t - 0.65) / 0.34));
      const merge = ease((t - 0.19) / 0.29);
      const travel = ease((t - 0.54) / 0.46);
      const finishX = dest.left + dest.width / 2;
      const finishY =
        dest.top + dest.height / 2 - stage.getBoundingClientRect().top;

      stage.style.pointerEvents = "none";
      function place(el: HTMLElement, origin: Element, club: string) {
        const r = origin.getBoundingClientRect();
        const cx = mix(r.left + r.width / 2, innerWidth / 2, merge);
        const cy = mix(r.top + r.height / 2, h * 0.5, merge);
        const x = mix(cx, finishX, travel);
        const y = mix(cy, finishY, travel);
        const size = mix(mix(r.width, 14, merge), dest.width, travel);
        el.hidden = false;
        el.style.transform = `translate3d(${x}px,${y}px,0) translate(-50%,-50%) scale(${size / 10})`;
        el.style.opacity = String(fade);
        el.style.backgroundColor = `color-mix(in srgb,var(--color-club-${club}),var(--color-heading) ${merge * 100}%)`;
      }
      place(homeDot, home, "zaragoza");
      place(awayDot, away, "barcelona");
    }
    function schedule() {
      if (!frame) frame = requestAnimationFrame(draw);
    }
    const ro = new ResizeObserver(schedule);
    ro.observe(document.body);
    ro.observe(chart);
    ro.observe(stage);
    enabled.addEventListener("change", schedule);
    window.addEventListener("scroll", schedule, { passive: true });
    window.addEventListener("resize", schedule);
    schedule();
    return () => {
      ro.disconnect();
      cancelAnimationFrame(frame);
      clear();
      enabled.removeEventListener("change", schedule);
      window.removeEventListener("scroll", schedule);
      window.removeEventListener("resize", schedule);
    };
  });
  onMount(() => {
    const motion = window.matchMedia("(prefers-reduced-motion: reduce)");
    let frame = 0;
    function update() {
      frame = 0;
      viewport = window.innerHeight;
      reduced = motion.matches;
      const rect = section.getBoundingClientRect();
      const distance = Math.max(1, rect.height - stage.offsetHeight);
      progress =
        distance <= 1
          ? 6
          : Math.max(0, Math.min(25, (-rect.top / distance) * 25));
    }
    function schedule() {
      if (!frame) frame = requestAnimationFrame(update);
    }
    const observer = new ResizeObserver(schedule);
    observer.observe(section);
    observer.observe(stage);
    motion.addEventListener("change", schedule);
    window.addEventListener("scroll", schedule, { passive: true });
    update();
    return () => {
      observer.disconnect();
      window.removeEventListener("scroll", schedule);
      motion.removeEventListener("change", schedule);
      cancelAnimationFrame(frame);
    };
  });

  const digits = range(10);
  const decades = range(1940, 2030, 10);
  const copy = $derived(
    language === "es"
      ? {
          title: `Los ${games.length} enfrentamientos`,
          axis: "Año de finalización de la temporada",
          description:
            "Cada punto representa un partido entre el Zaragoza y el Barça. Las filas indican la década y las columnas, la última cifra del año. La última temporada con enfrentamientos fue la 2012/13.",
        }
      : {
          title: `All ${games.length} meetings`,
          axis: "Year the season ended",
          description:
            "Each dot represents a match between Real Zaragoza and Barcelona. Rows show decades and columns show the last digit of the year. The clubs last met in 2012/13.",
        },
  );
  const left = $derived(width < 480 ? 43 : 60);
  const step = $derived(Math.max(1, (width - left) / 10));
  const rowHeight = $derived(
    Math.max(
      31,
      Math.min(54, step, (viewport - (width < 590 ? 360 : 220)) / 9),
    ),
  );
  const height = $derived(34 + rowHeight * decades.length);
  const x = $derived(
    scaleLinear()
      .domain([0, 9])
      .range([left + step / 2, width - step / 2]),
  );
  const y = $derived(
    scaleLinear()
      .domain([1940, 2020])
      .range([34 + rowHeight / 2, height - rowHeight / 2]),
  );
  const gap = $derived(Math.min(15, step * 0.275));
  const points = $derived(
    games.map((game) => {
      const offset = cellOffset(game.cellOrder, game.cellCount);
      const digit = game.endYear % 10;
      return {
        id: game.id,
        sixties: game.endYear >= 1960 && game.endYear < 1970,
        winner:
          game.homeGoals === game.awayGoals
            ? null
            : game.homeGoals > game.awayGoals
              ? game.homeClubId
              : game.awayClubId,
        cx: x(digit) + gap * offset.x,
        cy: y(game.endYear - digit) + gap * offset.y,
      };
    }),
  );

  const balanceLayout = $derived.by(() => {
    const labels =
      language === "es"
        ? ["Zaragoza", "Empates", "Barcelona"]
        : ["Zaragoza", "Draws", "Barcelona"];
    const groups = ["39", null, "1"].map((id, i) => ({
      id,
      label: labels[i],
      center: (width * (i + 0.5)) / 3,
      total: 0,
    }));
    const pitch = Math.min(width / 34, (height - 100) / 8, gap * 1.48);
    const top = (height - 8 * pitch - 80) / 2;
    const targets = points.map((point) => {
      const group = groups.find((item) => item.id === point.winner);
      if (!group) throw new Error("Unknown result");
      const rank = group.total++;
      return {
        x: group.center + ((rank % 10) - 4.5) * pitch,
        y: top + 80 + (Math.floor(rank / 10) + 0.5) * pitch,
      };
    });
    return { groups, targets, top };
  });
  const fraction = $derived(Math.min(1, Math.max(0, (progress - 6) / 1.15)));
  const blend = $derived(
    reduced
      ? Number(fraction >= 0.5)
      : fraction * fraction * (3 - 2 * fraction),
  );
  const balanceTitle = $derived(
    language === "es" ? "Victorias y empates" : "Wins and draws",
  );

  const phase = $derived(Math.min(1, Math.max(0, (progress - 8) / 1.15)));
  const split = $derived(
    reduced ? Number(phase >= 0.5) : phase * phase * (3 - 2 * phase),
  );
  const breakdownTitle = $derived(
    language === "es" ? "Por competición" : "By competition",
  );
  const competitionLayout = $derived.by(() => {
    const labels =
      language === "es"
        ? ["Liga", "Copa del Rey", "Copa de Ferias", "Supercopa"]
        : ["La Liga", "Copa del Rey", "Fairs Cup", "Spanish Super Cup"];
    const keys = [
      "Primera División",
      "Copa del Rey",
      "Copa de Ferias",
      "Supercopa",
    ];
    const groups = balanceLayout.groups;
    const rows = keys.map((key, i) => ({
      key,
      label: labels[i],
      y: 0,
      counts: groups.map(() => 0),
    }));
    const slots = games.map((game, i) => {
      const row = keys.indexOf(game.competition);
      const column = groups.findIndex((g) => g.id === points[i].winner);
      if (row < 0 || column < 0)
        throw new Error("Unexpected competition or result");
      return { row, column, rank: rows[row].counts[column]++ };
    });
    const lines = rows.map((r) => Math.ceil(Math.max(...r.counts) / 10));
    const total = lines.reduce((a, b) => a + b, 0);
    const pitch = Math.min(
      width / 34,
      gap * 1.48,
      (height - 72 - rows.length * 40) / total,
    );
    const space = (height - 72 - total * pitch) / rows.length;
    let cursor = 67;
    rows.forEach((row, i) => {
      row.y = cursor + space * 0.32;
      cursor += space + lines[i] * pitch;
    });
    const targets = slots.map(({ row, column, rank }) => {
      const count = rows[row].counts[column];
      return {
        x:
          groups[column].center +
          ((rank % 10) - (Math.min(10, count) - 1) / 2) * pitch,
        y: rows[row].y + space * 0.68 + (Math.floor(rank / 10) + 0.5) * pitch,
        row,
      };
    });
    return { rows, targets, pitch, space };
  });
  const resultDescription = $derived(
    competitionLayout.rows
      .map(
        (row) =>
          row.label +
          ". " +
          balanceLayout.groups
            .map((group, i) => group.label + " " + row.counts[i])
            .join(", "),
      )
      .join(". "),
  );
  const breakdownText = $derived(
    language === "es"
      ? "El dominio azulgrana en Liga se diluye en las competiciones del KO. En ellas, Zaragoza y Barça han ganado exactamente el mismo número de partidos."
      : "Barça’s league dominance fades in knockout competitions, where Zaragoza and Barça have won exactly the same number of matches.",
  );

  const cupStage = $derived(
    progress < 10.5 ? -1 : progress < 12.5 ? 0 : progress < 14.5 ? 1 : 2,
  );
  const cupCopy = $derived(
    language === "es"
      ? [
          [
            "22 partidos",
            "La igualdad es absoluta en la Copa del Rey. Nueve victorias para cada equipo y cuatro empates.",
          ],
          [
            "12 cruces",
            "Sus caminos se cruzaron en diez eliminatorias a doble partido y en dos finales a partido único.",
          ],
          [
            "Cruces ganados",
            "Pero si contamos las eliminatorias y las finales ganadas, la balanza se inclina hacia el Zaragoza. Siete para los blanquillos y cinco para los azulgranas.",
          ],
        ]
      : [
          [
            "22 matches",
            "The Copa del Rey record is perfectly balanced. Nine wins apiece and four draws.",
          ],
          [
            "12 ties",
            "Their paths crossed in ten two-legged ties and two single-match finals.",
          ],
          [
            "Ties won",
            "But when it comes to ties and finals won, the balance tips in Zaragoza’s favour. Seven for Zaragoza and five for Barça.",
          ],
        ],
  );
  const fade = $derived(
    reduced
      ? Number(progress < 10.5)
      : Math.max(0, Math.min(1, 1 - (progress - 10) * 2)),
  );

  function streakMap(kind: string) {
    const ids = new SvelteMap<string, string>();
    const runs = streaks.filter((run) => run.kind === kind);
    if (runs.length !== 2 || new Set(runs.map((run) => run.clubId)).size !== 2)
      throw new Error("Missing historical streak");
    for (const run of runs) {
      if (run.matchIds.length !== run.matchCount)
        throw new Error("Incomplete streak");
      for (const id of run.matchIds) {
        if (ids.has(id) || !games.some((game) => game.id === id))
          throw new Error("Invalid streak match");
        ids.set(id, run.clubId);
      }
    }
    return ids;
  }
  const winningRuns = streakMap("wins");
  const unbeatenRuns = streakMap("unbeaten");
  function ramp(value: number, skip: boolean) {
    const t = Math.max(0, Math.min(1, value));
    return skip ? Number(t >= 0.5) : t * t * (3 - 2 * t);
  }
  const back = $derived(ramp(progress - 16, reduced));
  const focus = $derived(ramp((progress - 17.35) / 0.7, reduced));
  const change = $derived(ramp((progress - 19.25) / 0.75, reduced));
  const reunionFocus = $derived(ramp((progress - 21) / 0.7, reduced));
  const streakScene = $derived(
    back < 0.5
      ? -1
      : focus < 0.5
        ? 0
        : change < 0.5
          ? 1
          : reunionFocus < 0.5
            ? 2
            : 3,
  );
  const streakCopy = $derived(
    language === "es"
      ? [
          [
            "Año de finalización de la temporada",
            "Más de cuatro décadas separan las mejores rachas de victorias de ambos equipos.",
          ],
          [
            "Victorias consecutivas",
            "El Zaragoza encadenó cuatro victorias en 1965. El Barça, las diez últimas entre 2007 y 2013, en plena era Agapito Iglesias en La Romareda.",
          ],
          [
            "Partidos consecutivos sin perder",
            "El Zaragoza permaneció invicto durante ocho encuentros entre 1965 y 1966. El Barça llegó a estar una década sin conocer la derrota ante los aragoneses. Veinte partidos entre 1976 y 1986.",
          ],
          [
            "Cuarenta años después",
            "Una falta de Rubén Sosa puso fin a aquella década de dominio azulgrana y dio al Zaragoza la Copa del Rey. Cuarenta años después, la misma competición vuelve a reunirlos. Y los blanquillos vuelven a tener una racha que romper.",
          ],
        ]
      : [
          [
            "Year the season ended",
            "More than four decades separate the two clubs’ longest winning streaks.",
          ],
          [
            "Consecutive wins",
            "Zaragoza won four in a row in 1965. Barça won the last ten meetings between 2007 and 2013, when Agapito Iglesias owned Zaragoza.",
          ],
          [
            "Unbeaten runs",
            "Zaragoza went eight matches unbeaten between 1965 and 1966. Barça went a whole decade without losing to the Aragonese side. Twenty matches between 1976 and 1986.",
          ],
          [
            "Forty years on",
            "A Rubén Sosa free-kick ended a decade of Barça dominance and won Zaragoza the Copa del Rey. Forty years later, the same competition brings them together again. And once again, Zaragoza have a streak to break.",
          ],
        ],
  );
  const restore = $derived(ramp((progress - 23) / 0.65, reduced));
  const spotlight = $derived(ramp((progress - 23.85) / 0.7, reduced));
  const streakMarks = $derived(
    points.map((point, i) => {
      const a = winningRuns.get(point.id);
      const b = unbeatenRuns.get(point.id);
      const previous =
        Number(a !== undefined) * (1 - change) +
        Number(b !== undefined) * change;
      const featured =
        point.id === "515760" ? "39" : a === "1" ? "1" : undefined;
      const amount =
        previous * (1 - reunionFocus) + Number(!!featured) * reunionFocus;
      const owner =
        featured && reunionFocus > 0
          ? featured
          : change < 0.5
            ? (a ?? b)
            : (b ?? a);
      const shape = competitionLayout.targets[i].row;
      const color =
        point.winner === "39"
          ? "var(--color-club-zaragoza)"
          : point.winner === "1"
            ? "var(--color-club-barcelona)"
            : "var(--color-draw)";
      return {
        ...point,
        shape,
        color,
        owner,
        ring: focus * amount * (1 - restore),
        alpha:
          (1 - 0.85 * focus * (1 - amount) * (1 - restore)) *
          (episodes.some((e) => e.mainMatchId === point.id)
            ? 1
            : 1 - 0.92 * spotlight),
      };
    }),
  );

  const captions = $derived([
    ...steps[language],
    breakdownText,
    ...cupCopy.map((item) => item[1]),
    ...streakCopy.map((item) => item[1]),
    language === "es"
      ? "Entre los 144 enfrentamientos hay ocho que merecen una historia aparte."
      : "Of their 144 meetings, eight deserve a story of their own.",
  ]);
  const captionIndex = $derived(
    progress > 23.5
      ? captions.length - 1
      : streakScene >= 0
        ? steps[language].length + 1 + cupCopy.length + streakScene
        : cupStage >= 0
          ? steps[language].length + 1 + cupStage
          : split >= 0.5
            ? steps[language].length
            : scene,
  );
</script>

<span class="return-dot" hidden aria-hidden="true" bind:this={homeDot}></span>
<span class="return-dot" hidden aria-hidden="true" bind:this={awayDot}></span>
<section class="calendar" aria-labelledby="calendar-title" bind:this={section}>
  <div class="editorial-grid stage" bind:this={stage}>
    <div class="grid-item narrative" style="--column-span: 4">
      {#each captions as text, index (index)}
        <p
          class:active={captionIndex === index}
          class:past={index < captionIndex}
        >
          {text}
        </p>
      {/each}
    </div>
    <figure
      class="grid-item"
      style="--column-span: 4; --wide-column-start: 5; --wide-column-span: 8"
      bind:clientWidth={width}
    >
      <figcaption>
        <h2 id="calendar-title">
          {streakScene >= 0
            ? copy.title
            : cupStage >= 0
              ? "Copa del Rey"
              : copy.title}
        </h2>
        <p>
          {progress > 23.5
            ? language === "es"
              ? "Ocho partidos destacados"
              : "Eight selected matches"
            : streakScene >= 0
              ? streakCopy[streakScene][0]
              : cupStage >= 0
                ? cupCopy[cupStage][0]
                : split >= 0.5
                  ? breakdownTitle
                  : blend < 0.5
                    ? copy.axis
                    : balanceTitle}
        </p>
      </figcaption>
      {#if width > 0}
        <svg
          {width}
          {height}
          role="img"
          aria-label={progress > 23.5
            ? language === "es"
              ? "Ocho partidos destacados"
              : "Eight selected matches"
            : streakScene >= 0
              ? streakCopy[streakScene][0] + ". " + streakCopy[streakScene][1]
              : cupStage >= 0
                ? cupCopy[cupStage][1]
                : split >= 0.5
                  ? resultDescription
                  : blend < 0.5
                    ? copy.description
                    : steps[language][4]}
        >
          <g opacity={fade}>
            <g opacity={Math.max(0, 1 - blend * 3)}>
              {#each digits as digit (digit)}
                <text x={x(digit)} y="16" text-anchor="middle">{digit}</text>
              {/each}
              {#each decades as decade (decade)}
                <text x="0" y={y(decade)}>{decade}</text>
              {/each}
            </g>
            <g opacity={Math.max(0, blend * 3 - 2)} text-anchor="middle">
              {#each balanceLayout.groups as group (group.label)}
                <g
                  class:zaragoza={group.id === "39"}
                  class:barcelona={group.id === "1"}
                  class:draw={group.id === null}
                >
                  <text
                    class="result-label"
                    x={group.center}
                    y={balanceLayout.top * (1 - split) + 10}
                  >
                    {group.label}
                  </text>
                  <text
                    class="result-total"
                    x={group.center}
                    y={balanceLayout.top * (1 - split) + 46}
                  >
                    {group.total}
                  </text>
                </g>
              {/each}
            </g>

            <g opacity={Math.max(0, split * 2 - 1)} text-anchor="middle">
              {#each competitionLayout.rows as row (row.key)}
                <text class="competition" x={width / 2} y={row.y}>
                  {row.label}
                </text>
                {#each balanceLayout.groups as group, j (group.label)}
                  <text
                    class="count"
                    class:zaragoza={group.id === "39"}
                    class:barcelona={group.id === "1"}
                    class:draw={group.id === null}
                    x={group.center}
                    y={row.y + competitionLayout.space * 0.42}
                  >
                    {row.counts[j]}
                  </text>
                {/each}
              {/each}
            </g>
          </g>
          {#each points as point, index (point.id)}
            {@const target = balanceLayout.targets[index]}
            {@const muted =
              scene === 1
                ? index !== 0
                : (scene === 2 || scene === 3) && !point.sixties}

            {@const dest = competitionLayout.targets[index]}
            {@const px =
              point.cx +
              (target.x - point.cx) * blend +
              (dest.x - target.x) * split}
            {@const py =
              point.cy +
              (target.y - point.cy) * blend +
              (dest.y - target.y) * split}
            {@const radius =
              gap * 0.37 * (1 - split) +
              Math.min(gap * 0.37, competitionLayout.pitch * 0.32) * split}
            <g opacity={dest.row === 1 && progress > 10 ? 0 : fade}>
              {#if dest.row > 0 && split > 0}
                <path
                  class:zaragoza={point.winner === "39"}
                  class:barcelona={point.winner === "1"}
                  class:draw={point.winner === null}
                  transform={`translate(${px} ${py}) scale(${radius})`}
                  opacity={split}
                  d={dest.row === 1
                    ? "M0 -1.253L1.253 0 0 1.253 -1.253 0Z"
                    : dest.row === 2
                      ? "M0 -1.55L1.35 .775 -1.35 .775Z"
                      : "M-.886 -.886H.886V.886H-.886Z"}
                />
              {/if}
              <g opacity={dest.row === 0 ? 1 : 1 - split}>
                <circle
                  data-meeting={point.id === lastMeeting.id
                    ? "last"
                    : undefined}
                  cx={px}
                  cy={py}
                  r={radius}
                  class:zaragoza={scene >= 3 && point.winner === "39"}
                  class:barcelona={scene >= 3 && point.winner === "1"}
                  class:draw={scene >= 3 && point.winner === null}
                  opacity={muted
                    ? 0.13
                    : reduced
                      ? 1
                      : visibility(index, points.length, progress)}
                />
              </g>
            </g>
            {#if scene === 1 && index === 0}
              <circle class="ring" cx={point.cx} cy={point.cy} r={gap * 0.55} />
            {/if}
          {/each}
          {#if progress > 10 && back < 1}<g opacity={1}>
              <Cup
                {back}
                calendar={points}
                endRadius={gap * 0.33 * 1.253}
                {width}
                {height}
                {progress}
                {reduced}
                targets={competitionLayout.targets}
                groups={balanceLayout.groups}
                radius={Math.min(gap * 0.37, competitionLayout.pitch * 0.32)}
              />
            </g>{/if}
          {#if back > 0}
            <g opacity={Math.max(0, (back - 0.5) / 0.5)}>
              {#each digits as digit (digit)}
                <text x={x(digit)} y="16" text-anchor="middle">{digit}</text>
              {/each}
              {#each decades as decade (decade)}
                <text x="0" y={y(decade)}>{decade}</text>
              {/each}
              {#each streakMarks as mark (mark.id)}
                <g
                  transform={`translate(${mark.cx} ${mark.cy})`}
                  data-story-match={mark.id}
                  opacity={mark.shape === 1 && back < 1 ? 0 : mark.alpha}
                >
                  <g
                    transform={`scale(${gap * (0.33 - mark.ring * 0.065)})`}
                    fill={mark.color}
                  >
                    {#if mark.shape === 0}
                      <circle r="1" style:fill={mark.color} />
                    {:else}
                      <path
                        d={mark.shape === 1
                          ? "M0 -1.253L1.253 0 0 1.253 -1.253 0Z"
                          : mark.shape === 2
                            ? "M0 -1.55L1.35 .775 -1.35 .775Z"
                            : "M-.886 -.886H.886V.886H-.886Z"}
                      />
                    {/if}
                  </g>
                  {#if mark.ring > 0}
                    <circle
                      r={gap * 0.435}
                      style:fill="none"
                      stroke={mark.owner === "39"
                        ? "var(--color-club-zaragoza)"
                        : "var(--color-club-barcelona)"}
                      stroke-width={gap * 0.085}
                      opacity={mark.ring}
                    />
                  {/if}
                </g>
              {/each}
            </g>
          {/if}
        </svg>
      {/if}
    </figure>
  </div>
</section>

<style>
  .calendar {
    display: block;
  }

  .calendar::after {
    content: "";
    display: block;
    block-size: 1740svh;
  }

  .stage {
    position: sticky;
    inset-block-start: 0;
    box-sizing: border-box;
    min-block-size: 100svh;
    align-items: center;
    align-content: center;
    padding-block: 4rem 1rem;
    row-gap: var(--space-4);
  }

  .narrative {
    display: grid;
    grid-row: 2;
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
  .narrative p.active {
    opacity: 1;
  }
  @media (min-width: 64rem) {
    .narrative p {
      padding-block: var(--space-6);
    }
  }
  @media (min-height: 36.01rem) {
    .narrative p:not(.active) {
      visibility: hidden;
      pointer-events: none;
    }
  }
  @media (min-height: 36.01rem) and (prefers-reduced-motion: no-preference) {
    .narrative p {
      transform: translateY(9px);
      transition:
        opacity 190ms ease-in,
        transform 230ms ease-in,
        visibility 0s 230ms;
    }
    .narrative p.past {
      transform: translateY(-9px);
    }
    .narrative p.active {
      transform: translateY(0);
      transition:
        opacity 290ms ease-out 150ms,
        transform 340ms ease-out 120ms,
        visibility 0s;
    }
  }
  @media (min-width: 64rem) {
    .narrative {
      grid-row: 1;
      grid-column: 1 / span 4;
    }
  }

  @media (max-height: 36rem) {
    .calendar::after {
      display: none;
    }
    .stage {
      position: static;
    }
    .narrative p {
      grid-area: auto;
      opacity: 1;
      margin-block-end: 1rem;
    }
  }

  figure {
    min-inline-size: 0;
    margin: 0;
  }

  h2 {
    margin: 0;
    font: inherit;
    font-weight: var(--font-weight-bold);
    color: var(--color-heading);
  }

  p {
    margin: var(--space-2) 0 var(--space-4);
    font-size: var(--font-size-interface);
    color: var(--color-text-secondary);
  }

  svg {
    display: block;
    overflow: visible;
  }

  text {
    fill: var(--color-text-secondary);
    font-size: clamp(12px, 2vw, 15px);
    dominant-baseline: middle;
  }

  .zaragoza {
    fill: var(--color-club-zaragoza);
  }
  .barcelona {
    fill: var(--color-club-barcelona);
  }
  .draw {
    fill: var(--color-draw);
  }
  .ring {
    fill: none;
    stroke: var(--color-heading);
  }
  @media (prefers-reduced-motion: no-preference) {
    circle {
      transition:
        fill 600ms ease-in-out,
        opacity 750ms ease-in-out;
    }
  }

  circle {
    fill: var(--color-heading);
  }

  .result-label,
  .result-total {
    fill: inherit;
    font-weight: var(--font-weight-bold);
  }
  .result-total {
    font-family: var(--font-display);
    font-size: clamp(32px, 5vw, 46px);
  }

  .competition {
    fill: var(--color-heading);
    font-weight: var(--font-weight-bold);
  }
  .count {
    font-weight: var(--font-weight-bold);
  }
  .return-dot {
    position: fixed;
    top: 0;
    left: 0;
    width: 10px;
    height: 10px;
    border-radius: 50%;
    pointer-events: none;
    z-index: 3;
  }
  .calendar:global(.pinned)::before {
    content: "";
    display: block;
    block-size: var(--stage-height);
  }
  .calendar:global(.pinned) .stage {
    position: fixed;
    top: 0;
    left: var(--stage-left);
    width: var(--stage-width);
  }
  :global(.calendar.returning) [data-meeting] {
    visibility: hidden;
  }
</style>
