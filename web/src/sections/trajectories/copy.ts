import type { Language } from "../../app/language";
import type { AnnotationId } from "./annotations";

export const trajectoryCopy = {
  es: {
    title: "¿Cómo han evolucionado ambos desde entonces?",
    caption: "Puestos en liga desde 2012/13",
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

export const trajectoryAnnotationCopy = {
  es: {
    zgz_descenso_2013: "El Zaragoza desciende a Segunda.",
    zgz_descenso_2026: "El Zaragoza desciende a Primera Federación.",
  },
  "en-GB": {
    zgz_descenso_2013: "Real Zaragoza are relegated to the second tier.",
    zgz_descenso_2026: "Real Zaragoza are relegated to the third tier.",
  },
} satisfies Record<Language, Record<AnnotationId, string>>;
