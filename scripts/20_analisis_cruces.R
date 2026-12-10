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