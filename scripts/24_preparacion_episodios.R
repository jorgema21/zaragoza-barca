library(readr)
library(dplyr)
library(tibble)

partidos <- read_csv(
  "data/clean/partidos.csv",
  col_types = cols(
    .default = col_character(),
    fecha = col_date(),
    goles_local = col_integer(),
    goles_visitante = col_integer()
  )
)

goles <- read_csv(
  "data/clean/goles.csv",
  col_types = cols(
    .default = col_character(),
    orden_gol = col_integer()
  )
)

episodios <- tribble(
  ~id_episodio, ~orden, ~titulo_trabajo, ~motivo, ~dibujo_propuesto,
  "copa_1965", 1L,
  "Diez goles",
  "Único partido con diez goles en los 144 encuentros del archivo.",
  "Los seis goleadores del Zaragoza",
  
  "ferias_1966", 2L,
  "La final de Pujol",
  "El Barcelona conquista la Copa de Ferias con un triplete de Pujol en la vuelta.",
  "Lluís Pujol",
  
  "copa_1986", 3L,
  "Un gol para una Copa",
  "Una falta de Rubén Sosa decide la final a favor del Zaragoza.",
  "Rubén Sosa lanzando la falta",
  
  "liga_1994", 4L,
  "La mayor victoria zaragocista",
  "Única victoria del Zaragoza por tres goles de margen en el archivo.",
  "Esnáider",
  
  "supercopa_1994", 5L,
  "Ganar el partido y perder el título",
  "El Zaragoza vence 4–5 en la vuelta, pero el Barcelona gana el global.",
  "Higuera",
  
  "liga_1996", 6L,
  "El partido del Rafa, no me jodas",
  "La polémica arbitral y una frase popularizada que no se pronunció literalmente.",
  "Mejuto González y Rafa Guerrero",
  
  "copa_2006", 7L,
  "Tres goles en cinco minutos",
  "El Zaragoza abre una ventaja en la ida que conserva en el global.",
  "Diego Milito y Ewerthon",
  
  "liga_2010", 8L,
  "La noche de Messi",
  "Triplete de Messi, con su segundo gol como centro del relato.",
  "Messi durante la jugada del segundo gol"
) |>
  mutate(
    estado_texto = "borrador",
    estado_dibujo = "propuesto"
  )

relaciones <- tribble(
  ~id_episodio, ~orden_partido, ~id_partido, ~papel, ~sede_neutral,
  "copa_1965", 1L, "503750", "principal", FALSE,
  "copa_1965", 2L, "503752", "contexto", FALSE,
  "ferias_1966", 1L, "470135", "contexto", FALSE,
  "ferias_1966", 2L, "470136", "principal", FALSE,
  "copa_1986", 1L, "515760", "principal", TRUE,
  "liga_1994", 1L, "19229", "principal", FALSE,
  "supercopa_1994", 1L, "490080", "contexto", FALSE,
  "supercopa_1994", 2L, "490081", "principal", FALSE,
  "liga_1996", 1L, "20353", "principal", FALSE,
  "copa_2006", 1L, "500971", "principal", FALSE,
  "copa_2006", 2L, "500974", "contexto", FALSE,
  "liga_2010", 1L, "25866", "principal", FALSE
)

fuentes <- tribble(
  ~id_episodio, ~entidad, ~url_fuente, ~uso,
  "copa_1965",
  "ADN Zaragocista",
  "https://adnzaragocista.com/partidos-historicos/",
  "Contraste de la secuencia de goles",
  
  "ferias_1966",
  "FC Barcelona",
  "https://www.fcbarcelona.es/es/club/noticias/4579316/60-anos-de-la-conquista-de-la-copa-de-ferias-de-1966",
  "Prórroga, triplete de Pujol y contexto de la final",
  
  "copa_1986",
  "Real Zaragoza",
  "https://www.realzaragoza.com/campeones-copa-1986",
  "Sede neutral, gol de falta y título",
  
  "liga_1994",
  "FC Barcelona Players",
  "https://players.fcbarcelona.com/en/match/19229-zaragoza-barcelona",
  "Contraste del encuentro y del resultado",
  
  "supercopa_1994",
  "RFEF",
  "https://rfef.es/sites/default/files/pdf/revista/revista_rfef_203_agosto_2016.pdf",
  "Campeón y resultado global",
  
  "liga_1996",
  "RTVE",
  "https://www.rtve.es/play/audios/joyas-del-archivo-sonoro/rafa-guerrero-jodas-mejuto-gonzalez-futbol-fc-barcelona-zaragoza-1996/17238383/",
  "Diálogo arbitral y diferencia respecto a la frase popularizada",
  
  "copa_2006",
  "UEFA",
  "https://www.uefa.com/news-media/news/01b1-0e6d5d6d91f2-7a3dd8e4ba33-1000--barca-run-ended-in-copa-del-rey-coup/",
  "Resultado de la ida y dobletes de Milito y Ewerthon",
  
  "liga_2010",
  "RTVE",
  "https://www.rtve.es/deportes/20100321/pulga-se-hace-gigante-romareda/324582.shtml",
  "Jugada del segundo gol de Messi y contexto del partido"
) |>
  mutate(
    fecha_revision = as.Date("2026-12-11")
  )

stopifnot(
  nrow(episodios) == 8L,
  anyDuplicated(episodios$id_episodio) == 0L,
  setequal(episodios$orden, seq_len(8L)),
  nrow(relaciones) == 12L,
  anyDuplicated(relaciones$id_partido) == 0L,
  anyDuplicated(partidos$id_partido) == 0L,
  all(relaciones$id_episodio %in% episodios$id_episodio),
  all(relaciones$id_partido %in% partidos$id_partido),
  all(fuentes$id_episodio %in% episodios$id_episodio),
  setequal(fuentes$id_episodio, episodios$id_episodio),
  !anyNA(episodios),
  !anyNA(relaciones),
  !anyNA(fuentes)
)

principales <- relaciones |>
  filter(papel == "principal") |>
  count(id_episodio)

stopifnot(
  setequal(principales$id_episodio, episodios$id_episodio),
  all(principales$n == 1L)
)

episodios_partidos <- relaciones |>
  left_join(
    partidos,
    by = "id_partido"
  ) |>
  left_join(
    episodios |>
      select(id_episodio, orden),
    by = "id_episodio"
  ) |>
  mutate(
    marcador = paste0(goles_local, "–", goles_visitante)
  ) |>
  arrange(orden, orden_partido)

control_goles <- episodios_partidos |>
  select(
    id_partido, local, visitante,
    goles_local, goles_visitante
  ) |>
  left_join(
    goles |>
      count(
        id_partido,
        equipo_beneficiado,
        name = "goles_registrados"
      ),
    by = "id_partido"
  ) |>
  group_by(
    id_partido, local, visitante,
    goles_local, goles_visitante
  ) |>
  summarise(
    goles_local_registrados = sum(
      goles_registrados[equipo_beneficiado == local],
      na.rm = TRUE
    ),
    goles_visitante_registrados = sum(
      goles_registrados[equipo_beneficiado == visitante],
      na.rm = TRUE
    ),
    .groups = "drop"
  )

stopifnot(
  nrow(episodios_partidos) == 12L,
  !anyNA(episodios_partidos$fecha),
  all(
    control_goles$goles_local ==
      control_goles$goles_local_registrados
  ),
  all(
    control_goles$goles_visitante ==
      control_goles$goles_visitante_registrados
  )
)

dir.create(
  "data/manual",
  recursive = TRUE,
  showWarnings = FALSE
)

dir.create(
  "data/clean",
  recursive = TRUE,
  showWarnings = FALSE
)

write_csv(
  episodios,
  "data/manual/episodios.csv"
)

write_csv(
  relaciones,
  "data/manual/episodios_relaciones.csv"
)

write_csv(
  fuentes,
  "data/manual/episodios_fuentes.csv"
)

write_csv(
  episodios_partidos,
  "data/clean/episodios_partidos.csv"
)

episodios_partidos |>
  select(
    orden, id_episodio, papel,
    fecha, local, marcador, visitante
  ) |>
  print(n = Inf, width = Inf)