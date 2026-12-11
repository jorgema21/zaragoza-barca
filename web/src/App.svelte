<script lang="ts">
  import LanguageSwitcher from "./app/LanguageSwitcher.svelte";
  import type { Language } from "./app/language";
  import IntroSection from "./sections/intro/IntroSection.svelte";
  import TrajectoriesSection from "./sections/trajectories/TrajectoriesSection.svelte";
  import LastMeetingSection from "./sections/last-meeting/LastMeetingSection.svelte";

  let { language: initialLanguage }: { language: Language } = $props();

  const base = import.meta.env.BASE_URL;
  const englishPath = `${base}en/`;

  let language = $derived(initialLanguage);
  let contentReady = $state(false);

  function syncLanguage() {
    const path = window.location.pathname.replace(/\/(?:index\.html)?$/, "");
    const english = englishPath.replace(/\/$/, "");

    language = path === english ? "en-GB" : "es";
    document.documentElement.lang = language;
  }

  function changeLanguage(nextLanguage: Language) {
    if (nextLanguage === language) return;

    const path = nextLanguage === "en-GB" ? englishPath : base;
    const { search, hash } = window.location;

    window.history.pushState(null, "", `${path}${search}${hash}`);
    syncLanguage();
  }

  function revealContent() {
    contentReady = true;
  }
</script>

<svelte:window onpopstate={syncLanguage} />

<LanguageSwitcher {language} onLanguageChange={changeLanguage} />

<main>
  <IntroSection {language} {contentReady} onContentReady={revealContent} />

  {#if contentReady}
    <div class="report-content">
      <LastMeetingSection {language} />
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
