<script lang="ts">
  import type { Language } from "./language";

  let {
    language,
    onLanguageChange,
  }: {
    language: Language;
    onLanguageChange: (language: Language) => void;
  } = $props();

  const base = import.meta.env.BASE_URL;

  let suffix = $state(window.location.search + window.location.hash);

  function syncSuffix() {
    suffix = window.location.search + window.location.hash;
  }

  function selectLanguage(event: MouseEvent, nextLanguage: Language) {
    if (
      event.defaultPrevented ||
      event.button !== 0 ||
      event.metaKey ||
      event.ctrlKey ||
      event.shiftKey ||
      event.altKey
    )
      return;

    event.preventDefault();
    onLanguageChange(nextLanguage);
  }
</script>

<svelte:window onhashchange={syncSuffix} onpopstate={syncSuffix} />

<nav
  aria-label={language === "es" ? "Idioma del reportaje" : "Report language"}
>
  <a
    href={base + suffix}
    lang="es"
    hreflang="es"
    aria-label="Español"
    aria-current={language === "es" ? "page" : undefined}
    onclick={(event) => selectLanguage(event, "es")}
  >
    ES
  </a>
  <span aria-hidden="true">/</span>
  <a
    href={`${base}en/${suffix}`}
    lang="en-GB"
    hreflang="en-GB"
    aria-label="English"
    aria-current={language === "en-GB" ? "page" : undefined}
    onclick={(event) => selectLanguage(event, "en-GB")}
  >
    EN
  </a>
</nav>

<style>
  nav {
    position: fixed;
    z-index: 10;
    background: var(--color-background);
    inset-block-start: max(var(--space-2), env(safe-area-inset-top, 0px));
    inset-inline-end: max(var(--page-gutter), env(safe-area-inset-right, 0px));
    display: flex;
    align-items: center;
    gap: 0;
    font-size: var(--font-size-interface);
    line-height: var(--line-height-compact);
  }

  a {
    display: grid;
    align-items: center;
    min-inline-size: 2.75rem;
    min-block-size: 2.75rem;
    justify-items: center;
    color: var(--color-text-secondary);
    font-weight: var(--font-weight-regular);
    text-decoration: none;
  }

  a:focus-visible {
    outline-offset: -2px;
  }

  span {
    color: var(--color-text-secondary);
    font-weight: var(--font-weight-regular);
    user-select: none;
  }

  a[aria-current="page"] {
    color: var(--color-heading);
    font-weight: var(--font-weight-bold);
    text-decoration: underline;
    text-decoration-color: var(--color-editorial-accent);
    text-decoration-thickness: 2px;
    text-underline-offset: 0.3em;
  }

  @media (hover: hover) {
    a:hover {
      color: var(--color-editorial-accent);
    }
  }
</style>
