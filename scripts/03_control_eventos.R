library(dplyr)
library(readr)

partidos <- read_csv(
  "data/raw/partidos.csv",
  show_col_types = FALSE
)

eventos_raw <- read_csv(
  "data/raw/eventos.csv",
  col_types = cols(.default = col_character())
)

goles_comprobacion <- eventos_raw |>
  filter(codigo %in% c("G", "GP", "GPP")) |>
  left_join(
    partidos |>
      select(url_partido, local, visitante),
    by = "url_partido"
  ) |>
  mutate(
    equipo_beneficiado = case_when(
      codigo != "GPP" ~ equipo,
      equipo == local ~ visitante,
      equipo == visitante ~ local,
      TRUE ~ NA_character_
    )
  )

stopifnot(
  !anyNA(goles_comprobacion$equipo_beneficiado)
)

marcadores_extraidos <- goles_comprobacion |>
  group_by(url_partido) |>
  summarise(
    extraidos_local = sum(equipo_beneficiado == local),
    extraidos_visitante = sum(equipo_beneficiado == visitante),
    .groups = "drop"
  )

control_goles <- partidos |>
  left_join(marcadores_extraidos, by = "url_partido") |>
  mutate(
    extraidos_local = coalesce(extraidos_local, 0L),
    extraidos_visitante = coalesce(extraidos_visitante, 0L),
    coincide = goles_local == extraidos_local &
      goles_visitante == extraidos_visitante
  )

control_goles |>
  count(coincide) |>
  print()

discrepancias <- control_goles |>
  filter(is.na(coincide) | !coincide) |>
  select(
    fecha,
    local,
    visitante,
    goles_local,
    goles_visitante,
    extraidos_local,
    extraidos_visitante
  )

if (nrow(discrepancias) > 0) {
  print(discrepancias, n = Inf)
}

stopifnot(
  nrow(control_goles) == 144,
  all(control_goles$coincide)
)

message("Control superado: los 144 marcadores coinciden.")



alineaciones_raw <- read_csv(
  "data/raw/alineaciones.csv",
  col_types = cols(.default = col_character())
)

entrenadores_raw <- read_csv(
  "data/raw/entrenadores.csv",
  col_types = cols(.default = col_character())
)

equipos_esperados <- bind_rows(
  partidos |>
    transmute(url_partido, equipo = local),
  partidos |>
    transmute(url_partido, equipo = visitante)
)

control_alineaciones <- equipos_esperados |>
  left_join(
    alineaciones_raw |>
      filter(rol == "titular") |>
      count(url_partido, equipo),
    by = c("url_partido", "equipo")
  )

control_entrenadores <- equipos_esperados |>
  left_join(
    entrenadores_raw |>
      count(url_partido, equipo),
    by = c("url_partido", "equipo")
  )

stopifnot(
  !anyNA(alineaciones_raw$id_jugador),
  !anyNA(entrenadores_raw$id_entrenador),
  nrow(alineaciones_raw) ==
    n_distinct(
      alineaciones_raw$id_partido,
      alineaciones_raw$equipo,
      alineaciones_raw$id_jugador
    ),
  nrow(control_alineaciones) == 288,
  all(control_alineaciones$n == 11),
  nrow(entrenadores_raw) == 288,
  nrow(control_entrenadores) == 288,
  all(control_entrenadores$n == 1)
)

message("Control superado: alineaciones y entrenadores de los 144 partidos.")