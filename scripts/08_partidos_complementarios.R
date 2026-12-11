library(dplyr)
library(readr)

partidos_complementarios <- tibble(
  fecha = "08/12/2026",
  competicion = "Liga de Campeones",
  local = "Barcelona",
  visitante = "Manchester City",
  goles_local = 2L,
  goles_visitante = 1L,
  equipo = "Barcelona",
  temporada = "2026-27",
  url_fuente = "https://www.mancity.com/matchday/fixtures/mens/2026/champions-league/barcelona-v-man-city-8-dec-2026",
  fecha_consulta = "2026-12-11"
)

write_csv(
  partidos_complementarios,
  "data/raw/partidos_complementarios.csv"
)