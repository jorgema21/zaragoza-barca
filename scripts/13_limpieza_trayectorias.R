library(readr)
library(dplyr)

trayectorias_raw <- read_csv(
  "data/raw/trayectorias.csv",
  col_types = cols(.default = col_character())
)

trayectorias <- trayectorias_raw |>
  transmute(
    id_equipo,
    equipo,
    temporada = Temporada,
    anio_inicio = as.integer(substr(Temporada, 1, 4)),
    categoria_original = Liga,
    posicion_original = Pos,
    url_fuente
  ) |>
  filter(between(anio_inicio, 2012L, 2025L)) |>
  mutate(
    categoria = case_when(
      categoria_original == "1ª" ~ "Primera División",
      categoria_original == "2ª" ~ "Segunda División",
      .default = NA_character_
    ),
    posicion = as.integer(posicion_original)
  ) |>
  arrange(id_equipo, anio_inicio)

stopifnot(
  setequal(trayectorias$id_equipo, c("1", "39")),
  nrow(trayectorias) == 28L,
  anyDuplicated(
    trayectorias |> select(id_equipo, temporada)
  ) == 0L,
  !anyNA(trayectorias$categoria),
  !anyNA(trayectorias$posicion),
  all(trayectorias$posicion >= 1L)
)

trayectorias |>
  group_by(equipo) |>
  summarise(
    temporadas = n(),
    primera = min(temporada),
    ultima = max(temporada),
    .groups = "drop"
  ) |>
  print()

control_temporadas <- trayectorias |>
  group_by(id_equipo) |>
  summarise(
    periodo_completo = setequal(anio_inicio, 2012:2025),
    .groups = "drop"
  )

stopifnot(all(control_temporadas$periodo_completo))

dir.create(
  "data/clean",
  recursive = TRUE,
  showWarnings = FALSE
)

write_csv(
  trayectorias,
  "data/clean/trayectorias.csv"
)