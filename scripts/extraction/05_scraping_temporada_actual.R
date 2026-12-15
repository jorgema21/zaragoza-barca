library(rvest)
library(dplyr)
library(readr)

extraer_calendario <- function(url, equipo, temporada) {
  tablas <- read_html(url) |>
    html_elements("table.taula_estil-compacte-2")
  
  if (length(tablas) != 1L) {
    stop(paste0("No se encuentra una única tabla de partidos: ", url))
  }
  
  filas <- tablas[[1]] |>
    html_elements("tr.COM")
  
  tibble(
    fecha = filas |>
      html_element("td:nth-child(1)") |>
      html_text2(),
    competicion = filas |>
      html_element("td:nth-child(2)") |>
      html_text2(),
    ronda = filas |>
      html_element("td:nth-child(3)") |>
      html_text2(),
    local = filas |>
      html_element("td:nth-child(4)") |>
      html_text2(),
    visitante = filas |>
      html_element("td:nth-child(8)") |>
      html_text2(),
    goles_local = filas |>
      html_element("td:nth-child(6) div.resultat-gols:nth-of-type(1)") |>
      html_text2() |>
      na_if("") |>
      as.integer(),
    goles_visitante = filas |>
      html_element("td:nth-child(6) div.resultat-gols:nth-of-type(2)") |>
      html_text2() |>
      na_if("") |>
      as.integer(),
    url_partido = filas |>
      html_element("td:nth-child(1) a") |>
      html_attr("href") |>
      xml2::url_absolute(url)
  ) |>
    mutate(
      equipo = .env$equipo,
      temporada = .env$temporada,
      url_fuente = .env$url,
      fecha_extraccion = as.character(Sys.Date())
    )
}

calendario_zaragoza <- extraer_calendario(
  url = "https://www.bdfutbol.com/es/t/t2026-2739.html?tab=partits",
  equipo = "Zaragoza",
  temporada = "2026-27"
)

Sys.sleep(2)

calendario_barcelona <- extraer_calendario(
  url = "https://www.bdfutbol.com/es/t/t2026-271.html?tab=partits",
  equipo = "Barcelona",
  temporada = "2026-27"
)

temporada_actual_raw <- bind_rows(
  calendario_zaragoza,
  calendario_barcelona
)

stopifnot(
  nrow(temporada_actual_raw) > 0,
  !any(
    xor(
      is.na(temporada_actual_raw$goles_local),
      is.na(temporada_actual_raw$goles_visitante)
    )
  ),
  all(
    temporada_actual_raw$local == temporada_actual_raw$equipo |
      temporada_actual_raw$visitante == temporada_actual_raw$equipo
  )
)

write_csv(
  temporada_actual_raw,
  "data/raw/temporada_actual.csv"
)
