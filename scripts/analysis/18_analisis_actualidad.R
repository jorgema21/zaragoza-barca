library(readr)
library(dplyr)

source("scripts/config/report.R")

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
  nrow(actualidad) > 0L,
  !anyNA(actualidad$fecha),
  !anyNA(actualidad$fecha_corte),
  !anyNA(actualidad$goles_favor),
  !anyNA(actualidad$goles_contra),
  all(actualidad$temporada == report_config$season),
  all(actualidad$fecha_corte == report_config$cutoff_date),
  all(actualidad$fecha <= actualidad$fecha_corte),
  all(actualidad$resultado %in% c(
    "Victoria", "Empate", "Derrota"
  ))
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

resumen_global_actualidad <- resumen_actualidad |>
  group_by(equipo) |>
  summarise(
    fecha_corte = first(fecha_corte),
    partidos = sum(partidos),
    victorias = sum(victorias),
    empates = sum(empates),
    derrotas = sum(derrotas),
    goles_favor = sum(goles_favor),
    goles_contra = sum(goles_contra),
    .groups = "drop"
  ) |>
  mutate(
    diferencia_goles = goles_favor - goles_contra,
    porcentaje_victorias = 100 * victorias / partidos,
    goles_favor_por_partido = goles_favor / partidos,
    goles_contra_por_partido = goles_contra / partidos
  )

stopifnot(
  nrow(resumen_global_actualidad) == 2L,
  all(
    resumen_global_actualidad$partidos ==
      resumen_global_actualidad$victorias +
      resumen_global_actualidad$empates +
      resumen_global_actualidad$derrotas
  )
)

ultimos_cinco <- actualidad |>
  group_by(equipo) |>
  slice_max(
    order_by = fecha,
    n = 5,
    with_ties = FALSE
  ) |>
  ungroup() |>
  arrange(equipo, fecha)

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

stopifnot(
  nrow(ultimos_cinco) == 10L,
  all(resumen_ultimos_cinco$partidos == 5L)
)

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
    fecha_consulta = col_date()
  )
)

stopifnot(
  nrow(clasificaciones) == 82L,
  n_distinct(clasificaciones$id_equipo) == 82L,
  !anyNA(clasificaciones$id_equipo),
  !anyNA(clasificaciones$fecha_consulta),
  n_distinct(clasificaciones$fecha_consulta) == 1L,
  all(clasificaciones$temporada == report_config$season),
  all(clasificaciones$partidos_jugados > 0L),
  all(clasificaciones$goles_favor >= 0L),
  all(clasificaciones$goles_contra >= 0L),
  !anyNA(clasificaciones$puntos),
  !anyNA(clasificaciones$victorias),
  !anyNA(clasificaciones$empates),
  !anyNA(clasificaciones$derrotas)
)

control_ligas <- clasificaciones |>
  filter(id_equipo %in% unname(report_config$clubs)) |>
  left_join(
    resumen_actualidad |>
      rename(competicion = competicion_normalizada) |>
      mutate(
        puntos_calculados = victorias * 3L + empates
      ),
    by = c("equipo", "competicion"),
    suffix = c("_tabla", "_resultados"),
    relationship = "one-to-one"
  )

stopifnot(
  nrow(control_ligas) == length(report_config$clubs),
  !anyNA(control_ligas$partidos)
)

discrepancias_ligas <- control_ligas |>
  filter(
    partidos_jugados != partidos |
      puntos != puntos_calculados |
      victorias_tabla != victorias_resultados |
      empates_tabla != empates_resultados |
      derrotas_tabla != derrotas_resultados |
      goles_favor_tabla != goles_favor_resultados |
      goles_contra_tabla != goles_contra_resultados
  ) |>
  select(
    equipo,
    partidos_jugados,
    partidos,
    puntos,
    puntos_calculados,
    goles_favor_tabla,
    goles_favor_resultados,
    goles_contra_tabla,
    goles_contra_resultados
  )

rendimiento_equipos <- clasificaciones |>
  transmute(
    id_equipo,
    equipo,
    temporada,
    competicion,
    grupo,
    puesto,
    partidos_jugados,
    puntos,
    goles_favor,
    goles_contra,
    ppp = puntos / partidos_jugados,
    gfp = goles_favor / partidos_jugados,
    gcp = goles_contra / partidos_jugados,
    dgp = (goles_favor - goles_contra) / partidos_jugados
  ) |>
  mutate(
    rank_ppp = min_rank(desc(ppp)),
    rank_gfp = min_rank(desc(gfp)),
    rank_gcp = min_rank(gcp),
    rank_dgp = min_rank(desc(dgp))
  ) |>
  arrange(rank_ppp, equipo)

stopifnot(
  nrow(rendimiento_equipos) == 82L,
  n_distinct(rendimiento_equipos$id_equipo) == 82L,
  all(is.finite(rendimiento_equipos$ppp)),
  all(is.finite(rendimiento_equipos$gfp)),
  all(is.finite(rendimiento_equipos$gcp)),
  all(is.finite(rendimiento_equipos$dgp)),
  all(rendimiento_equipos$ppp <= 3),
  all(rendimiento_equipos$gfp >= 0),
  all(rendimiento_equipos$gcp >= 0),
  all(
    abs(
      rendimiento_equipos$dgp -
        (rendimiento_equipos$gfp - rendimiento_equipos$gcp)
    ) < 1e-10
  )
)

if (nrow(discrepancias_ligas) > 0L) {
  stop(
    "Standings and match results are not synchronized."
  )
}

if (any(
  clasificaciones$fecha_consulta < report_config$cutoff_date
)) {
  stop(
    "Standings were downloaded before the reporting cutoff."
  )
}

rendimiento_equipos <- rendimiento_equipos |>
  mutate(
    fecha_corte = report_config$cutoff_date
  )

dir.create(
  "data/analysis",
  recursive = TRUE,
  showWarnings = FALSE
)

tablas_exportar <- list(
  resumen_actualidad = resumen_actualidad,
  resumen_global_actualidad = resumen_global_actualidad,
  ultimos_cinco = ultimos_cinco,
  resumen_ultimos_cinco = resumen_ultimos_cinco,
  rendimiento_equipos = rendimiento_equipos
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
