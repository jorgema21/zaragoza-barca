export const steps = {
  es: [
    "Antes de este reencuentro, el Zaragoza y el Barça se enfrentaron en 59 temporadas distintas.",
    "El 7 de enero de 1940, el Zaragoza ganó 3–1 al Barcelona. Es el primer encuentro de este archivo.",
    "La década de 1960 fue la más intensa. Los dos equipos se enfrentaron 29 veces.",
    "En esos 29 partidos, el Zaragoza sumó 13 victorias y el Barça, nueve. Los otros siete acabaron en empate.",
    "En el conjunto de los 144 partidos, el Barça ganó 79, el Zaragoza 34 y hubo 31 empates.",
  ],
  "en-GB": [
    "Before this reunion, Real Zaragoza and Barcelona met in 59 different seasons.",
    "On 7 January 1940, Real Zaragoza beat Barcelona 3–1 in the first match in our records.",
    "The clubs met 29 times in the 1960s, more than in any other decade.",
    "Zaragoza won 13 of those matches and Barcelona won nine. The other seven ended in draws.",
    "Across all 144 meetings, Barcelona won 79, Zaragoza won 34 and 31 ended in draws.",
  ],
};

export function visibility(index: number, total: number, progress: number) {
  const delay = (total - 1 - index) / total;
  return index === total - 1
    ? 1
    : Math.max(0, Math.min(1, (progress - delay) * 8));
}
