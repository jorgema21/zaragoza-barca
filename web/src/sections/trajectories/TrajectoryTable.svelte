<script lang="ts">
  import type { Language } from '../../app/language'
  import { trajectoryCopy } from './copy'
  import type { Trajectory } from './data'

  let { rows, language }: {
    rows: readonly Trajectory[]
    language: Language
  } = $props()

  const copy = $derived(trajectoryCopy[language])

  function divisionLabel(division: string) {
    const names: Readonly<Record<string, string | undefined>> = copy.divisionNames
    return names[division] ?? division
  }
</script>

<table>
  <caption>{copy.caption}</caption>
  <thead>
    <tr>
      <th scope="col">{copy.clubAndSeason}</th>
      <th scope="col">{copy.division}</th>
      <th scope="col">{copy.position}</th>
    </tr>
  </thead>
  <tbody>
    {#each rows as row (`${row.clubId}-${row.season}`)}
      <tr>
        <th scope="row">
          {row.club} · {row.season.replace('-', '/')}
        </th>
        <td>
          {divisionLabel(row.division)}
          {#if row.group} · {copy.group} {row.group}{/if}
        </td>
        <td>
          {copy.positionOf(row.position, row.teamCount)}
          {#if row.status === 'provisional'}
            <small>{copy.inProgress}</small>
          {/if}
        </td>
      </tr>
    {/each}
  </tbody>
</table>

<style>
  table {
    inline-size: 100%;
    border-collapse: collapse;
  }

  caption {
    text-align: start;
    margin-block-end: var(--space-1);
  }

  th,
  td {
    padding: var(--space-1);
    border-block-end: 1px solid var(--color-border);
    vertical-align: top;
  }

  small {
    display: block;
  }
</style>