<script lang="ts">
  import type { Language } from './language'

  let { language }: { language: Language } = $props()

  const base = import.meta.env.BASE_URL
</script>

<nav aria-label={language === 'es' ? 'Idioma del reportaje' : 'Report language'}>
  <a
    href={base}
    lang="es"
    hreflang="es"
    aria-current={language === 'es' ? 'page' : undefined}
  >
    Español
  </a>
  <a
    href={`${base}en/`}
    lang="en-GB"
    hreflang="en-GB"
    aria-current={language === 'en-GB' ? 'page' : undefined}
  >
    English
  </a>
</nav>

<style>
  nav {
    display: flex;
    flex-wrap: wrap;
    gap: var(--space-2);
  }
</style>