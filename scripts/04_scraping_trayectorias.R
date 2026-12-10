library(rvest)
library(dplyr)
library(stringr)
library(readr)

extraer_trayectoria <- function(url, equipo, id_equipo) {
  tablas <- read_html(url) |>
    html_elements("table.ltemporades")
  
  if (length(tablas) != 1L) {
    stop(paste0("No se encuentra una única tabla de temporadas: ", url))
  }
  
  tablas[[1]] |>
    html_table(convert = FALSE) |>
    filter(
      if_any(
        -Temporada,
        ~ !is.na(.x) & str_trim(.x) != ""
      )
    ) |>
    mutate(
      equipo = .env$equipo,
      id_equipo = .env$id_equipo,
      url_fuente = .env$url
    )
}

trayectoria_zaragoza <- extraer_trayectoria(
  url = "https://www.bdfutbol.com/es/e/e39.html",
  equipo = "Zaragoza",
  id_equipo = "39"
)

Sys.sleep(2)

trayectoria_barcelona <- extraer_trayectoria(
  url = "https://www.bdfutbol.com/es/e/e1.html",
  equipo = "Barcelona",
  id_equipo = "1"
)

trayectorias_raw <- bind_rows(
  trayectoria_zaragoza,
  trayectoria_barcelona
)

stopifnot(
  !anyNA(trayectorias_raw$Temporada),
  nrow(trayectorias_raw) ==
    n_distinct(
      trayectorias_raw$id_equipo,
      trayectorias_raw$Temporada
    )
)

write_csv(
  trayectorias_raw,
  "data/raw/trayectorias.csv"
)
