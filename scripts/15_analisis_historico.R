library(readr)
library(dplyr)

fecha_cruce_previsto <- as.Date("2026-12-15")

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
    diferencia_zaragoza = goles_zaragoza - goles_barcelona,
    margen = abs(diferencia_zaragoza),
    goles_totales = goles_zaragoza + goles_barcelona,
    resultado = case_when(
      diferencia_zaragoza > 0 ~ "Victoria Zaragoza",
      diferencia_zaragoza < 0 ~ "Victoria Barcelona",
      diferencia_zaragoza == 0 ~ "Empate"
    )
  ) |>
  arrange(fecha)

balance_general <- balance_partidos |>
  count(resultado, name = "partidos")

ultimos_16 <- balance_partidos |>
  arrange(desc(fecha)) |>
  slice_head(n = 16)

balance_ultimos_16 <- ultimos_16 |>
  count(resultado, name = "partidos")

partidos_copa <- balance_partidos |>
  filter(competicion_normalizada == "Copa del Rey") |>
  arrange(desc(fecha))

balance_copa <- partidos_copa |>
  count(resultado, name = "partidos")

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

frecuencia_decadas_competicion <- balance_partidos |>
  count(
    decada,
    competicion_normalizada,
    name = "partidos"
  ) |>
  arrange(decada, competicion_normalizada)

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

partidos_por_diferencia <- balance_partidos |>
  arrange(desc(margen), fecha)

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

distribucion_diferencias <- balance_partidos |>
  count(diferencia_zaragoza, name = "partidos") |>
  arrange(diferencia_zaragoza)

partidos_por_goles <- balance_partidos |>
  arrange(desc(goles_totales), fecha)

partidos_mas_goles <- partidos_por_goles |>
  slice_max(
    order_by = goles_totales,
    n = 5,
    with_ties = TRUE
  ) |>
  arrange(desc(goles_totales), fecha)

intervalos_partidos <- balance_partidos |>
  mutate(
    fecha_anterior = lag(fecha),
    dias_sin_cruce = as.integer(fecha - fecha_anterior)
  ) |>
  filter(!is.na(fecha_anterior)) |>
  arrange(desc(dias_sin_cruce))

intervalo_reencuentro <- tibble(
  ultimo_cruce = max(balance_partidos$fecha),
  cruce_previsto = fecha_cruce_previsto,
  dias_entre_fechas = as.integer(
    fecha_cruce_previsto - max(balance_partidos$fecha)
  )
)

secuencias_resultados <- balance_partidos |>
  mutate(
    nueva_racha = coalesce(
      resultado != lag(resultado),
      TRUE
    ),
    id_racha = cumsum(nueva_racha)
  )

rachas_victorias <- secuencias_resultados |>
  group_by(id_racha, resultado) |>
  summarise(
    partidos = n(),
    inicio = min(fecha),
    fin = max(fecha),
    .groups = "drop"
  ) |>
  filter(resultado != "Empate") |>
  group_by(resultado) |>
  slice_max(
    order_by = partidos,
    n = 1,
    with_ties = TRUE
  ) |>
  ungroup()

detalle_racha_zaragoza <- secuencias_resultados |>
  semi_join(
    rachas_victorias |>
      filter(resultado == "Victoria Zaragoza"),
    by = c("id_racha", "resultado")
  ) |>
  arrange(fecha)

resultados_por_equipo <- bind_rows(
  balance_partidos |>
    transmute(
      id_partido,
      fecha,
      equipo = "Zaragoza",
      victoria = resultado == "Victoria Zaragoza",
      empate = resultado == "Empate",
      derrota = resultado == "Victoria Barcelona"
    ),
  balance_partidos |>
    transmute(
      id_partido,
      fecha,
      equipo = "Barcelona",
      victoria = resultado == "Victoria Barcelona",
      empate = resultado == "Empate",
      derrota = resultado == "Victoria Zaragoza"
    )
)

rachas_sin_perder <- resultados_por_equipo |>
  arrange(equipo, fecha) |>
  group_by(equipo) |>
  mutate(id_racha = cumsum(derrota)) |>
  ungroup() |>
  filter(!derrota) |>
  group_by(equipo, id_racha) |>
  summarise(
    partidos = n(),
    victorias = sum(victoria),
    empates = sum(empate),
    inicio = min(fecha),
    fin = max(fecha),
    .groups = "drop"
  ) |>
  group_by(equipo) |>
  slice_max(
    order_by = partidos,
    n = 1,
    with_ties = TRUE
  ) |>
  ungroup()

print(balance_general)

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

print(balance_ultimos_16)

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

print(balance_copa)

print(resumen_competiciones, n = Inf, width = Inf)

print(balance_decadas, n = Inf, width = Inf)

print(frecuencia_decadas_competicion, n = Inf)

print(balance_sesenta, n = Inf, width = Inf)

print(
  partidos_por_diferencia |>
    slice_head(n = 10) |>
    select(
      fecha, competicion_normalizada,
      local, goles_local, goles_visitante, visitante,
      diferencia_zaragoza, margen
    ),
  n = Inf,
  width = Inf
)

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

print(distribucion_diferencias, n = Inf)

print(
  partidos_mas_goles |>
    select(
      fecha, competicion_normalizada,
      local, goles_local, goles_visitante, visitante,
      goles_totales
    ),
  n = Inf,
  width = Inf
)

print(
  intervalos_partidos |>
    slice_head(n = 5) |>
    select(fecha_anterior, fecha, dias_sin_cruce),
  n = Inf,
  width = Inf
)

print(intervalo_reencuentro, width = Inf)

print(rachas_victorias, n = Inf, width = Inf)

print(
  detalle_racha_zaragoza |>
    select(
      fecha, competicion_normalizada,
      local, goles_local, goles_visitante, visitante,
      resultado
    ),
  n = Inf,
  width = Inf
)

print(rachas_sin_perder, n = Inf, width = Inf)


dir.create(
  "data/analysis",
  recursive = TRUE,
  showWarnings = FALSE
)

tablas_exportar <- list(
  historico_partidos = balance_partidos,
  balance_general = balance_general,
  balance_competiciones = resumen_competiciones,
  balance_decadas = balance_decadas,
  frecuencia_decadas_competicion = frecuencia_decadas_competicion,
  distribucion_diferencias = distribucion_diferencias,
  rachas_victorias = rachas_victorias,
  rachas_sin_perder = rachas_sin_perder,
  intervalo_reencuentro = intervalo_reencuentro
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