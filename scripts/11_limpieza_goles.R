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

eventos_raw <- read_csv(
  "data/raw/eventos.csv",
  col_types = cols(.default = col_character())
)

alineaciones_raw <- read_csv(
  "data/raw/alineaciones.csv",
  col_types = cols(.default = col_character())
)

goles <- eventos_raw |>
  filter(codigo %in% c("G", "GP", "GPP")) |>
  rename(
    jugador_original = jugador,
    equipo_autor = equipo,
    minuto_original = minuto
  ) |>
  left_join(
    partidos |> select(id_partido, local, visitante),
    by = "id_partido",
    relationship = "many-to-one"
  )

stopifnot(
  !anyNA(goles$equipo_autor),
  !anyNA(goles$local),
  !anyNA(goles$visitante),
  all(
    goles$equipo_autor == goles$local |
      goles$equipo_autor == goles$visitante
  ),
  !anyNA(goles$minuto_original),
  all(grepl("^[0-9]+(\\+[0-9]+)?$", goles$minuto_original))
)

goles <- goles |>
  mutate(
    es_penalti = codigo == "GP",
    es_propia_puerta = codigo == "GPP",
    equipo_beneficiado = case_when(
      !es_propia_puerta ~ equipo_autor,
      equipo_autor == local ~ visitante,
      equipo_autor == visitante ~ local
    ),
    minuto_base = as.integer(sub("\\+.*$", "", minuto_original)),
    minuto_anadido = if_else(
      grepl("\\+", minuto_original),
      as.integer(sub("^[0-9]+\\+", "", minuto_original)),
      NA_integer_
    )
  )

autores_goles <- alineaciones_raw |>
  transmute(
    id_partido,
    equipo_autor = equipo,
    jugador_original = jugador,
    id_jugador
  ) |>
  semi_join(
    goles,
    by = c("id_partido", "equipo_autor", "jugador_original")
  )

goles <- goles |>
  left_join(
    autores_goles,
    by = c("id_partido", "equipo_autor", "jugador_original"),
    relationship = "many-to-one"
  ) |>
  relocate(id_jugador, .after = jugador_original)

stopifnot(
  nrow(goles) == sum(eventos_raw$codigo %in% c("G", "GP", "GPP")),
  !anyNA(goles$id_jugador),
  !anyNA(goles$equipo_beneficiado),
  !anyNA(goles$minuto_base),
  all(goles$minuto_base >= 0),
  all(is.na(goles$minuto_anadido) | goles$minuto_anadido >= 0)
)

marcadores_reconstruidos <- goles |>
  group_by(id_partido) |>
  summarise(
    reconstruidos_local = sum(equipo_beneficiado == local),
    reconstruidos_visitante = sum(equipo_beneficiado == visitante),
    .groups = "drop"
  )

control_marcadores <- partidos |>
  left_join(
    marcadores_reconstruidos,
    by = "id_partido",
    relationship = "one-to-one"
  ) |>
  mutate(
    reconstruidos_local = coalesce(reconstruidos_local, 0L),
    reconstruidos_visitante = coalesce(reconstruidos_visitante, 0L),
    coincide = goles_local == reconstruidos_local &
      goles_visitante == reconstruidos_visitante
  )

stopifnot(
  nrow(control_marcadores) == nrow(partidos),
  all(control_marcadores$coincide)
)

goles <- goles |>
  mutate(
    desempate_orden = case_when(
      id_partido == "5202" &
        minuto_original == "22" &
        equipo_beneficiado == "Barcelona" ~ 1L,
      id_partido == "5202" &
        minuto_original == "22" &
        equipo_beneficiado == "Zaragoza" ~ 2L,
      .default = 0L
    )
  ) |>
  group_by(id_partido) |>
  arrange(
    minuto_base,
    coalesce(minuto_anadido, 0L),
    desempate_orden,
    .by_group = TRUE
  ) |>
  mutate(
    orden_gol = row_number(),
    marcador_local = cumsum(equipo_beneficiado == local),
    marcador_visitante = cumsum(equipo_beneficiado == visitante)
  ) |>
  ungroup() |>
  select(-desempate_orden)

control_secuencias <- goles |>
  group_by(id_partido) |>
  slice_tail(n = 1) |>
  ungroup() |>
  left_join(
    partidos |>
      select(id_partido, goles_local, goles_visitante),
    by = "id_partido",
    relationship = "one-to-one"
  )

stopifnot(
  all(control_secuencias$marcador_local == control_secuencias$goles_local),
  all(
    control_secuencias$marcador_visitante ==
      control_secuencias$goles_visitante
  )
)

dir.create(
  "data/clean",
  recursive = TRUE,
  showWarnings = FALSE
)

write_csv(goles, "data/clean/goles.csv")