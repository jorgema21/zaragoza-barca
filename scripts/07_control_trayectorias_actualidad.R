library(dplyr)
library(stringr)
library(readr)

trayectorias <- read_csv(
  "data/raw/trayectorias.csv",
  col_types = cols(.default = col_character())
)

temporada_actual <- read_csv(
  "data/raw/temporada_actual.csv",
  col_types = cols(.default = col_character())
)

control_trayectorias <- trayectorias |>
  filter(
    as.integer(str_sub(Temporada, 1, 4)) >= 2012
  ) |>
  group_by(equipo) |>
  summarise(
    filas = n(),
    temporadas = n_distinct(Temporada),
    categorias_vacias = sum(is.na(Liga) | Liga == ""),
    posiciones_vacias = sum(is.na(Pos) | Pos == ""),
    .groups = "drop"
  )

control_calendarios <- temporada_actual |>
  group_by(equipo) |>
  summarise(
    partidos = n(),
    fechas_invalidas = sum(
      is.na(as.Date(fecha, format = "%d/%m/%Y"))
    ),
    resultados_incompletos = sum(
      xor(is.na(goles_local), is.na(goles_visitante))
    ),
    equipos_incorrectos = sum(
      is.na(local) | is.na(visitante) |
        (local != equipo & visitante != equipo)
    ),
    .groups = "drop"
  )

stopifnot(
  setequal(control_trayectorias$equipo, c("Barcelona", "Zaragoza")),
  all(control_trayectorias$filas == 15),
  all(control_trayectorias$temporadas == 15),
  all(control_trayectorias$categorias_vacias == 0),
  all(control_trayectorias$posiciones_vacias == 0),
  setequal(control_calendarios$equipo, c("Barcelona", "Zaragoza")),
  all(control_calendarios$partidos > 0),
  all(control_calendarios$fechas_invalidas == 0),
  all(control_calendarios$resultados_incompletos == 0),
  all(control_calendarios$equipos_incorrectos == 0)
)

message("Control superado: trayectorias y calendarios actuales.")