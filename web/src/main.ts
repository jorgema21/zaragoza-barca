import { mount } from "svelte";
import App from "./App.svelte";

import "@fontsource/cormorant-garamond/latin-700.css";
import "@fontsource/lato/latin-400.css";
import "@fontsource/lato/latin-700.css";

import "@core/styles/tokens.css";
import "@report/styles/theme.css";
import "@core/styles/base.css";
import "@core/styles/layout.css";
import "@report/styles/report.css";

const target = document.getElementById("app");

if (!target) {
  throw new Error("Missing #app mount element");
}

const app = mount(App, {
  target,
  props: {
    language: document.documentElement.lang === "en-GB" ? "en-GB" : "es",
  },
});

export default app;
