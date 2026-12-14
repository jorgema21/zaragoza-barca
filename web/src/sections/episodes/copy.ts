import type { Language } from "@app/language";

type Story = [string, string, string];

export const stories: Record<Language, Record<string, Story>> = {
  es: {
    copa_1965: [
      "Diez goles, seis goleadores zaragocistas",
      "Copa del Generalísimo · Cuartos de final",
      "El Zaragoza marcó seis veces y ningún jugador repitió. El Barça añadió cuatro en el único partido de los 144 que llegó a los diez goles.",
    ],
    ferias_1966: [
      "La final de Pujol",
      "Copa de Ferias · Final",
      "A los 90 minutos, el 2–3 igualaba la eliminatoria. En el último minuto de la prórroga, Lluís Pujol, de 19 años, marcó su tercer gol de la noche y le dio el título al Barça.",
    ],
    copa_1986: [
      "Una falta para levantar la Copa",
      "Copa del Rey · Final",
      "En el minuto 34, Rubén Sosa lanzó la falta que decidió la final del Vicente Calderón. El Zaragoza levantó su tercera Copa.",
    ],
    liga_1994: [
      "Seis goles al Barça",
      "Liga · Jornada 23",
      "Al descanso, el Zaragoza ya ganaba 4–1. Esnáider marcó dos tantos en la única victoria zaragocista por tres goles de diferencia ante el Barça.",
    ],
    supercopa_1994: [
      "Ganar en el Camp Nou y perder el título",
      "Supercopa de España · Final",
      "Higuera marcó tres de los cinco goles del Zaragoza en la vuelta. Aun así, el 0–2 de la ida le bastó al Barça para llevarse la Supercopa.",
    ],
    liga_1996: [
      "La frase que quedó en la memoria",
      "Liga · Jornada 5",
      "Del 3–1 al 3–5. Luis Enrique marcó primero en propia puerta y después para el Barça. Del diálogo entre Mejuto González y su asistente Rafa Guerrero se popularizó una versión que nunca se dijo así: «Rafa, no me jodas».",
    ],
    copa_2006: [
      "Tres goles en cinco minutos",
      "Copa del Rey · Cuartos de final",
      "Entre los minutos 22 y 27, el Zaragoza se puso 3–0. Diego Milito y Ewerthon terminaron con dos goles cada uno. En la vuelta, el Barça se quedó a un gol de igualar el global.",
    ],
    liga_2010: [
      "La noche de Messi",
      "Liga · Jornada 27",
      "Messi firmó un triplete. De los tres goles, el segundo se recuerda por la manera en que fue dejando atrás a sus defensores. Colunga recortó el 0–3 hasta el 2–3 e Ibrahimović cerró el partido de penalti.",
    ],
  },
  "en-GB": {
    copa_1965: [
      "Ten goals, six Zaragoza scorers",
      "Copa del Generalísimo · Quarter-finals",
      "Six different players scored for Zaragoza. Barcelona added four in the only one of the clubs’ 144 meetings to reach double figures.",
    ],
    ferias_1966: [
      "Pujol’s final",
      "Inter-Cities Fairs Cup · Final",
      "Barcelona led 3–2 after 90 minutes, leaving the tie level on aggregate. In the last minute of extra time, 19-year-old Lluís Pujol completed his hat-trick to win the trophy for Barça.",
    ],
    copa_1986: [
      "A free-kick to win the cup",
      "Copa del Rey · Final",
      "Rubén Sosa settled the final at the Vicente Calderón with a 34th-minute free-kick. Zaragoza lifted the cup for the third time.",
    ],
    liga_1994: [
      "Six past Barcelona",
      "La Liga · Matchday 23",
      "Zaragoza led 4–1 at half-time. Esnáider scored twice in their only three-goal win over Barcelona.",
    ],
    supercopa_1994: [
      "Victory at Camp Nou, but no trophy",
      "Spanish Super Cup · Final",
      "Higuera scored three of Zaragoza’s five goals in the second leg. Barcelona’s 2–0 first-leg win was enough to secure the Super Cup.",
    ],
    liga_1996: [
      "The words that stuck",
      "La Liga · Matchday 5",
      "Zaragoza led 3–1 but lost 5–3. Luis Enrique scored at both ends. The exchange between referee Mejuto González and his assistant Rafa Guerrero became famous for a line neither said in quite those words: “Rafa, you’ve got to be kidding me.”",
    ],
    copa_2006: [
      "Three goals in five minutes",
      "Copa del Rey · Quarter-finals",
      "Zaragoza went 3–0 up between the 22nd and 27th minutes. Diego Milito and Ewerthon scored twice each. Barcelona fell a goal short of levelling the tie in the return leg.",
    ],
    liga_2010: [
      "Messi’s night",
      "La Liga · Matchday 27",
      "Messi scored a hat-trick, weaving past defender after defender for his second. Colunga cut Barcelona’s lead from 3–0 to 3–2 before Ibrahimović sealed the win from the spot.",
    ],
  },
};
