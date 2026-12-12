import { mount } from "svelte";
import App from "./App.svelte";
import "./styles/global.css";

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
