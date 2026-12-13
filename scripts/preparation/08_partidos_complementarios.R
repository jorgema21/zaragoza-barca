library(dplyr)
library(readr)

source("scripts/config/report.R")

partidos_complementarios <- tribble(
  ~fecha, ~competicion, ~local, ~visitante, ~goles_local, ~goles_visitante, ~equipo, ~url_fuente, ~fecha_consulta,

  "08/12/2026",
  "Liga de Campeones",
  "Barcelona",
  "Manchester City",
  2L,
  1L,
  "Barcelona",
  "https://www.mancity.com/matchday/fixtures/mens/2026/champions-league/barcelona-v-man-city-8-dec-2026",
  "2026-12-11",

  "12/12/2026",
  "Liga",
  "Real Madrid Castilla",
  "Zaragoza",
  0L,
  2L,
  "Zaragoza",
  "https://www.realzaragoza.com/videos/resumen-real-madrid-castilla-0-2-real-zaragoza-primera-federacion-iwnnmfc2kee",
  "2026-12-13",

  "12/12/2026",
  "Liga",
  "Málaga",
  "Barcelona",
  0L,
  6L,
  "Barcelona",
  "https://www.fcbarcelona.es/es/football/first-team/results",
  "2026-12-13"
) |>
  mutate(
    temporada = report_config$season,
    fecha_consulta = as.Date(fecha_consulta)
  ) |>
  relocate(temporada, .after = equipo)

stopifnot(
  !anyNA(partidos_complementarios),
  all(partidos_complementarios$goles_local >= 0L),
  all(partidos_complementarios$goles_visitante >= 0L),
  all(
    partidos_complementarios$equipo ==
      partidos_complementarios$local |
      partidos_complementarios$equipo ==
      partidos_complementarios$visitante
  ),
  all(
    as.Date(
      partidos_complementarios$fecha,
      format = "%d/%m/%Y"
    ) <= report_config$cutoff_date
  ),
  anyDuplicated(
    partidos_complementarios |>
      select(temporada, competicion, fecha, local, visitante)
  ) == 0L
)

write_csv(
  partidos_complementarios,
  "data/raw/partidos_complementarios.csv"
)
