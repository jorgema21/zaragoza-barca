import { author } from "@app/credits";
import { elapsed } from "@report/data/lastMeeting";

const daysEs = String(elapsed.days).replace(/\B(?=(\d{3})+(?!\d))/g, ".");
const daysEn = new Intl.NumberFormat("en-GB").format(elapsed.days);

export const introCopy = {
  es: {
    title: "El reencuentro",
    elapsedPrefix: "Han pasado",
    elapsedValues: [
      `${daysEs} días`,
      `${elapsed.years} años`,
      `${elapsed.months} meses`,
    ],
    elapsedSuffix: "desde la última vez.",
    continueLabel: "Ir al último encuentro",
    byline: `Un proyecto de ${author}`,
  },
  "en-GB": {
    title: "The Reunion",
    elapsedPrefix: "It’s been",
    elapsedValues: [
      `${daysEn} days`,
      `${elapsed.years} years`,
      `${elapsed.months} months`,
    ],
    elapsedSuffix: "since they last met.",
    continueLabel: "Go to the last meeting",
    byline: `A project by ${author}`,
  },
};
