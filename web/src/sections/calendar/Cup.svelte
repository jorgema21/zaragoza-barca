<script lang="ts">
  import ties from "@data/ties.json";
  import { games } from "./data";

  let {
    width,
    height,
    progress,
    reduced,
    back, calendar, endRadius,
    targets,
    radius,
    groups,
  }: {
    width: number;
    height: number;
    progress: number;
    reduced: boolean;
    back: number;
    calendar: {id: string; cx: number; cy: number}[];
    endRadius: number;
    targets: { x: number; y: number }[];
    radius: number;
    groups: { id: string | null; label: string; center: number }[];
  } = $props();

  const rounds = ties
    .filter((t) => t.competition === "Copa del Rey")
    .sort((a, b) => a.season.localeCompare(b.season));
  const members = rounds.flatMap((tie, i) =>
    tie.matchIds.map((id, j) => {
      const index = games.findIndex((g) => g.id === id);
      const game = games[index];
      if (!game || game.competition !== "Copa del Rey")
        throw new Error("Missing cup match");
      const winner =
        game.homeGoals === game.awayGoals
          ? null
          : game.homeGoals > game.awayGoals
            ? game.homeClubId
            : game.awayClubId;
      return { id, index, i, j, winner };
    }),
  );
  if (
    rounds.length !== 12 ||
    members.length !== 22 ||
    new Set(members.map((m) => m.id)).size !== 22
  )
    throw new Error("Invalid cup ties");
  function ease(value: number, skip: boolean) {
    const t = Math.max(0, Math.min(1, value));
    return skip ? Number(t >= 0.5) : t * t * (3 - 2 * t);
  }
  const isolate = $derived(ease(progress - 10, reduced));
  const pair = $derived(ease(progress - 12, reduced));
  const merge = $derived(ease((progress - 14) * 2, reduced));
  const move = $derived(ease((progress - 14.5) / 0.85, reduced));
  const size = $derived(Math.min(width / 38, height / 30, 12));
  const columns = $derived(width < 520 ? 3 : 4);
  const pitch = $derived(Math.min(width / 19, 34));
  const rowStep = $derived((height - 20) / (12 / columns));
  const data = $derived.by(() => {
    const counts = groups.map(
      (g) => members.filter((m) => m.winner === g.id).length,
    );
    const blocks = rounds.map((tie, i) => {
      const col = tie.winnerClubId === "39" ? 0 : 1;
      const rank = rounds
        .slice(0, i)
        .filter((t) => t.winnerClubId === tie.winnerClubId).length;
      const x = (((i % columns) + 0.5) * width) / columns;
      const y = 10 + (Math.floor(i / columns) + 0.5) * rowStep;
      const fx = ((col + 0.5) * width) / 2 + ((rank % 4) - 1.5) * pitch * 1.6;
      const fy = height / 2 + 28 + Math.floor(rank / 4) * pitch * 1.6;
      return { x, y, cx: x + (fx - x) * move, cy: y + (fy - y) * move };
    });
    const dots = members.map((m, k) => {
      const col = groups.findIndex((g) => g.id === m.winner);
      const rank = members
        .slice(0, k)
        .filter((n) => n.winner === m.winner).length;
      const origin = targets[m.index];
      const x = groups[col].center + ((rank % 3) - 1) * size * 3.3;
      const y = height / 2 + 15 + Math.floor(rank / 3) * size * 3.3;
      const b = blocks[m.i];
      const offset =
        (m.j - (rounds[m.i].matchIds.length - 1) / 2) *
        size *
        2.7 *
        (1 - merge);
      return {
        ...m,
        x: origin.x + (x - origin.x) * isolate + (b.x + offset - x) * pair,
        y: origin.y + (y - origin.y) * isolate + (b.y - y) * pair,
      };
    });
    return { dots, blocks, counts };
  });
</script>

<g text-anchor="middle">
  {#each groups as group, i (group.label)}
    {@const wins = rounds.filter((t) => t.winnerClubId === group.id).length}
    <g
      class:blue={group.id === "39"}
      class:red={group.id === "1"}
      class:grey={!group.id}
    >
      <g
        opacity={isolate * (1 - pair)}
        transform={`translate(${group.center} ${height / 2 - 67})`}
      >
        <text>{group.label}</text><text class="total" y="38">
          {data.counts[i]}
        </text>
      </g>
      {#if group.id}
        <g
          opacity={move * (1 - Math.min(1, back * 4))}
          transform={`translate(${width * (i === 0 ? 0.25 : 0.75)} ${height / 2 - 67})`}
        >
          <text>{group.label}</text><text class="total" y="38">{wins}</text>
        </g>
      {/if}
    </g>
  {/each}
  {#each data.dots as dot (dot.id)}
    <path
      d="M0 -1L1 0 0 1 -1 0Z"
      class:blue={dot.winner === "39"}
      class:red={dot.winner === "1"}
      class:grey={dot.winner === null}
      transform={`translate(${dot.x} ${dot.y}) scale(${radius * 1.253 * (1 - isolate) + size * isolate})`}
      opacity={1 - merge}
    />
  {/each}
  {#each rounds as tie, i (tie.id)}
    {@const b = data.blocks[i]}
    <text
      class="season"
      x={b.x}
      y={b.y + size + 14}
      opacity={pair * (1 - move)}
    >
      {tie.season.replace("-", "/")}
    </text>
    <path
      d="M0 -1L1 0 0 1 -1 0Z"
      class:blue={tie.winnerClubId === "39"}
      class:red={tie.winnerClubId === "1"}
      transform={`translate(${b.cx} ${b.cy}) scale(${size * (1 + merge * 0.48)})`}
      opacity={merge * (1 - Math.min(1, back * 8))}
    />
  {/each}
  {#if back > 0}
    {#each members as m (m.id)}
      {@const b = data.blocks[m.i]}
      {@const dest = calendar.find(p => p.id === m.id)}
      {@const t = ease((back - 0.125) / 0.875, false)}
      {@const split = ease((back - 0.12) / 0.24, false)}
      {@const offset = (m.j - (rounds[m.i].matchIds.length - 1) / 2) * size * 2.8 * split * (1 - t)}
      {#if dest}
        <path d="M0 -1L1 0 0 1 -1 0Z"
          class:blue={m.winner === "39"} class:red={m.winner === "1"} class:grey={m.winner === null}
          opacity={Math.min(1, back * 8)}
          transform={`translate(${b.cx + (dest.cx - b.cx) * t + offset} ${b.cy + (dest.cy - b.cy) * t}) scale(${size * 1.48 * (1 - t) + endRadius * t})`}
        />
      {/if}
    {/each}
  {/if}
</g>

<style>
  .blue {
    fill: var(--color-club-zaragoza);
  }
  .red {
    fill: var(--color-club-barcelona);
  }
  .grey {
    fill: var(--color-draw);
  }
  text {
    dominant-baseline: middle;
    font-size: clamp(12px, 2vw, 15px);
    font-weight: var(--font-weight-bold);
  }
  .total {
    font-family: var(--font-display);
    font-size: clamp(32px, 5vw, 46px);
  }
  .season {
    fill: var(--color-text-secondary);
    font-weight: 400;
  }
</style>
