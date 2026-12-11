library(readr)
library(dplyr)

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
    fecha_corte = col_date(),
    fecha_consulta = col_date()
  )
)

stopifnot(
  !anyNA(clasificaciones_actuales$fecha_corte),
  n_distinct(clasificaciones_actuales$fecha_corte) == 1L,
  all(clasificaciones_actuales$temporada == "2026-27")
)

control_grupos <- clasificaciones_actuales |>
  group_by(temporada, competicion, grupo, club_referencia) |>
  summarise(
    participantes = n(),
    equipos_unicos = n_distinct(equipo),
    puestos_validos = !anyNA(puesto) &&
      setequal(puesto, seq_len(n())),
    referencias = sum(equipo == club_referencia),
    .groups = "drop"
  )

stopifnot(
  nrow(control_grupos) == 2L,
  all(control_grupos$participantes == control_grupos$equipos_unicos),
  all(control_grupos$puestos_validos),
  all(control_grupos$referencias == 1L)
)

trayectorias_actuales <- clasificaciones_actuales |>
  group_by(temporada, competicion, grupo, club_referencia) |>
  mutate(participantes = n()) |>
  ungroup() |>
  filter(equipo == club_referencia) |>
  transmute(
    id_equipo = case_when(
      equipo == "Barcelona" ~ "1",
      equipo == "Zaragoza" ~ "39",
      .default = NA_character_
    ),
    equipo,
    temporada,
    anio_inicio = 2026L,
    categoria = competicion,
    grupo,
    posicion = puesto,
    participantes,
    partidos_jugados,
    url_clasificacion = url_fuente,
    fecha_consulta,
    fecha_corte,
    estado = "provisional"
  )

stopifnot(
  nrow(trayectorias_actuales) == 2L,
  setequal(trayectorias_actuales$id_equipo, c("1", "39")),
  !anyNA(trayectorias_actuales$posicion),
  !anyNA(trayectorias_actuales$partidos_jugados),
  all(trayectorias_actuales$posicion >= 1L),
  all(
    trayectorias_actuales$posicion <=
      trayectorias_actuales$participantes
  )
)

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

print(
  trayectorias_grafico |>
    filter(estado == "provisional") |>
    select(
      equipo, temporada, categoria, grupo,
      posicion, participantes, fecha_corte, estado
    ),
  width = Inf
)

write_csv(
  trayectorias_grafico,
  "data/clean/trayectorias_grafico.csv"
)

trayectorias_grafico |>
  count(equipo, categoria, participantes, estado) |>
  print(n = Inf, width = Inf)