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

<nav
  aria-label={language === "es" ? "Idioma del reportaje" : "Report language"}
>
  <a
    href={base}
    lang="es"
    hreflang="es"
    aria-current={language === "es" ? "page" : undefined}
    onclick={(event) => selectLanguage(event, "es")}
  >
    Español
  </a>
  <a
    href={`${base}en/`}
    lang="en-GB"
    hreflang="en-GB"
    aria-current={language === "en-GB" ? "page" : undefined}
    onclick={(event) => selectLanguage(event, "en-GB")}
  >
    English
  </a>
</nav>

<style>
  nav {
    position: fixed;
    z-index: 10;
    inset-block-start: max(var(--space-2), env(safe-area-inset-top, 0px));
    inset-inline-end: max(var(--page-gutter), env(safe-area-inset-right, 0px));
    display: flex;
    gap: var(--space-4);
    font-size: 0.8125rem;
  }

  a {
    display: grid;
    align-items: center;
    min-block-size: 2.75rem;
    color: var(--color-text);
    font-weight: 400;
    text-decoration: none;
  }

  a[aria-current="page"] {
    text-decoration: underline;
    text-decoration-thickness: 1px;
    text-underline-offset: 0.3em;
  }
</style>
