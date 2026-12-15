export const steps = {
  es: [
    "Entre 1940 y 2013, el Real Zaragoza y el Barcelona se enfrentaron en 59 temporadas distintas.",
    "Todo empezó un 7 de enero de 1940, con una victoria del Zaragoza por 3–1.",
    "Los años sesenta fueron los de mayor rivalidad. Se enfrentaron hasta 29 veces.",
    "Eran los tiempos de los Magníficos. El Zaragoza se impuso en 13 ocasiones, el Barça en nueve y los otros siete encuentros terminaron en empate.",
    "El balance histórico favorece al Barça, con 79 victorias frente a las 34 del Zaragoza. Otros 31 partidos terminaron en empate.",
  ],
  "en-GB": [
    "Between 1940 and 2013, Real Zaragoza and Barcelona met in 59 different seasons.",
    "It all began on 7 January 1940, with a 3–1 victory for Zaragoza.",
    "The rivalry peaked in the 1960s, when the two sides met 29 times.",
    "This was the era of Los Magníficos, Zaragoza’s celebrated forward line. Zaragoza won 13 times, Barça nine, and the other seven matches ended in draws.",
    "Barça lead the head-to-head record with 79 wins to Zaragoza’s 34. Another 31 matches ended in draws.",
  ],
};

export function visibility(index: number, total: number, progress: number) {
  const delay = (total - 1 - index) / total;
  return index === total - 1
    ? 1
    : Math.max(0, Math.min(1, (progress - delay) * 8));
}
