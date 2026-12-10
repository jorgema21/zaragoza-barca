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

balance_partidos <- partidos |>
  mutate(
    anio = as.integer(format(fecha, "%Y")),
    decada = (anio %/% 10L) * 10L,
    goles_zaragoza = if_else(
      local == "Zaragoza", goles_local, goles_visitante
    ),
    goles_barcelona = if_else(
      local == "Barcelona", goles_local, goles_visitante
    ),
    resultado = case_when(
      goles_zaragoza > goles_barcelona ~ "Victoria Zaragoza",
      goles_zaragoza < goles_barcelona ~ "Victoria Barcelona",
      goles_zaragoza == goles_barcelona ~ "Empate"
    )
  )


balance_general <- balance_partidos |>
  count(resultado, name = "partidos")

print(balance_general)


ultimos_16 <- balance_partidos |>
  arrange(desc(fecha)) |>
  slice_head(n = 16)

print(
  ultimos_16 |>
    select(
      fecha, competicion_normalizada,
      local, goles_local, goles_visitante, visitante,
      resultado
    ),
  n = Inf,
  width = Inf
)

print(
  ultimos_16 |>
    count(resultado, name = "partidos")
)

partidos_copa <- balance_partidos |>
  filter(competicion_normalizada == "Copa del Rey") |>
  arrange(desc(fecha))

print(
  partidos_copa |>
    select(
      fecha, competicion,
      local, goles_local, goles_visitante, visitante,
      resultado
    ),
  n = Inf,
  width = Inf
)

print(
  partidos_copa |>
    count(resultado, name = "partidos")
)

resumen_competiciones <- balance_partidos |>
  group_by(competicion_normalizada) |>
  summarise(
    partidos = n(),
    victorias_zaragoza = sum(resultado == "Victoria Zaragoza"),
    empates = sum(resultado == "Empate"),
    victorias_barcelona = sum(resultado == "Victoria Barcelona"),
    goles_zaragoza = sum(goles_zaragoza),
    goles_barcelona = sum(goles_barcelona),
    .groups = "drop"
  ) |>
  arrange(competicion_normalizada)

print(resumen_competiciones, n = Inf, width = Inf)

balance_decadas <- balance_partidos |>
  group_by(decada) |>
  summarise(
    partidos = n(),
    primer_partido = min(fecha),
    ultimo_partido = max(fecha),
    victorias_zaragoza = sum(resultado == "Victoria Zaragoza"),
    empates = sum(resultado == "Empate"),
    victorias_barcelona = sum(resultado == "Victoria Barcelona"),
    .groups = "drop"
  ) |>
  arrange(decada)

print(balance_decadas, n = Inf, width = Inf)

frecuencia_decadas_competicion <- balance_partidos |>
  count(
    decada,
    competicion_normalizada,
    name = "partidos"
  ) |>
  arrange(decada, competicion_normalizada)

print(frecuencia_decadas_competicion, n = Inf)

balance_sesenta <- balance_partidos |>
  filter(decada == 1960) |>
  group_by(competicion_normalizada) |>
  summarise(
    partidos = n(),
    victorias_zaragoza = sum(resultado == "Victoria Zaragoza"),
    empates = sum(resultado == "Empate"),
    victorias_barcelona = sum(resultado == "Victoria Barcelona"),
    .groups = "drop"
  )

print(balance_sesenta, n = Inf, width = Inf)

partidos_por_diferencia <- balance_partidos |>
  mutate(
    diferencia_zaragoza = goles_zaragoza - goles_barcelona,
    margen = abs(diferencia_zaragoza)
  ) |>
  arrange(desc(margen), fecha)

print(
  partidos_por_diferencia |>
    select(
      fecha, competicion_normalizada,
      local, goles_local, goles_visitante, visitante,
      diferencia_zaragoza, margen
    ) |>
    slice_head(n = 10),
  n = Inf,
  width = Inf
)


mayores_victorias <- partidos_por_diferencia |>
  filter(resultado != "Empate") |>
  group_by(resultado) |>
  slice_max(
    order_by = margen,
    n = 1,
    with_ties = TRUE
  ) |>
  ungroup() |>
  arrange(resultado, fecha)

print(
  mayores_victorias |>
    select(
      fecha, competicion_normalizada,
      local, goles_local, goles_visitante, visitante,
      resultado, margen
    ),
  n = Inf,
  width = Inf
)


distribucion_diferencias <- partidos_por_diferencia |>
  count(diferencia_zaragoza, name = "partidos") |>
  arrange(diferencia_zaragoza)

print(distribucion_diferencias, n = Inf)


partidos_por_goles <- balance_partidos |>
  mutate(
    goles_totales = goles_zaragoza + goles_barcelona
  ) |>
  arrange(desc(goles_totales), fecha)

print(
  partidos_por_goles |>
    select(
      fecha, competicion_normalizada,
      local, goles_local, goles_visitante, visitante,
      goles_totales
    ) |>
    slice_max(
      order_by = goles_totales,
      n = 5,
      with_ties = TRUE
    ) |>
    arrange(desc(goles_totales), fecha),
  n = Inf,
  width = Inf
)
