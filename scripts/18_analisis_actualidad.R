library(readr)
library(dplyr)

actualidad <- read_csv(
  "data/clean/actualidad.csv",
  col_types = cols(
    .default = col_character(),
    fecha = col_date(),
    fecha_corte = col_date(),
    goles_favor = col_integer(),
    goles_contra = col_integer(),
    es_local = col_logical()
  )
)

stopifnot(
  !anyNA(actualidad$fecha),
  !anyNA(actualidad$fecha_corte),
  n_distinct(actualidad$fecha_corte) == 1L,
  all(actualidad$fecha <= actualidad$fecha_corte)
)

resumen_actualidad <- actualidad |>
  group_by(equipo, competicion_normalizada) |>
  summarise(
    fecha_corte = first(fecha_corte),
    partidos = n(),
    victorias = sum(resultado == "Victoria"),
    empates = sum(resultado == "Empate"),
    derrotas = sum(resultado == "Derrota"),
    goles_favor = sum(goles_favor),
    goles_contra = sum(goles_contra),
    .groups = "drop"
  ) |>
  mutate(
    goles_favor_por_partido = goles_favor / partidos,
    goles_contra_por_partido = goles_contra / partidos
  ) |>
  arrange(equipo, competicion_normalizada)

print(resumen_actualidad, n = Inf, width = Inf)

ultimos_cinco <- actualidad |>
  group_by(equipo) |>
  slice_max(
    order_by = fecha,
    n = 5,
    with_ties = FALSE
  ) |>
  ungroup() |>
  arrange(equipo, fecha)

print(
  ultimos_cinco |>
    select(
      equipo, fecha, competicion_normalizada,
      es_local, rival, goles_favor, goles_contra,
      resultado
    ),
  n = Inf,
  width = Inf
)


resumen_ultimos_cinco <- ultimos_cinco |>
  group_by(equipo) |>
  summarise(
    fecha_corte = first(fecha_corte),
    partidos = n(),
    victorias = sum(resultado == "Victoria"),
    empates = sum(resultado == "Empate"),
    derrotas = sum(resultado == "Derrota"),
    goles_favor = sum(goles_favor),
    goles_contra = sum(goles_contra),
    .groups = "drop"
  )

print(resumen_ultimos_cinco, n = Inf, width = Inf)
