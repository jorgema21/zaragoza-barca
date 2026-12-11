<script lang="ts">
  import LanguageSwitcher from './app/LanguageSwitcher.svelte'
  import type { Language } from './app/language'
  import IntroSection from './sections/intro/IntroSection.svelte'
  import TrajectoriesSection from './sections/trajectories/TrajectoriesSection.svelte'

  let { language }: { language: Language } = $props()
  let contentReady = $state(false)
</script>

<main>
  <IntroSection
    {language}
    {contentReady}
    onContentReady={() => {
      contentReady = true
    }}
  />

  {#if contentReady}
    <div class="report-content">
      <LanguageSwitcher {language} />
      <TrajectoriesSection {language} />
    </div>
  {/if}
</main>

<style>
  .report-content {
    max-inline-size: var(--content-max-width);
    margin-inline: auto;
    padding: var(--space-3) var(--page-gutter);
  }
</style>