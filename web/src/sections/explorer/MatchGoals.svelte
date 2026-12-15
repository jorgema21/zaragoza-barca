<script lang="ts">
  import goals from "@data/matchGoals.json";
  import type { Language } from "@app/language";

  let {
    matchId,
    language,
    homeName,
    awayName,
  }: {
    matchId: string;
    language: Language;
    homeName: string;
    awayName: string;
  } = $props();

  const rows = $derived(goals.filter((goal) => goal.matchId === matchId));
  const es = $derived(language === "es");
  const sides = $derived(
    [homeName, awayName].map((club, index) => {
      const entries: { name: string; minutes: string[] }[] = [];
      for (const goal of rows) {
        if (goal.home !== (index === 0)) continue;
        let entry = entries.find((item) => item.name === goal.player);
        if (!entry) {
          entry = { name: goal.player, minutes: [] };
          entries.push(entry);
        }
        const suffix = goal.ownGoal
          ? es
            ? " (p. p.)"
            : " (OG)"
          : goal.penalty
            ? es
              ? " (pen.)"
              : " (pen)"
            : "";
        entry.minutes.push(goal.minute + "′" + suffix);
      }
      return { club, entries };
    }),
  );
</script>

{#snippet scorers()}
  <div class="goals">
    {#each sides as side (side.club)}
      <div>
        <b>{side.club}</b>
        {#each side.entries as entry (entry.name)}
          <p>{entry.name} <span>{entry.minutes.join(", ")}</span></p>
        {:else}
          <p>—</p>
        {/each}
      </div>
    {/each}
  </div>
{/snippet}

{#if rows.length}
  <div class="desktop-scorers">{@render scorers()}</div>
  {#key matchId}
    <details class="mobile-scorers">
      <summary>
        {es ? "Goleadores" : "Goalscorers"}
        <span aria-hidden="true"></span>
      </summary>
      {@render scorers()}
    </details>
  {/key}
{:else}
  <p class="empty">{es ? "Sin goles" : "No goals"}</p>
{/if}

<style>
  .goals {
    display: grid;
    grid-template-columns: repeat(2, minmax(0, 1fr));
    gap: 0.75rem;
    margin-block: 0.75rem;
    font-size: var(--font-size-interface);
    line-height: 1.4;
    border-block-start: 1px solid var(--color-border);
    padding-block-start: 0.65rem;
  }
  b {
    color: var(--color-heading);
  }
  p {
    margin: 0.22rem 0;
    overflow-wrap: anywhere;
  }
  span,
  .empty {
    color: var(--color-text-secondary);
  }

  .desktop-scorers {
    display: none;
  }
  .mobile-scorers {
    margin-block: 0.75rem;
    border-block: 1px solid var(--color-border);
    font-size: var(--font-size-interface);
  }
  summary {
    cursor: pointer;
    display: flex;
    align-items: center;
    justify-content: space-between;
    min-block-size: 2.75rem;
    list-style: none;
    color: var(--color-heading);
    font-weight: 700;
  }
  summary::-webkit-details-marker {
    display: none;
  }
  summary span {
    inline-size: 0.5rem;
    block-size: 0.5rem;
    border-inline-end: 2px solid currentColor;
    border-block-end: 2px solid currentColor;
    margin-inline-end: 0.5rem;
    transform: translateY(-0.1rem) rotate(45deg);
  }
  details[open] summary span {
    transform: translateY(0.1rem) rotate(225deg);
  }
  .mobile-scorers .goals {
    margin-block-start: 0;
    border: 0;
    padding-block-start: 0;
  }
  @media (min-width: 64rem) {
    .desktop-scorers {
      display: contents;
    }
    .mobile-scorers {
      display: none;
    }
  }
</style>
