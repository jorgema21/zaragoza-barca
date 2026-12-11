library(readr)
library(dplyr)
library(tibble)

historico <- read_csv(
  "data/analysis/historico_partidos.csv",
  col_types = cols(
    .default = col_character(),
    fecha = col_date(),
    anio = col_integer(),
    decada = col_integer(),
    goles_zaragoza = col_integer(),
    goles_barcelona = col_integer(),
    diferencia_zaragoza = col_integer()
  )
) |>
  arrange(fecha, id_partido)

calendario <- historico |>
  mutate(
    terminacion = anio %% 10L,
    forma = case_when(
      competicion_normalizada == "Primera División" ~ "circulo",
      competicion_normalizada == "Copa del Rey" ~ "rombo",
      competicion_normalizada == "Copa de Ferias" ~ "triangulo",
      competicion_normalizada == "Supercopa" ~ "cuadrado",
      TRUE ~ NA_character_
    )
  ) |>
  group_by(decada, terminacion) |>
  mutate(
    orden_celda = row_number(),
    partidos_celda = n()
  ) |>
  ungroup() |>
  select(
    id_partido, fecha, anio, decada, terminacion,
    orden_celda, partidos_celda,
    competicion_normalizada, forma, resultado
  )

decadas <- tibble(
  decada = seq(1930L, 2020L, by = 10L)
) |>
  left_join(
    calendario |>
      count(decada, name = "partidos"),
    by = "decada",
    relationship = "one-to-one"
  ) |>
  mutate(
    partidos = coalesce(partidos, 0L),
    decada_abierta = decada == 2020L
  )

resultados_equipo <- bind_rows(
  historico |>
    transmute(
      id_partido, fecha,
      equipo = "Zaragoza",
      victoria = diferencia_zaragoza > 0L,
      derrota = diferencia_zaragoza < 0L
    ),
  historico |>
    transmute(
      id_partido, fecha,
      equipo = "Barcelona",
      victoria = diferencia_zaragoza < 0L,
      derrota = diferencia_zaragoza > 0L
    )
) |>
  arrange(equipo, fecha, id_partido) |>
  group_by(equipo) |>
  mutate(
    grupo_victorias = cumsum(!victoria),
    grupo_sin_perder = cumsum(derrota)
  ) |>
  ungroup()

candidatas <- bind_rows(
  resultados_equipo |>
    filter(victoria) |>
    transmute(
      equipo, id_partido, fecha,
      tipo = "victorias",
      grupo = grupo_victorias
    ),
  resultados_equipo |>
    filter(!derrota) |>
    transmute(
      equipo, id_partido, fecha,
      tipo = "sin_perder",
      grupo = grupo_sin_perder
    )
)

rachas <- candidatas |>
  group_by(equipo, tipo, grupo) |>
  summarise(
    partidos = n(),
    inicio = min(fecha),
    fin = max(fecha),
    .groups = "drop"
  ) |>
  group_by(equipo, tipo) |>
  slice_max(
    order_by = partidos,
    n = 1,
    with_ties = TRUE
  ) |>
  ungroup() |>
  mutate(
    id_racha = paste(
      equipo, tipo, inicio,
      sep = "__"
    )
  )

partidos_por_racha <- candidatas |>
  inner_join(
    rachas |>
      select(equipo, tipo, grupo, id_racha),
    by = c("equipo", "tipo", "grupo"),
    relationship = "many-to-one"
  ) |>
  arrange(id_racha, fecha, id_partido) |>
  group_by(id_racha) |>
  mutate(orden_racha = row_number()) |>
  ungroup() |>
  select(
    id_racha, equipo, tipo,
    id_partido, fecha, orden_racha
  )

control_rachas <- partidos_por_racha |>
  count(id_racha, name = "partidos_detalle") |>
  left_join(
    rachas |> select(id_racha, partidos),
    by = "id_racha",
    relationship = "one-to-one"
  )

stopifnot(
  nrow(calendario) == nrow(historico),
  anyDuplicated(calendario$id_partido) == 0L,
  !anyNA(calendario$forma),
  all(calendario$terminacion %in% 0:9),
  sum(decadas$partidos) == nrow(historico),
  all(calendario$decada %in% decadas$decada),
  anyDuplicated(rachas$id_racha) == 0L,
  all(
    control_rachas$partidos_detalle ==
      control_rachas$partidos
  )
)

dir.create(
  "data/analysis",
  recursive = TRUE,
  showWarnings = FALSE
)

write_csv(
  calendario,
  "data/analysis/calendario_partidos.csv"
)

write_csv(
  decadas,
  "data/analysis/calendario_decadas.csv"
)

write_csv(
  rachas |> select(-grupo),
  "data/analysis/rachas_destacadas.csv"
)

write_csv(
  partidos_por_racha,
  "data/analysis/partidos_por_racha.csv"
)

print(
  rachas |>
    select(equipo, tipo, partidos, inicio, fin),
  n = Inf,
  width = Inf
)

print(decadas, n = Inf)