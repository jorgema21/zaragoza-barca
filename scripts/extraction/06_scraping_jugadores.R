library(rvest)
library(dplyr)
library(stringr)
library(readr)

extraer_ids_plantilla <- function(url, equipo, temporada) {
  ids <- read_html(url) |>
    html_elements("table.configurable a") |>
    html_attr("href") |>
    str_extract("(?<=/j)[0-9]+")
  
  plantilla <- tibble(id_jugador = ids) |>
    filter(!is.na(id_jugador)) |>
    distinct() |>
    mutate(
      equipo_actual = .env$equipo,
      temporada = .env$temporada,
      url_fuente = .env$url,
      fecha_extraccion = as.character(Sys.Date())
    )
  
  if (nrow(plantilla) == 0L) {
    stop(paste0("No se han recuperado jugadores de la plantilla: ", url))
  }
  
  plantilla
}

alineaciones <- read_csv(
  "data/raw/alineaciones.csv",
  col_types = cols(.default = col_character())
)

eventos <- read_csv(
  "data/raw/eventos.csv",
  col_types = cols(.default = col_character())
)

entradas_historicas <- eventos |>
  filter(codigo == "Entra") |>
  distinct(id_partido, equipo, jugador) |>
  mutate(entro = TRUE)

jugadores_historicos <- alineaciones |>
  left_join(
    entradas_historicas,
    by = c("id_partido", "equipo", "jugador")
  ) |>
  filter(
    rol == "titular" | coalesce(entro, FALSE)
  ) |>
  distinct(id_jugador, jugador, url_jugador)

plantilla_zaragoza <- extraer_ids_plantilla(
  url = "https://www.bdfutbol.com/es/t/t2026-2739.html",
  equipo = "Zaragoza",
  temporada = "2026-27"
)

Sys.sleep(2)

plantilla_barcelona <- extraer_ids_plantilla(
  url = "https://www.bdfutbol.com/es/t/t2026-271.html",
  equipo = "Barcelona",
  temporada = "2026-27"
)

plantillas_actuales <- bind_rows(
  plantilla_zaragoza,
  plantilla_barcelona
)

coincidencias_actuales <- jugadores_historicos |>
  inner_join(plantillas_actuales, by = "id_jugador") |>
  select(
    id_jugador,
    jugador,
    equipo_actual,
    temporada,
    url_jugador,
    url_fuente,
    fecha_extraccion
  ) |>
  distinct()

write_csv(
  plantillas_actuales,
  "data/raw/plantillas_actuales.csv"
)

write_csv(
  coincidencias_actuales,
  "data/raw/jugadores_coincidentes.csv"
)