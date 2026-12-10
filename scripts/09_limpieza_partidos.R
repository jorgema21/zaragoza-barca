library(readr)
library(dplyr)

partidos_raw <- read_csv(
  "data/raw/partidos.csv",
  col_types = cols(
    .default = col_character(),
    goles_local = col_integer(),
    goles_visitante = col_integer()
  )
)

partidos <- partidos_raw |>
  rename(fecha_original = fecha) |>
  mutate(
    fecha = as.Date(fecha_original, format = "%d/%m/%Y"),
    .after = fecha_original
  )

stopifnot(
  nrow(partidos) == nrow(partidos_raw),
  !anyNA(partidos$fecha)
)

partidos |>
  select(fecha_original, fecha) |>
  slice_head(n = 6) |>
  print()

print(range(partidos$fecha))

partidos <- partidos |>
  mutate(
    competicion_normalizada = case_when(
      competicion %in% c("Copa del Generalísimo", "Copa del Rey") ~ "Copa del Rey",
      .default = competicion
    ),
    .after = competicion
  )

partidos |>
  count(competicion, competicion_normalizada, name = "partidos") |>
  print()

temporadas <- read_csv(
  "data/raw/temporadas_partidos.csv",
  col_types = cols(.default = col_character())
)

partidos <- partidos |>
  left_join(
    temporadas |> select(url_partido, temporada),
    by = "url_partido",
    relationship = "one-to-one"
  ) |>
  relocate(temporada, .after = fecha)

stopifnot(
  nrow(partidos) == nrow(partidos_raw),
  !anyNA(partidos$temporada)
)

partidos |>
  filter(competicion == "Copa de Ferias") |>
  select(fecha, temporada, competicion) |>
  print()

partidos <- partidos |>
  mutate(
    id_partido = stringr::str_extract(
      url_partido,
      "(?<=id=)[0-9]+"
    ),
    .before = 1
  )

stopifnot(
  !anyNA(partidos$id_partido),
  !anyDuplicated(partidos$id_partido)
)

partidos |>
  select(id_partido, fecha, temporada, local, visitante) |>
  slice_head(n = 6) |>
  print(width = Inf)

partidos <- partidos |>
  arrange(fecha, id_partido)

dir.create(
  "data/clean",
  recursive = TRUE,
  showWarnings = FALSE
)

write_csv(partidos, "data/clean/partidos.csv")

cat("Tabla limpia guardada:", nrow(partidos), "partidos\n")