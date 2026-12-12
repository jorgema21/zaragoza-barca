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

distribucion_diferencias <- balance_partidos |>
  count(diferencia_zaragoza, name = "partidos") |>
  arrange(diferencia_zaragoza)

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