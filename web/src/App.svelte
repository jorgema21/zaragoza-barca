<script lang="ts">
  import { onMount } from "svelte";
  import LanguageSwitcher from "@app/LanguageSwitcher.svelte";
  import ChapterNav from "@app/ChapterNav.svelte";
  import type { Language } from "@app/language";
  import IntroSection from "@sections/intro/IntroSection.svelte";
  import LastMeetingSection from "@sections/last-meeting/LastMeetingSection.svelte";
  import TrajectoriesSection from "@sections/trajectories/TrajectoriesSection.svelte";
  import CalendarSection from "@sections/calendar/CalendarSection.svelte";
  import EpisodesSection from "@sections/episodes/EpisodesSection.svelte";
  import ExplorerSection from "@sections/explorer/ExplorerSection.svelte";
  import ScorersSection from "@sections/players/ScorersSection.svelte";
  import SharedPlayers from "@sections/players/SharedPlayers.svelte";
  import FamiliarFaces from "@sections/players/FamiliarFaces.svelte";
  import CurrentForm from "@sections/current/CurrentForm.svelte";
  import TeamPerformance from "@sections/current/TeamPerformance.svelte";
  import CurrentScorers from "@sections/current/CurrentScorers.svelte";
  import ReunionSection from "@sections/reunion/ReunionSection.svelte";
  import EditorialFooter from "@app/EditorialFooter.svelte";

  let { language: initialLanguage }: { language: Language } = $props();

  const base = import.meta.env.BASE_URL;
  const englishPath = `${base}en/`;
  const fragment = window.location.hash.slice(1);
  const entryTarget = [
    "last-meeting",
    "trajectories-title",
    "explorer",
  ].includes(fragment)
    ? fragment
    : undefined;

  const descriptions = {
    es: "El Real Zaragoza y el FC Barcelona vuelven a enfrentarse tras trece años. Un reportaje interactivo sobre sus trayectorias y sus duelos históricos.",
    "en-GB":
      "Real Zaragoza and FC Barcelona meet again after 13 years. An interactive look at their paths since 2013 and their head-to-head history.",
  };

  let language = $derived(initialLanguage);
  let contentReady = $state(entryTarget !== undefined);

  onMount(() => {
    if (entryTarget) {
      document
        .getElementById(entryTarget)
        ?.scrollIntoView({ behavior: "instant" });
    }
  });

  function syncLanguage() {
    const path = window.location.pathname.replace(/\/(?:index\.html)?$/, "");
    const english = englishPath.replace(/\/$/, "");

    language = path === english ? "en-GB" : "es";
    document.documentElement.lang = language;
    document
      .querySelector('meta[name="description"]')
      ?.setAttribute("content", descriptions[language]);
    document.title =
      language === "es"
        ? "El reencuentro | Real Zaragoza y FC Barcelona"
        : "The Reunion | Real Zaragoza and FC Barcelona";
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

<main class:intro-pending={!contentReady}>
  <IntroSection
    {language}
    {contentReady}
    skipAnimation={entryTarget !== undefined}
    onContentReady={revealContent}
  />

  {#if contentReady}
    <ChapterNav {language} />
    <div class="report-content editorial-container">
      <LastMeetingSection {language} />
      <TrajectoriesSection {language} />
      <CalendarSection {language} />
      <EpisodesSection {language} />
      <ExplorerSection {language} />
      <ScorersSection {language} />
      <SharedPlayers {language} />
      <FamiliarFaces {language} />
      <CurrentForm {language} />
      <TeamPerformance {language} />
      <CurrentScorers {language} />
      <ReunionSection {language} />
      <EditorialFooter {language} />
    </div>
  {/if}
</main>

<style>
  main {
    --switcher-space: calc(
      max(var(--space-2), env(safe-area-inset-top, 0px)) + 3.5rem
    );
  }

  .report-content {
    padding-block: var(--space-6);
  }
</style>
