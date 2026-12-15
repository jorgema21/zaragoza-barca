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

historial_categorias <- read_csv(
  "data/raw/trayectorias.csv",
  col_types = cols(.default = col_character())
) |>
  select(equipo, Temporada, Liga)

partidos_historicos <- read_csv(
  "data/clean/partidos.csv",
  col_types = cols(
    .default = col_character(),
    fecha = col_date(),
    goles_local = col_integer(),
    goles_visitante = col_integer()
  )
)

resumen_trayectorias <- trayectorias |>
  group_by(equipo, categoria) |>
  summarise(
    temporadas = n(),
    mejor_puesto = min(posicion),
    peor_puesto = max(posicion),
    .groups = "drop"
  ) |>
  arrange(equipo, categoria)

cambios_categoria <- trayectorias |>
  arrange(equipo, anio_inicio) |>
  group_by(equipo) |>
  mutate(
    temporada_anterior = lag(temporada),
    categoria_anterior = lag(categoria),
    puesto_anterior = lag(posicion)
  ) |>
  ungroup() |>
  filter(
    !is.na(categoria_anterior),
    categoria != categoria_anterior
  ) |>
  select(
    equipo,
    temporada_anterior,
    categoria_anterior,
    puesto_anterior,
    temporada,
    categoria
  )

comparacion_categorias <- partidos_historicos |>
  mutate(
    anio = as.integer(format(fecha, "%Y")),
    mes = as.integer(format(fecha, "%m")),
    inicio_liga = if_else(mes >= 7L, anio, anio - 1L),
    temporada_liga = paste0(
      inicio_liga,
      "-",
      substr(as.character(inicio_liga + 1L), 3, 4)
    )
  ) |>
  left_join(
    historial_categorias |>
      filter(equipo == "Zaragoza") |>
      transmute(
        temporada_liga = Temporada,
        liga_zaragoza = Liga
      ),
    by = "temporada_liga",
    relationship = "many-to-one"
  ) |>
  left_join(
    historial_categorias |>
      filter(equipo == "Barcelona") |>
      transmute(
        temporada_liga = Temporada,
        liga_barcelona = Liga
      ),
    by = "temporada_liga",
    relationship = "many-to-one"
  )

stopifnot(
  !anyNA(comparacion_categorias$liga_zaragoza),
  !anyNA(comparacion_categorias$liga_barcelona)
)

cruces_distinta_categoria <- comparacion_categorias |>
  filter(liga_zaragoza != liga_barcelona) |>
  arrange(fecha) |>
  select(
    fecha, competicion, temporada_liga,
    local, goles_local, goles_visitante, visitante,
    liga_zaragoza, liga_barcelona
  )

dir.create(
  "data/analysis",
  recursive = TRUE,
  showWarnings = FALSE
)

tablas_exportar <- list(
  resumen_trayectorias = resumen_trayectorias,
  cambios_categoria = cambios_categoria,
  cruces_distinta_categoria = cruces_distinta_categoria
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