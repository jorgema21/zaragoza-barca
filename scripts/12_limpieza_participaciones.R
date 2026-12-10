library(readr)
library(dplyr)

alineaciones_raw <- read_csv(
  "data/raw/alineaciones.csv",
  col_types = cols(.default = col_character())
)

eventos_raw <- read_csv(
  "data/raw/eventos.csv",
  col_types = cols(.default = col_character())
)

entradas <- eventos_raw |>
  filter(codigo == "Entra") |>
  distinct(id_partido, equipo, jugador) |>
  mutate(entro = TRUE)

suplentes <- alineaciones_raw |>
  filter(rol == "suplente")

stopifnot(
  anyDuplicated(
    suplentes |> select(id_partido, equipo, jugador)
  ) == 0L,
  nrow(
    anti_join(
      entradas,
      suplentes,
      by = c("id_partido", "equipo", "jugador")
    )
  ) == 0L
)

participaciones <- bind_rows(
  alineaciones_raw |>
    filter(rol == "titular") |>
    mutate(tipo_participacion = "Titular"),
  suplentes |>
    left_join(
      entradas,
      by = c("id_partido", "equipo", "jugador"),
      relationship = "one-to-one"
    ) |>
    mutate(
      tipo_participacion = if_else(
        coalesce(entro, FALSE),
        "Suplente utilizado",
        "Suplente sin jugar"
      )
    ) |>
    select(-entro)
) |>
  mutate(jugo = tipo_participacion != "Suplente sin jugar")

stopifnot(
  nrow(participaciones) == nrow(alineaciones_raw),
  !anyNA(participaciones$id_jugador),
  anyDuplicated(
    participaciones |> select(id_partido, equipo, id_jugador)
  ) == 0L
)

participaciones |>
  count(tipo_participacion, jugo) |>
  print()

partidos <- read_csv(
  "data/clean/partidos.csv",
  col_types = cols(.default = col_character())
)

equipos_esperados <- bind_rows(
  partidos |> transmute(id_partido, equipo = local),
  partidos |> transmute(id_partido, equipo = visitante)
)

stopifnot(
  nrow(
    anti_join(
      participaciones,
      equipos_esperados,
      by = c("id_partido", "equipo")
    )
  ) == 0L
)

control_titulares <- equipos_esperados |>
  left_join(
    participaciones |>
      filter(tipo_participacion == "Titular") |>
      count(id_partido, equipo),
    by = c("id_partido", "equipo"),
    relationship = "one-to-one"
  )

stopifnot(
  !anyNA(control_titulares$n),
  all(control_titulares$n == 11L)
)

dir.create(
  "data/clean",
  recursive = TRUE,
  showWarnings = FALSE
)

write_csv(
  participaciones,
  "data/clean/participaciones.csv"
)