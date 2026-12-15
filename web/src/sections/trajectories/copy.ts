import type { Language } from "@app/language";
import type { AnnotationId } from "./annotations";

export const trajectoryCopy = {
  es: {
    title: "¿Cómo han evolucionado ambos desde entonces?",
    caption: "Puestos en liga desde 2012/13",
    shortDivisionNames: {
      "Primera División": "1ª",
      "Segunda División": "2ª",
      "Primera Federación": "1ª RFEF",
    },
    clubAndSeason: "Club y temporada",
    division: "Categoría",
    position: "Puesto",
    group: "Grupo",
    inProgress: "En curso",
    positionOf: (position: number, total: number) => `${position} de ${total}`,
    divisionNames: {
      "Primera División": "Primera División",
      "Segunda División": "Segunda División",
      "Primera Federación": "Primera Federación",
    },
    chartDescription:
      "Puestos en liga desde 2012/13. El Barcelona permanece en Primera. El Zaragoza baja a Segunda en 2013/14 y juega en Primera Federación, grupo 2, en 2026/27. Los puestos de esa última temporada son provisionales.",
  },
  "en-GB": {
    title: "How have the two clubs fared since then?",
    caption: "League positions since 2012/13",
    shortDivisionNames: {
      "Primera División": "Tier 1",
      "Segunda División": "Tier 2",
      "Primera Federación": "Tier 3",
    },
    clubAndSeason: "Club and season",
    division: "Division",
    position: "Position",
    group: "Group",
    inProgress: "Season in progress",
    positionOf: (position: number, total: number) => `${position} of ${total}`,
    divisionNames: {
      "Primera División": "La Liga",
      "Segunda División": "Segunda División",
      "Primera Federación": "Primera Federación",
    },
    chartDescription:
      "League positions since 2012/13. Barcelona remain in La Liga. Real Zaragoza drop into the second tier in 2013/14 and play in Group 2 of the third tier in 2026/27. Positions for the current season are provisional.",
  },
};

export const trajectoryNoteCopy = {
  es: {
    zgz_descenso_2013:
      "Desde entonces, el Barça ha ganado otras siete Ligas. El Zaragoza todavía no ha vuelto a Primera.",
    zgz_descenso_2026:
      "Los blanquillos disputaron tres promociones de ascenso sin éxito. En 2026 descendieron a Primera Federación.",
  },
  "en-GB": {
    zgz_descenso_2013:
      "Barcelona won La Liga that season, while Real Zaragoza were relegated. Zaragoza have yet to return to the top flight.",
    zgz_descenso_2026:
      "Thirteen seasons after dropping out of La Liga, Zaragoza were relegated to the third tier.",
  },
} satisfies Record<Language, Record<AnnotationId, string>>;

export const leagueChampionLabel = {
  es: "Campeón de Liga",
  "en-GB": "La Liga champions",
} satisfies Record<Language, string>;

export const trajectoryMilestoneCopy: Record<
  Language,
  Readonly<Record<string, string | undefined>>
> = {
  es: {
    zgz_descenso_2013: "Descenso a Segunda",
    zgz_promocion_2015: "Sin ascenso en la final",
    zgz_promocion_2018: "Eliminado en semifinales",
    zgz_promocion_2020: "Sin ascenso en el playoff",
    bar_tercero_2021: "Tercero en Liga",
    zgz_descenso_2026: "Descenso a Primera Federación",
  },
  "en-GB": {
    zgz_descenso_2013: "Relegated to the second tier",
    zgz_promocion_2015: "Beaten in the play-off final",
    zgz_promocion_2018: "Beaten in the play-off semi-finals",
    zgz_promocion_2020: "Missed out in the play-offs",
    bar_tercero_2021: "Third in La Liga",
    zgz_descenso_2026: "Relegated to the third tier",
  },
};
