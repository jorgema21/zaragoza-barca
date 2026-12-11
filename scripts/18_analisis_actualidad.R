library(readr)
library(dplyr)

actualidad <- read_csv(
  "data/clean/actualidad.csv",
  col_types = cols(
    .default = col_character(),
    fecha = col_date(),
    fecha_corte = col_date(),
    goles_favor = col_integer(),
    goles_contra = col_integer(),
    es_local = col_logical()
  )
)

stopifnot(
  !anyNA(actualidad$fecha),
  !anyNA(actualidad$fecha_corte),
  n_distinct(actualidad$fecha_corte) == 1L,
  all(actualidad$fecha <= actualidad$fecha_corte)
)

resumen_actualidad <- actualidad |>
  group_by(equipo, competicion_normalizada) |>
  summarise(
    fecha_corte = first(fecha_corte),
    partidos = n(),
    victorias = sum(resultado == "Victoria"),
    empates = sum(resultado == "Empate"),
    derrotas = sum(resultado == "Derrota"),
    goles_favor = sum(goles_favor),
    goles_contra = sum(goles_contra),
    .groups = "drop"
  ) |>
  mutate(
    goles_favor_por_partido = goles_favor / partidos,
    goles_contra_por_partido = goles_contra / partidos
  ) |>
  arrange(equipo, competicion_normalizada)

print(resumen_actualidad, n = Inf, width = Inf)

ultimos_cinco <- actualidad |>
  group_by(equipo) |>
  slice_max(
    order_by = fecha,
    n = 5,
    with_ties = FALSE
  ) |>
  ungroup() |>
  arrange(equipo, fecha)

print(
  ultimos_cinco |>
    select(
      equipo, fecha, competicion_normalizada,
      es_local, rival, goles_favor, goles_contra,
      resultado
    ),
  n = Inf,
  width = Inf
)


resumen_ultimos_cinco <- ultimos_cinco |>
  group_by(equipo) |>
  summarise(
    fecha_corte = first(fecha_corte),
    partidos = n(),
    victorias = sum(resultado == "Victoria"),
    empates = sum(resultado == "Empate"),
    derrotas = sum(resultado == "Derrota"),
    goles_favor = sum(goles_favor),
    goles_contra = sum(goles_contra),
    .groups = "drop"
  )

print(resumen_ultimos_cinco, n = Inf, width = Inf)

clasificaciones <- read_csv(
  "data/raw/clasificaciones_actuales.csv",
  col_types = cols(
    .default = col_character(),
    puesto = col_integer(),
    puntos = col_integer(),
    partidos_jugados = col_integer(),
    victorias = col_integer(),
    empates = col_integer(),
    derrotas = col_integer(),
    goles_favor = col_integer(),
    goles_contra = col_integer(),
    fecha_corte = col_date(),
    fecha_consulta = col_date()
  )
)

stopifnot(
  !anyNA(clasificaciones$fecha_corte),
  n_distinct(clasificaciones$fecha_corte) == 1L,
  all(
    clasificaciones$fecha_corte ==
      first(actualidad$fecha_corte)
  )
)

control_ligas <- clasificaciones |>
  filter(equipo == club_referencia) |>
  left_join(
    resumen_actualidad |>
      rename(competicion = competicion_normalizada),
    by = c("equipo", "competicion", "fecha_corte"),
    suffix = c("_tabla", "_resultados"),
    relationship = "one-to-one"
  )

stopifnot(
  nrow(control_ligas) == 2L,
  !anyNA(control_ligas$partidos),
  all(control_ligas$partidos_jugados == control_ligas$partidos),
  all(
    control_ligas$victorias_tabla ==
      control_ligas$victorias_resultados
  ),
  all(
    control_ligas$empates_tabla ==
      control_ligas$empates_resultados
  ),
  all(
    control_ligas$derrotas_tabla ==
      control_ligas$derrotas_resultados
  ),
  all(
    control_ligas$goles_favor_tabla ==
      control_ligas$goles_favor_resultados
  ),
  all(
    control_ligas$goles_contra_tabla ==
      control_ligas$goles_contra_resultados
  )
)

comparacion_goleadora <- clasificaciones |>
  group_by(competicion, grupo, fecha_corte, club_referencia) |>
  mutate(
    media_competicion = sum(goles_favor) / sum(partidos_jugados)
  ) |>
  filter(equipo == club_referencia) |>
  ungroup() |>
  transmute(
    equipo,
    competicion,
    grupo,
    fecha_corte,
    partidos_jugados,
    goles_favor,
    media_club = goles_favor / partidos_jugados,
    media_competicion,
    diferencia_porcentual = 100 * (
      media_club / media_competicion - 1
    )
  )

print(comparacion_goleadora, n = Inf, width = Inf)

dir.create(
  "data/analysis",
  recursive = TRUE,
  showWarnings = FALSE
)

tablas_exportar <- list(
  resumen_actualidad = resumen_actualidad,
  ultimos_cinco = ultimos_cinco,
  resumen_ultimos_cinco = resumen_ultimos_cinco,
  comparacion_goleadora = comparacion_goleadora
)

for (nombre in names(tablas_exportar)) {
  write_csv(
    tablas_exportar[[nombre]],
    file.path(
      "data/analysis",
      paste0(nombre, ".csv")
    )
  )
}

tibble(
  tabla = names(tablas_exportar),
  filas = vapply(
    tablas_exportar,
    nrow,
    integer(1)
  )
) |>
  print(n = Inf)