library(readr)
library(dplyr)

source("scripts/config/report.R")

trayectorias <- read_csv(
  "data/clean/trayectorias.csv",
  col_types = cols(
    .default = col_character(),
    anio_inicio = col_integer(),
    posicion = col_integer()
  )
)

participantes <- read_csv(
  "data/raw/participantes_trayectorias.csv",
  col_types = cols(
    .default = col_character(),
    posicion = col_integer(),
    participantes = col_integer(),
    partidos_jugados = col_integer(),
    fecha_consulta = col_date()
  )
)

stopifnot(
  nrow(trayectorias) == 28L,
  nrow(participantes) == 28L,
  anyDuplicated(
    participantes |> select(id_equipo, temporada)
  ) == 0L
)

trayectorias_grafico <- trayectorias |>
  left_join(
    participantes |>
      select(
        id_equipo,
        temporada,
        posicion_clasificacion = posicion,
        participantes,
        partidos_jugados,
        url_clasificacion,
        fecha_consulta
      ),
    by = c("id_equipo", "temporada"),
    relationship = "one-to-one"
  )

stopifnot(
  !anyNA(trayectorias_grafico),
  all(
    trayectorias_grafico$posicion ==
      trayectorias_grafico$posicion_clasificacion
  ),
  all(
    trayectorias_grafico$posicion >= 1L &
      trayectorias_grafico$posicion <=
      trayectorias_grafico$participantes
  )
)

trayectorias_grafico <- trayectorias_grafico |>
  select(-posicion_clasificacion) |>
  mutate(estado = "final")

clasificaciones_actuales <- read_csv(
  "data/raw/clasificaciones_actuales.csv",
  col_types = cols(
    .default = col_character(),
    puesto = col_integer(),
    partidos_jugados = col_integer(),
    fecha_consulta = col_date()
  )
)

stopifnot(
  nrow(clasificaciones_actuales) == 82L,
  !anyNA(clasificaciones_actuales$id_equipo),
  !anyNA(clasificaciones_actuales$fecha_consulta),
  n_distinct(clasificaciones_actuales$id_equipo) == 82L,
  n_distinct(clasificaciones_actuales$fecha_consulta) == 1L,
  all(clasificaciones_actuales$temporada == report_config$season)
)

control_grupos <- clasificaciones_actuales |>
  group_by(temporada, competicion, grupo) |>
  summarise(
    participantes = n(),
    equipos_unicos = n_distinct(id_equipo),
    puestos_validos = !anyNA(puesto) &&
      setequal(puesto, seq_len(n())),
    .groups = "drop"
  )

stopifnot(
  nrow(control_grupos) == 4L,
  all(control_grupos$participantes == control_grupos$equipos_unicos),
  all(control_grupos$puestos_validos),
  identical(
    sort(control_grupos$participantes),
    c(20L, 20L, 20L, 22L)
  )
)

trayectorias_actuales <- clasificaciones_actuales |>
  group_by(temporada, competicion, grupo) |>
  mutate(participantes = n()) |>
  ungroup() |>
  filter(id_equipo %in% unname(report_config$clubs)) |>
  transmute(
    id_equipo,
    equipo,
    temporada,
    anio_inicio = as.integer(substr(temporada, 1, 4)),
    categoria = competicion,
    grupo,
    posicion = puesto,
    participantes,
    partidos_jugados,
    url_clasificacion = url_fuente,
    fecha_consulta,
    fecha_corte = report_config$cutoff_date,
    estado = "provisional"
  )

stopifnot(
  nrow(trayectorias_actuales) == 2L,
  setequal(
    trayectorias_actuales$id_equipo,
    unname(report_config$clubs)
  ),
  !anyNA(trayectorias_actuales$posicion),
  !anyNA(trayectorias_actuales$partidos_jugados),
  all(trayectorias_actuales$partidos_jugados > 0L),
  all(trayectorias_actuales$posicion >= 1L),
  all(
    trayectorias_actuales$posicion <=
      trayectorias_actuales$participantes
  ),
  all(trayectorias_actuales$participantes == 20L)
)

control_barcelona <- trayectorias_actuales |>
  filter(id_equipo == report_config$clubs[["barcelona"]])

control_zaragoza <- trayectorias_actuales |>
  filter(id_equipo == report_config$clubs[["zaragoza"]])

stopifnot(
  nrow(control_barcelona) == 1L,
  control_barcelona$categoria == "Primera División",
  is.na(control_barcelona$grupo),
  nrow(control_zaragoza) == 1L,
  control_zaragoza$categoria == "Primera Federación",
  control_zaragoza$grupo == "2"
)
actualidad <- read_csv(
  "data/clean/actualidad.csv",
  col_types = cols(
    .default = col_character(),
    fecha = col_date(),
    fecha_corte = col_date(),
    goles_favor = col_integer(),
    goles_contra = col_integer()
  )
)

stopifnot(
  !anyNA(actualidad$fecha_corte),
  all(actualidad$fecha_corte == report_config$cutoff_date),
  all(actualidad$temporada == report_config$season)
)

control_partidos <- actualidad |>
  filter(competicion == "Liga") |>
  group_by(equipo) |>
  summarise(
    partidos_calculados = n(),
    .groups = "drop"
  ) |>
  inner_join(
    trayectorias_actuales |>
      select(
        equipo,
        partidos_clasificacion = partidos_jugados
      ),
    by = "equipo",
    relationship = "one-to-one"
  )

stopifnot(
  nrow(control_partidos) == length(report_config$clubs)
)

if (any(
  control_partidos$partidos_calculados !=
  control_partidos$partidos_clasificacion
)) {
  stop(
    "Standings and match results are not synchronized."
  )
}

if (any(
  trayectorias_actuales$fecha_consulta <
  report_config$cutoff_date
)) {
  stop(
    "Standings were downloaded before the reporting cutoff."
  )
}
trayectorias_grafico <- bind_rows(
  trayectorias_grafico,
  trayectorias_actuales
) |>
  arrange(id_equipo, anio_inicio)

stopifnot(
  nrow(trayectorias_grafico) == 30L,
  anyDuplicated(
    trayectorias_grafico |> select(id_equipo, temporada)
  ) == 0L,
  sum(trayectorias_grafico$estado == "final") == 28L,
  sum(trayectorias_grafico$estado == "provisional") == 2L
)

write_csv(
  trayectorias_grafico,
  "data/clean/trayectorias_grafico.csv"
)
