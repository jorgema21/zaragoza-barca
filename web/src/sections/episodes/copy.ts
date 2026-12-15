import type { Language } from "@app/language";

type Story = [string, string, string];

export const stories: Record<Language, Record<string, Story>> = {
  es: {
    copa_1965: [
      "Diez goles, seis goleadores zaragocistas",
      "Copa del Generalísimo · Cuartos de final",
      "Los azulgranas se adelantaron hasta tres veces en el marcador. Canario, Violeta, Marcelino, Isasi, Santos y Villa firmaron los seis tantos del Zaragoza en el duelo más goleador de la historia entre ambos clubes.",
    ],
    ferias_1966: [
      "La final de Pujol",
      "Copa de Ferias · Final",
      "El Zaragoza había ganado en el Camp Nou, pero el Barça forzó la prórroga en La Romareda. A un minuto del final, un joven de 19 años completó su triplete. Lluís Pujol decidió la Copa de Ferias.",
    ],
    copa_1986: [
      "La zurda de Rubén Sosa",
      "Copa del Rey · Final",
      "Hacía veinte años que el Zaragoza no levantaba la Copa. Una falta lanzada por el uruguayo Rubén Sosa en el minuto 34 de la final del Vicente Calderón puso fin a aquella espera. Era el tercer título copero de los blanquillos.",
    ],
    liga_1994: [
      "Media docena al Dream Team",
      "Liga · Jornada 23",
      "El Dream Team de Cruyff se llevó seis de La Romareda. Cáceres, Gay y un doblete de Esnáider dejaron el partido 4–1 al descanso. Higuera y Poyet completaron la goleada ante el equipo que acabaría conquistando aquella Liga.",
    ],
    supercopa_1994: [
      "Cinco goles para quedarse sin título",
      "Supercopa de España · Final",
      "Ni siquiera un triplete del Paquete Higuera fue suficiente. El Zaragoza marcó cinco goles en el Camp Nou, pero los dos que Stoichkov y Amor habían conseguido tres días antes en La Romareda dieron al Barça la Supercopa de España.",
    ],
    liga_1996: [
      "«Rafa, no me jodas»",
      "Liga · Jornada 5",
      "Luis Enrique marcó en ambas porterías y Ronaldo firmó un doblete en la remontada azulgrana. Pero aquel partido pasó a la historia por una conversación entre Mejuto González y su asistente, Rafa Guerrero. La célebre frase nunca se pronunció en esos términos.",
    ],
    copa_2006: [
      "Tres goles en cinco minutos",
      "Copa del Rey · Cuartos de final",
      "Cinco minutos bastaron para que Diego Milito y Ewerthon pusieran al Zaragoza tres goles por delante. Larsson y Ronaldinho recortaron distancias, pero Milito, de penalti y en el descuento, firmó el 4–2 que acabaría siendo decisivo en la eliminatoria.",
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
      "Barcelona took the lead three times. Canario, Violeta, Marcelino, Isasi, Santos and Villa scored Zaragoza’s six goals in the highest-scoring meeting in the history of the two clubs.",
    ],
    ferias_1966: [
      "Pujol’s final",
      "Inter-Cities Fairs Cup · Final",
      "Zaragoza had won at Camp Nou, but Barça forced extra time at La Romareda. With a minute to go, a 19-year-old completed his hat-trick. Lluís Pujol had won the Inter-Cities Fairs Cup for Barcelona.",
    ],
    copa_1986: [
      "Rubén Sosa’s left foot",
      "Copa del Rey · Final",
      "Twenty years had passed since Zaragoza last lifted the cup. A 34th-minute free-kick from Uruguay’s Rubén Sosa at the Vicente Calderón ended the wait. It was Zaragoza’s third cup triumph.",
    ],
    liga_1994: [
      "Half a dozen past the Dream Team",
      "La Liga · Matchday 23",
      "Cruyff’s Dream Team conceded six at La Romareda. Goals from Cáceres and Gay and a brace from Esnáider put Zaragoza 4–1 ahead at half-time. Higuera and Poyet completed the rout against the side that would go on to win La Liga.",
    ],
    supercopa_1994: [
      "Five goals and no trophy",
      "Spanish Super Cup · Final",
      "Not even a hat-trick from Paquete Higuera was enough. Zaragoza scored five at Camp Nou, but the two goals Stoichkov and Amor had scored three days earlier at La Romareda secured the Spanish Super Cup for Barça.",
    ],
    liga_1996: [
      "“Rafa, you’ve got to be kidding me”",
      "La Liga · Matchday 5",
      "Luis Enrique scored at both ends and Ronaldo struck twice in Barcelona’s comeback. Yet the match is remembered for an exchange between referee Mejuto González and his assistant, Rafa Guerrero. The famous line was never spoken in quite those words.",
    ],
    copa_2006: [
      "Three goals in five minutes",
      "Copa del Rey · Quarter-finals",
      "Diego Milito and Ewerthon needed just five minutes to put Zaragoza three goals ahead. Larsson and Ronaldinho narrowed the gap, but Milito’s stoppage-time penalty made it 4–2, a goal that would prove decisive in the tie.",
    ],
    liga_2010: [
      "Messi’s night",
      "La Liga · Matchday 27",
      "Messi scored a hat-trick, weaving past defender after defender for his second. Colunga cut Barcelona’s lead from 3–0 to 3–2 before Ibrahimović sealed the win from the spot.",
    ],
  },
};
