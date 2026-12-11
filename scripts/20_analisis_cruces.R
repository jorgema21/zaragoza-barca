library(readr)
library(dplyr)

partidos <- read_csv(
  "data/clean/partidos.csv",
  col_types = cols(
    .default = col_character(),
    fecha = col_date(),
    goles_local = col_integer(),
    goles_visitante = col_integer()
  )
)

partidos_cruces <- partidos |>
  filter(competicion_normalizada != "Primera División") |>
  mutate(
    fase = trimws(
      sub(" \\((ida|vuelta)\\)$", "", ronda)
    ),
    goles_zaragoza = if_else(
      local == "Zaragoza", goles_local, goles_visitante
    ),
    goles_barcelona = if_else(
      local == "Barcelona", goles_local, goles_visitante
    )
  )

resumen_cruces <- partidos_cruces |>
  group_by(temporada, competicion_normalizada, fase) |>
  summarise(
    inicio = min(fecha),
    partidos = n(),
    goles_zaragoza = sum(goles_zaragoza),
    goles_barcelona = sum(goles_barcelona),
    .groups = "drop"
  ) |>
  mutate(
    ganador_cruce = case_when(
      goles_zaragoza > goles_barcelona ~ "Zaragoza",
      goles_barcelona > goles_zaragoza ~ "Barcelona",
      temporada == "2006-07" &
        competicion_normalizada == "Copa del Rey" &
        fase == "Cuartos de final" ~ "Barcelona",
      TRUE ~ NA_character_
    ),
    fuente_desempate = case_when(
      temporada == "2006-07" &
        competicion_normalizada == "Copa del Rey" &
        fase == "Cuartos de final" ~
        "https://es.uefa.com/news-media/news/01be-0e6e2f67207a-658accbabed6-1000--remontada-y-clasificacion-cule/",
      TRUE ~ NA_character_
    )
  ) |>
  arrange(inicio)

stopifnot(
  !anyNA(resumen_cruces$ganador_cruce),
  all(resumen_cruces$partidos %in% c(1L, 2L)),
  all(
    resumen_cruces$partidos == 2L |
      resumen_cruces$fase == "Final"
  )
)

balance_cruces <- resumen_cruces |>
  count(
    competicion_normalizada,
    ganador_cruce,
    name = "cruces_ganados"
  )

finales_directas <- resumen_cruces |>
  filter(fase == "Final") |>
  select(
    temporada,
    competicion_normalizada,
    partidos,
    goles_zaragoza,
    goles_barcelona,
    ganador_cruce
  )

print(resumen_cruces, n = Inf, width = Inf)

print(balance_cruces, n = Inf, width = Inf)

print(finales_directas, n = Inf, width = Inf)


claves_cruce <- c(
  "temporada",
  "competicion_normalizada",
  "fase"
)

cruces_exportar <- resumen_cruces |>
  mutate(
    id_cruce = paste(
      temporada,
      competicion_normalizada,
      fase,
      sep = "__"
    )
  ) |>
  relocate(id_cruce)

partidos_por_cruce <- partidos_cruces |>
  left_join(
    cruces_exportar |>
      select(
        all_of(claves_cruce),
        id_cruce,
        ganador_cruce
      ),
    by = claves_cruce,
    relationship = "many-to-one"
  ) |>
  select(
    id_cruce, id_partido, fecha,
    temporada, competicion_normalizada,
    fase, ronda, local, visitante,
    goles_local, goles_visitante,
    ganador_cruce
  ) |>
  arrange(fecha, id_partido)

stopifnot(
  anyDuplicated(cruces_exportar$id_cruce) == 0L,
  anyDuplicated(partidos_por_cruce$id_partido) == 0L,
  !anyNA(partidos_por_cruce$id_cruce),
  nrow(partidos_por_cruce) == nrow(partidos_cruces)
)

dir.create(
  "data/analysis",
  recursive = TRUE,
  showWarnings = FALSE
)

tablas_exportar <- list(
  cruces = cruces_exportar,
  partidos_por_cruce = partidos_por_cruce,
  balance_cruces = balance_cruces,
  finales_directas = finales_directas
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