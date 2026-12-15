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

temporadas <- read_csv(
  "data/raw/temporadas_partidos.csv",
  col_types = cols(.default = col_character())
)

partidos <- partidos_raw |>
  rename(fecha_original = fecha) |>
  mutate(
    fecha = as.Date(fecha_original, format = "%d/%m/%Y"),
    .after = fecha_original
  ) |>
  mutate(
    competicion_normalizada = case_when(
      competicion %in% c(
        "Copa del Generalísimo",
        "Copa del Rey"
      ) ~ "Copa del Rey",
      .default = competicion
    ),
    .after = competicion
  ) |>
  left_join(
    temporadas |> select(url_partido, temporada),
    by = "url_partido",
    relationship = "one-to-one"
  ) |>
  relocate(temporada, .after = fecha) |>
  mutate(
    id_partido = stringr::str_extract(
      url_partido,
      "(?<=id=)[0-9]+"
    ),
    .before = 1
  ) |>
  arrange(fecha, id_partido)

stopifnot(
  nrow(partidos) == nrow(partidos_raw),
  !anyNA(partidos$fecha),
  !anyNA(partidos$temporada),
  !anyNA(partidos$id_partido),
  !anyDuplicated(partidos$id_partido)
)

dir.create(
  "data/clean",
  recursive = TRUE,
  showWarnings = FALSE
)

write_csv(partidos, "data/clean/partidos.csv")