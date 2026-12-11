library(readr)
library(dplyr)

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
    es_penalti = col_logical(),
    es_propia_puerta = col_logical(),
    orden_gol = col_integer()
  )
)

ranking_goleadores <- goles |>
  filter(!es_propia_puerta) |>
  group_by(equipo_autor, id_jugador) |>
  summarise(
    nombres_fuente = paste(
      sort(unique(jugador_original)),
      collapse = " / "
    ),
    goles = n(),
    partidos_con_gol = n_distinct(id_partido),
    goles_penalti = sum(es_penalti),
    .groups = "drop"
  ) |>
  arrange(equipo_autor, desc(goles), id_jugador)

top_goleadores <- ranking_goleadores |>
  group_by(equipo_autor) |>
  slice_max(
    order_by = goles,
    n = 10,
    with_ties = TRUE
  ) |>
  ungroup() |>
  arrange(equipo_autor, desc(goles), id_jugador)

print(top_goleadores, n = Inf, width = Inf)

participaciones <- read_csv(
  "data/clean/participaciones.csv",
  col_types = cols(
    .default = col_character(),
    jugo = col_logical()
  )
)

ranking_participaciones <- participaciones |>
  filter(jugo) |>
  group_by(equipo, id_jugador) |>
  summarise(
    nombres_fuente = paste(
      sort(unique(jugador)),
      collapse = " / "
    ),
    partidos_jugados = n_distinct(id_partido),
    .groups = "drop"
  ) |>
  arrange(equipo, desc(partidos_jugados), id_jugador)

top_participaciones <- ranking_participaciones |>
  group_by(equipo) |>
  slice_max(
    order_by = partidos_jugados,
    n = 10,
    with_ties = TRUE
  ) |>
  ungroup() |>
  arrange(equipo, desc(partidos_jugados), id_jugador)

print(top_participaciones, n = Inf, width = Inf)

participantes_ambos <- participaciones |>
  filter(jugo) |>
  group_by(id_jugador) |>
  filter(n_distinct(equipo) == 2) |>
  ungroup() |>
  group_by(id_jugador, equipo) |>
  summarise(
    nombres_fuente = paste(
      sort(unique(jugador)),
      collapse = " / "
    ),
    partidos_jugados = n_distinct(id_partido),
    .groups = "drop"
  ) |>
  arrange(id_jugador, equipo)

print(participantes_ambos, n = Inf, width = Inf)


resumen_participantes_ambos <- participantes_ambos |>
  group_by(id_jugador) |>
  summarise(
    nombres_fuente = paste(
      sort(unique(nombres_fuente)),
      collapse = " / "
    ),
    partidos_barcelona = sum(
      partidos_jugados[equipo == "Barcelona"]
    ),
    partidos_zaragoza = sum(
      partidos_jugados[equipo == "Zaragoza"]
    ),
    partidos_totales = sum(partidos_jugados),
    .groups = "drop"
  ) |>
  arrange(desc(partidos_totales), id_jugador)

print(resumen_participantes_ambos, n = Inf, width = Inf)


goleadores_ambos <- ranking_goleadores |>
  group_by(id_jugador) |>
  filter(n_distinct(equipo_autor) == 2) |>
  ungroup() |>
  arrange(id_jugador, equipo_autor)

print(goleadores_ambos, n = Inf, width = Inf)


goles_con_ambos <- goles |>
  filter(!es_propia_puerta) |>
  semi_join(
    goleadores_ambos |> distinct(id_jugador),
    by = "id_jugador"
  ) |>
  left_join(
    partidos |>
      select(id_partido, fecha, competicion_normalizada),
    by = "id_partido",
    relationship = "many-to-one"
  ) |>
  arrange(id_jugador, fecha, orden_gol) |>
  select(
    id_jugador, jugador_original, equipo_autor,
    fecha, competicion_normalizada,
    local, visitante, minuto_original
  )

print(goles_con_ambos, n = Inf, width = Inf)

jugadores_para_rotular <- bind_rows(
  top_goleadores |>
    select(id_jugador, nombres_fuente),
  top_participaciones |>
    select(id_jugador, nombres_fuente),
  resumen_participantes_ambos |>
    select(id_jugador, nombres_fuente),
  tibble(
    id_jugador = "9438",
    nombres_fuente = "Ander Herrera"
  )
) |>
  distinct() |>
  arrange(nombres_fuente, id_jugador)

rotulos_jugadores <- jugadores_para_rotular |>
  mutate(
    nombre_visible = case_when(
      id_jugador == "554" ~ "David Villa",
      id_jugador == "5856" ~ "Juan Manuel Villa",
      TRUE ~ nombres_fuente
    ),
    url_jugador = paste0(
      "https://www.bdfutbol.com/es/j/j",
      id_jugador,
      ".html"
    )
  )

stopifnot(
  anyDuplicated(rotulos_jugadores$id_jugador) == 0L,
  !anyNA(rotulos_jugadores$nombre_visible),
  all(rotulos_jugadores$nombre_visible != "")
)

dir.create(
  "data/analysis",
  recursive = TRUE,
  showWarnings = FALSE
)

write_csv(
  ranking_goleadores,
  "data/analysis/ranking_goleadores.csv"
)

write_csv(
  ranking_participaciones,
  "data/analysis/ranking_participaciones.csv"
)

write_csv(
  resumen_participantes_ambos,
  "data/analysis/participantes_ambos.csv"
)

write_csv(
  goleadores_ambos,
  "data/analysis/goleadores_ambos.csv"
)

write_csv(
  rotulos_jugadores,
  "data/analysis/rotulos_jugadores.csv"
)