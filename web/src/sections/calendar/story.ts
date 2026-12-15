export const steps = {
  "es": [
    "Entre 1940 y 2013, el Real Zaragoza y el Barcelona se enfrentaron en 59 temporadas distintas.",
    "El primer duelo se disputó el 7 de enero de 1940. El conjunto aragonés se impuso por 3–1.",
    "Nunca se enfrentaron tanto como en los años sesenta, cuando disputaron 29 partidos.",
    "Fue la década de los Magníficos. Los zaragocistas sumaron 13 victorias frente a las nueve de los culés y siete empates.",
    "En los 144 enfrentamientos, el Barça suma 79 victorias y el Zaragoza, 34. Los 31 restantes acabaron en empate."
  ],
  "en-GB": [
    "Between 1940 and 2013, Real Zaragoza and Barcelona met in 59 different seasons.",
    "The two sides first met on 7 January 1940. Zaragoza won 3–1.",
    "They faced each other 29 times in the 1960s, more than in any other decade.",
    "It was the decade of Los Magníficos, Zaragoza’s celebrated forward line. Zaragoza won 13 games and Barça nine. Seven ended in draws.",
    "Of their 144 meetings, Barça have won 79 and Zaragoza 34. The other 31 ended in draws."
  ]
};

export function visibility(index: number, total: number, progress: number) {
  const delay = (total - 1 - index) / total;
  return index === total - 1
    ? 1
    : Math.max(0, Math.min(1, (progress - delay) * 8));
}
