library(readr)
library(dplyr)
library(tibble)

source("scripts/config/report.R")

fuentes <- c(
  city = paste0(
    "https://www.mancity.com/matchday/fixtures/",
    "mens/2026/champions-league/",
    "barcelona-v-man-city-8-dec-2026"
  ),
  malaga = paste0(
    "https://www.malagacf.com/noticias/",
    "el-lider-se-impone-en-la-rosaleda-0-6"
  ),
  castilla = paste0(
    "https://www.realmadrid.com/en-US/news/",
    "football/academy/reports/",
    "cronica-castilla-zaragoza-j16-liga-12-12-2026"
  )
)

complemento <- tribble(
  ~fecha, ~local, ~visitante, ~equipo_autor,
  ~id_jugador, ~jugador_original, ~minuto_original,
  ~es_penalti, ~fuente, ~fecha_revision_fuente,

  "2026-12-08", "Barcelona", "Manchester City", "Barcelona",
  "110654", "Fermín", "34",
  FALSE, "city", "2026-12-11",

  "2026-12-08", "Barcelona", "Manchester City", "Barcelona",
  "70294", "Raphinha", "78",
  FALSE, "city", "2026-12-11",

  "2026-12-12", "Málaga", "Barcelona", "Barcelona",
  "110654", "Fermín", "16",
  FALSE, "malaga", "2026-12-13",

  "2026-12-12", "Málaga", "Barcelona", "Barcelona",
  "110654", "Fermín", "33",
  FALSE, "malaga", "2026-12-13",

  "2026-12-12", "Málaga", "Barcelona", "Barcelona",
  "70294", "Raphinha", "45+4",
  TRUE, "malaga", "2026-12-13",

  "2026-12-12", "Málaga", "Barcelona", "Barcelona",
  "25286", "Gabriel Jesus", "77",
  FALSE, "malaga", "2026-12-13",

  "2026-12-12", "Málaga", "Barcelona", "Barcelona",
  "25286", "Gabriel Jesus", "80",
  FALSE, "malaga", "2026-12-13",

  "2026-12-12", "Málaga", "Barcelona", "Barcelona",
  "43777", "Adeyemi", "85",
  FALSE, "malaga", "2026-12-13",

  "2026-12-12", "Real Madrid Castilla", "Zaragoza", "Zaragoza",
  "404871", "Sans", "18",
  FALSE, "castilla", "2026-12-13",

  "2026-12-12", "Real Madrid Castilla", "Zaragoza", "Zaragoza",
  "209181", "Saidu", "82",
  FALSE, "castilla", "2026-12-13"
) |>
  mutate(
    fecha = as.Date(fecha),
    es_propia_puerta = FALSE,
    equipo_beneficiado = equipo_autor,
    origen_gol = "Complemento",
    url_fuente_gol = unname(fuentes[fuente]),
    fecha_revision_fuente = as.Date(fecha_revision_fuente)
  ) |>
  select(-fuente) |>
  arrange(fecha, local, visitante)

stopifnot(
  !anyNA(complemento),
  all(complemento$fecha <= report_config$cutoff_date),
  all(complemento$fecha_revision_fuente >= complemento$fecha),
  all(grepl("^[0-9]+$", complemento$id_jugador)),
  all(
    grepl(
      "^[0-9]+(\\+[0-9]+)?$",
      complemento$minuto_original
    )
  ),
  all(
    complemento$equipo_autor == complemento$local |
      complemento$equipo_autor == complemento$visitante
  ),
  anyDuplicated(
    complemento |>
      select(
        fecha,
        local,
        visitante,
        id_jugador,
        minuto_original
      )
  ) == 0L
)

partidos_complementarios <- read_csv(
  "data/raw/partidos_complementarios.csv",
  col_types = cols(
    .default = col_character(),
    goles_local = col_integer(),
    goles_visitante = col_integer()
  )
) |>
  mutate(
    fecha = as.Date(fecha, format = "%d/%m/%Y"),
    goles_esperados = if_else(
      equipo == local,
      goles_local,
      goles_visitante
    )
  )

control_complemento <- complemento |>
  count(
    fecha, local, visitante,
    equipo_beneficiado,
    name = "goles_registrados"
  ) |>
  full_join(
    partidos_complementarios |>
      select(
        fecha, local, visitante,
        equipo_beneficiado = equipo,
        goles_esperados
      ),
    by = c(
      "fecha", "local", "visitante",
      "equipo_beneficiado"
    ),
    relationship = "one-to-one"
  ) |>
  mutate(
    goles_registrados = coalesce(goles_registrados, 0L)
  )

stopifnot(
  !anyNA(control_complemento$goles_esperados),
  all(
    control_complemento$goles_registrados ==
      control_complemento$goles_esperados
  )
)

dir.create(
  "data/manual",
  recursive = TRUE,
  showWarnings = FALSE
)

write_csv(
  complemento,
  "data/manual/goles_actualidad_complementarios.csv"
)
