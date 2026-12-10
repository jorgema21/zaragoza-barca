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
  url_fuente = "https://www.fcbarcelona.es/es/futbol/primer-equipo/resultados",
  fecha_consulta = as.character(Sys.Date())
)

write_csv(
  partidos_complementarios,
  "data/raw/partidos_complementarios.csv"
)