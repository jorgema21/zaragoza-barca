import { fileURLToPath } from "node:url";
import { svelte } from "@sveltejs/vite-plugin-svelte";
import { defineConfig } from "vite";

export default defineConfig({
  base: "/zaragoza-barca/",
  plugins: [svelte()],
  resolve: {
    tsconfigPaths: true,
  },
  input: {
    es: fileURLToPath(new URL("./index.html", import.meta.url)),
    en: fileURLToPath(new URL("./en/index.html", import.meta.url)),
  },
});
