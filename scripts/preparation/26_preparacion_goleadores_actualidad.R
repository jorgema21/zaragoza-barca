library(readr)
library(dplyr)
library(tibble)

source("scripts/config/report.R")

actualidad <- read_csv(
  "data/clean/actualidad.csv",
  col_types = cols(
    .default = col_character(),
    fecha = col_date(),
    fecha_corte = col_date(),
    goles_favor = col_integer(),
    goles_local = col_integer(),
    goles_visitante = col_integer()
  )
)

actualidad <- actualidad |>
  mutate(
    url_partido = na_if(trimws(url_partido), ""),
    url_partido = if_else(
      grepl("/NA$", url_partido),
      NA_character_,
      url_partido
    )
  )

stopifnot(
  all(actualidad$fecha_corte == report_config$cutoff_date),
  all(actualidad$temporada == report_config$season)
)

goles_bdfutbol <- read_csv(
  "data/raw/goles_actualidad_bdfutbol.csv",
  col_types = cols(
    .default = col_character(),
    fecha = col_date(),
    fecha_corte = col_date(),
    es_penalti = col_logical(),
    es_propia_puerta = col_logical()
  )
)

control_fichas <- read_csv(
  "data/raw/control_goles_actualidad.csv",
  col_types = cols(
    .default = col_character(),
    fecha = col_date(),
    fecha_corte = col_date(),
    coincide = col_logical(),
    goles_local = col_integer(),
    goles_visitante = col_integer()
  )
)

complemento <- read_csv(
  "data/manual/goles_actualidad_complementarios.csv",
  col_types = cols(
    .default = col_character(),
    fecha = col_date(),
    fecha_revision_fuente = col_date(),
    es_penalti = col_logical(),
    es_propia_puerta = col_logical()
  )
)

stopifnot(
  n_distinct(actualidad$fecha_corte) == 1L,
  !anyNA(actualidad$fecha_corte),
  !anyNA(control_fichas$fecha_corte),
  !anyNA(goles_bdfutbol$fecha_corte),
  n_distinct(control_fichas$fecha_corte) == 1L,
  all(control_fichas$coincide),
  all(
    goles_bdfutbol$fecha_corte ==
      first(control_fichas$fecha_corte)
  ),
  all(
    control_fichas$fecha_corte <=
      report_config$cutoff_date
  ),
  !anyNA(complemento$id_jugador),
  !anyNA(complemento$es_penalti),
  !anyNA(complemento$es_propia_puerta),
  anyDuplicated(control_fichas$url_partido) == 0L
)

partidos_con_ficha <- actualidad |>
  filter(!is.na(url_partido))

claves_fichas <- c(
  "url_partido",
  "fecha",
  "local",
  "visitante",
  "goles_local",
  "goles_visitante"
)

fichas_necesarias <- partidos_con_ficha |>
  select(all_of(claves_fichas)) |>
  distinct()

stopifnot(
  nrow(
    anti_join(
      fichas_necesarias,
      control_fichas,
      by = claves_fichas
    )
  ) == 0L,
  nrow(
    anti_join(
      control_fichas,
      fichas_necesarias,
      by = claves_fichas
    )
  ) == 0L,
  nrow(
    anti_join(
      goles_bdfutbol,
      control_fichas,
      by = c(
        "url_partido",
        "id_partido",
        "fecha",
        "local",
        "visitante"
      )
    )
  ) == 0L
)

goles_fichas <- goles_bdfutbol |>
  rename(fecha_corte_fuente = fecha_corte) |>
  inner_join(
    partidos_con_ficha |>
      select(
        url_partido, equipo, fecha_corte,
        competicion_normalizada
      ),
    by = "url_partido",
    relationship = "many-to-many"
  ) |>
  filter(equipo_beneficiado == equipo) |>
  mutate(
    origen_gol = "BDFutbol",
    url_fuente_gol = url_partido
  )

partidos_sin_ficha <- actualidad |>
  filter(
    is.na(url_partido) |
      !nzchar(trimws(url_partido))
  )

claves_complemento <- c(
  "fecha", "local", "visitante",
  "equipo_autor" = "equipo"
)

stopifnot(
  nrow(
    anti_join(
      complemento,
      actualidad,
      by = claves_complemento
    )
  ) == 0L
)

goles_complemento <- complemento |>
  inner_join(
    partidos_sin_ficha |>
      select(
        fecha, local, visitante, equipo,
        competicion_normalizada, fecha_corte
      ),
    by = claves_complemento,
    relationship = "many-to-one"
  ) |>
  mutate(equipo = equipo_autor)

goles_clubes <- bind_rows(
  goles_fichas,
  goles_complemento
)

recuento_goles <- goles_clubes |>
  count(
    equipo, fecha, local, visitante,
    name = "goles_reconstruidos"
  )

control_clubes <- actualidad |>
  left_join(
    recuento_goles,
    by = c("equipo", "fecha", "local", "visitante"),
    relationship = "one-to-one"
  ) |>
  mutate(
    goles_reconstruidos = coalesce(
      goles_reconstruidos, 0L
    ),
    coincide = goles_favor == goles_reconstruidos
  )

if (!all(control_clubes$coincide)) {
  stop("Faltan goles o hay duplicados en algún partido.")
}

goles_jugadores <- goles_clubes |>
  filter(!es_propia_puerta)

stopifnot(
  !anyNA(goles_jugadores$id_jugador),
  !anyNA(goles_jugadores$jugador_original)
)

ranking <- goles_jugadores |>
  group_by(equipo, id_jugador) |>
  summarise(
    nombres_fuente = paste(
      sort(unique(jugador_original)),
      collapse = " / "
    ),
    goles = n(),
    goles_penalti = sum(es_penalti),
    fecha_corte = first(fecha_corte),
    .groups = "drop"
  ) |>
  arrange(equipo, desc(goles), id_jugador)

top_goleadores_actualidad <- ranking |>
  group_by(equipo) |>
  slice_max(
    order_by = goles,
    n = 3,
    with_ties = TRUE
  ) |>
  ungroup() |>
  arrange(equipo, desc(goles), id_jugador)

desglose <- goles_jugadores |>
  count(
    equipo, id_jugador,
    competicion_normalizada, fecha_corte,
    name = "goles"
  ) |>
  arrange(
    equipo, id_jugador,
    competicion_normalizada
  )

dir.create(
  "data/analysis",
  recursive = TRUE,
  showWarnings = FALSE
)

write_csv(
  ranking,
  "data/analysis/ranking_goleadores_actualidad.csv"
)

write_csv(
  top_goleadores_actualidad,
  "data/analysis/top_goleadores_actualidad.csv"
)

write_csv(
  desglose,
  "data/analysis/goleadores_actualidad_competiciones.csv"
)
