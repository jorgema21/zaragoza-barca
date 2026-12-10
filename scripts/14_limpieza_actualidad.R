library(readr)
library(dplyr)

fecha_corte <- as.Date("2026-12-10")

tipos <- cols(
  .default = col_character(),
  goles_local = col_integer(),
  goles_visitante = col_integer()
)

calendario_raw <- read_csv(
  "data/raw/temporada_actual.csv",
  col_types = tipos
)

complementarios_raw <- read_csv(
  "data/raw/partidos_complementarios.csv",
  col_types = tipos
)

actualidad <- bind_rows(
  calendario_raw |> mutate(origen = "BDFutbol"),
  complementarios_raw |> mutate(origen = "Complemento")
) |>
  rename(fecha_original = fecha) |>
  mutate(
    fecha = as.Date(fecha_original, format = "%d/%m/%Y"),
    fecha_corte = .env$fecha_corte
  )

stopifnot(
  !anyNA(actualidad$fecha),
  !any(
    xor(
      is.na(actualidad$goles_local),
      is.na(actualidad$goles_visitante)
    )
  ),
  !anyNA(actualidad$equipo),
  !anyNA(actualidad$local),
  !anyNA(actualidad$visitante),
  all(
    actualidad$equipo == actualidad$local |
      actualidad$equipo == actualidad$visitante
  )
)

actualidad <- actualidad |>
  filter(
    fecha <= .env$fecha_corte,
    !is.na(goles_local),
    !is.na(goles_visitante)
  ) |>
  arrange(equipo, fecha)

actualidad |>
  count(equipo, origen) |>
  print()

duplicados_actualidad <- actualidad |>
  group_by(equipo, fecha, local, visitante) |>
  summarise(
    registros = n(),
    marcadores_distintos = n_distinct(
      goles_local,
      goles_visitante
    ),
    .groups = "drop"
  ) |>
  filter(registros > 1)

print(duplicados_actualidad, n = 10)

stopifnot(
  all(duplicados_actualidad$marcadores_distintos == 1L)
)

actualidad <- actualidad |>
  arrange(origen != "BDFutbol") |>
  distinct(equipo, fecha, local, visitante, .keep_all = TRUE) |>
  mutate(
    competicion_normalizada = case_when(
      competicion == "Liga" & equipo == "Barcelona" ~ "Primera División",
      competicion == "Liga" & equipo == "Zaragoza" ~ "Primera Federación",
      .default = competicion
    ),
    es_local = equipo == local,
    rival = if_else(es_local, visitante, local),
    goles_favor = if_else(es_local, goles_local, goles_visitante),
    goles_contra = if_else(es_local, goles_visitante, goles_local)
  ) |>
  arrange(equipo, fecha)

actualidad |>
  group_by(equipo) |>
  summarise(
    partidos = n(),
    goles_favor = sum(goles_favor),
    goles_contra = sum(goles_contra),
    ultimo_partido = max(fecha),
    .groups = "drop"
  ) |>
  print()

actualidad <- actualidad |>
  mutate(
    resultado = case_when(
      goles_favor > goles_contra ~ "Victoria",
      goles_favor == goles_contra ~ "Empate",
      goles_favor < goles_contra ~ "Derrota"
    )
  )

stopifnot(
  !anyNA(actualidad$resultado),
  all(actualidad$goles_favor >= 0L),
  all(actualidad$goles_contra >= 0L),
  all(actualidad$fecha <= fecha_corte),
  anyDuplicated(
    actualidad |> select(equipo, fecha, local, visitante)
  ) == 0L
)

dir.create(
  "data/clean",
  recursive = TRUE,
  showWarnings = FALSE
)

write_csv(
  actualidad,
  "data/clean/actualidad.csv"
)

actualidad |>
  count(equipo, resultado) |>
  print()