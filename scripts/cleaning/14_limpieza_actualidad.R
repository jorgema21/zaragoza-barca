library(readr)
library(dplyr)

source("scripts/config/report.R")

fecha_corte <- report_config$cutoff_date

stopifnot(
  inherits(fecha_corte, "Date"),
  length(fecha_corte) == 1L,
  !is.na(fecha_corte),
  fecha_corte < report_config$next_meeting
)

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
  !anyNA(actualidad$temporada),
  !anyNA(actualidad$competicion),
  !anyNA(actualidad$equipo),
  !anyNA(actualidad$local),
  !anyNA(actualidad$visitante),
  all(actualidad$temporada == report_config$season),
  all(actualidad$local != actualidad$visitante),
  !any(
    xor(
      is.na(actualidad$goles_local),
      is.na(actualidad$goles_visitante)
    )
  ),
  all(
    actualidad$equipo == actualidad$local |
      actualidad$equipo == actualidad$visitante
  )
)

clave_liga <- c(
  "temporada",
  "competicion",
  "equipo",
  "local",
  "visitante"
)

liga_bdfutbol <- actualidad |>
  filter(
    competicion == "Liga",
    origen == "BDFutbol"
  )

liga_complementaria <- actualidad |>
  filter(
    competicion == "Liga",
    origen == "Complemento"
  )

stopifnot(
  anyDuplicated(
    liga_bdfutbol |> select(all_of(clave_liga))
  ) == 0L,
  anyDuplicated(
    liga_complementaria |> select(all_of(clave_liga))
  ) == 0L
)

control_liga <- liga_bdfutbol |>
  inner_join(
    liga_complementaria,
    by = clave_liga,
    suffix = c("_bdfutbol", "_complemento"),
    relationship = "one-to-one"
  )

discrepancias_liga <- control_liga |>
  filter(
    !is.na(goles_local_bdfutbol),
    fecha_bdfutbol != fecha_complemento |
      goles_local_bdfutbol != goles_local_complemento |
      goles_visitante_bdfutbol != goles_visitante_complemento
  )

if (nrow(discrepancias_liga) > 0L) {
  stop("Conflicting league match records.")
}

partidos_sustituidos <- control_liga |>
  filter(
    is.na(goles_local_bdfutbol),
    !is.na(goles_local_complemento)
  ) |>
  select(
    all_of(clave_liga),
    fecha_bdfutbol,
    fecha_complemento
  )

actualidad <- actualidad |>
  anti_join(
    partidos_sustituidos |>
      transmute(
        temporada,
        competicion,
        equipo,
        local,
        visitante,
        origen = "BDFutbol"
      ),
    by = c(clave_liga, "origen")
  ) |>
  filter(fecha <= .env$fecha_corte)

partidos_pendientes <- actualidad |>
  group_by(
    temporada,
    equipo,
    competicion,
    fecha,
    local,
    visitante
  ) |>
  summarise(
    resultado_disponible = any(
      !is.na(goles_local) & !is.na(goles_visitante)
    ),
    .groups = "drop"
  ) |>
  filter(!resultado_disponible)

if (nrow(partidos_pendientes) > 0L) {
  stop(
    "Missing results for ",
    nrow(partidos_pendientes),
    " matches before the reporting cutoff."
  )
}

actualidad <- actualidad |>
  filter(
    !is.na(goles_local),
    !is.na(goles_visitante)
  )

duplicados_actualidad <- actualidad |>
  group_by(
    temporada,
    equipo,
    competicion,
    fecha,
    local,
    visitante
  ) |>
  summarise(
    registros = n(),
    marcadores_distintos = n_distinct(
      goles_local,
      goles_visitante
    ),
    .groups = "drop"
  ) |>
  filter(registros > 1L)

stopifnot(
  all(duplicados_actualidad$marcadores_distintos == 1L)
)

actualidad <- actualidad |>
  arrange(origen != "BDFutbol") |>
  distinct(
    temporada,
    equipo,
    competicion,
    fecha,
    local,
    visitante,
    .keep_all = TRUE
  ) |>
  mutate(
    competicion_normalizada = case_when(
      competicion == "Liga" & equipo == "Barcelona" ~
        "Primera División",
      competicion == "Liga" & equipo == "Zaragoza" ~
        "Primera Federación",
      .default = competicion
    ),
    es_local = equipo == local,
    rival = if_else(es_local, visitante, local),
    goles_favor = if_else(
      es_local,
      goles_local,
      goles_visitante
    ),
    goles_contra = if_else(
      es_local,
      goles_visitante,
      goles_local
    ),
    resultado = case_when(
      goles_favor > goles_contra ~ "Victoria",
      goles_favor == goles_contra ~ "Empate",
      goles_favor < goles_contra ~ "Derrota"
    )
  ) |>
  arrange(equipo, fecha)

stopifnot(
  !anyNA(actualidad$resultado),
  all(actualidad$goles_favor >= 0L),
  all(actualidad$goles_contra >= 0L),
  all(actualidad$fecha <= fecha_corte),
  anyDuplicated(
    actualidad |>
      select(
        temporada,
        equipo,
        competicion,
        fecha,
        local,
        visitante
      )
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
