library(readr)
library(dplyr)
library(tibble)

actualidad <- read_csv(
  "data/clean/actualidad.csv",
  col_types = cols(
    .default = col_character(),
    fecha = col_date(),
    fecha_corte = col_date(),
    goles_favor = col_integer()
  )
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
    coincide = col_logical()
  )
)

complemento <- tribble(
  ~fecha, ~local, ~visitante, ~equipo_autor,
  ~id_jugador, ~jugador_original, ~minuto_original,
  "2026-12-08", "Barcelona", "Manchester City",
  "Barcelona", "110654", "Fermín", "34",
  "2026-12-08", "Barcelona", "Manchester City",
  "Barcelona", "70294", "Raphinha", "78"
) |>
  mutate(
    fecha = as.Date(fecha),
    es_penalti = FALSE,
    es_propia_puerta = FALSE,
    equipo_beneficiado = equipo_autor,
    origen_gol = "Complemento",
    url_fuente_gol = paste0(
      "https://www.mancity.com/matchday/fixtures/",
      "mens/2026/champions-league/",
      "barcelona-v-man-city-8-dec-2026"
    ),
    fecha_revision_fuente = as.Date("2026-12-11")
  )

stopifnot(
  n_distinct(actualidad$fecha_corte) == 1L,
  !anyNA(actualidad$fecha_corte),
  all(control_fichas$coincide),
  all(
    control_fichas$fecha_corte ==
      first(actualidad$fecha_corte)
  ),
  all(
    goles_bdfutbol$fecha_corte ==
      first(actualidad$fecha_corte)
  )
)

partidos_con_ficha <- actualidad |>
  filter(
    !is.na(url_partido),
    nzchar(trimws(url_partido))
  )

stopifnot(
  all(
    partidos_con_ficha$url_partido %in%
      control_fichas$url_partido
  )
)

goles_fichas <- goles_bdfutbol |>
  inner_join(
    partidos_con_ficha |>
      select(
        url_partido, equipo,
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
  print(
    control_clubes |> filter(!coincide),
    n = Inf,
    width = Inf
  )
  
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
  "data/manual",
  recursive = TRUE,
  showWarnings = FALSE
)

dir.create(
  "data/analysis",
  recursive = TRUE,
  showWarnings = FALSE
)

write_csv(
  complemento,
  "data/manual/goles_actualidad_complementarios.csv"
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

control_clubes |>
  summarise(
    partidos = n(),
    marcadores_correctos = sum(coincide)
  ) |>
  print()

print(
  top_goleadores_actualidad,
  n = Inf,
  width = Inf
)
