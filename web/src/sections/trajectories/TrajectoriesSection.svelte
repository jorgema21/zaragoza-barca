<script lang="ts">
  import type { Language } from '../../app/language'
  import { trajectoryCopy } from './copy'
  import { trajectories } from './data'
  import TrajectoryTable from './TrajectoryTable.svelte'

  let { language }: { language: Language } = $props()
</script>

<section aria-labelledby="trajectories-title">
  <h2 id="trajectories-title">{trajectoryCopy[language].title}</h2>
  <TrajectoryTable rows={trajectories} {language} />
</section>