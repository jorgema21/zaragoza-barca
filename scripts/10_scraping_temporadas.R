library(rvest)
library(dplyr)
library(readr)
library(stringr)
library(purrr)

partidos_raw <- read_csv(
  "data/raw/partidos.csv",
  show_col_types = FALSE
)

extraer_temporada <- function(url, competicion) {
  Sys.sleep(2)
  
  bloque <- read_html(url) |>
    html_element("h1") |>
    xml2::xml_parent()
  
  enlaces <- tibble(
    texto = bloque |>
      html_elements("a") |>
      html_text2(),
    ruta = bloque |>
      html_elements("a") |>
      html_attr("href")
  ) |>
    filter(str_squish(texto) == competicion) |>
    distinct(ruta)
  
  if (nrow(enlaces) != 1L) {
    stop(paste("Enlace de competición ausente o ambiguo:", url))
  }
  
  temporada <- str_extract(
    enlaces$ruta,
    "[0-9]{4}-[0-9]{2}"
  )
  
  if (is.na(temporada)) {
    stop(paste("Formato de temporada no reconocido:", url))
  }
  
  tibble(
    url_partido = url,
    temporada = temporada,
    url_competicion = xml2::url_absolute(enlaces$ruta, url),
    fecha_consulta = Sys.Date()
  )
}

temporadas_partidos <- map2(
  partidos_raw$url_partido,
  partidos_raw$competicion,
  extraer_temporada
) |>
  list_rbind()

stopifnot(
  nrow(temporadas_partidos) == nrow(partidos_raw),
  !anyDuplicated(temporadas_partidos$url_partido),
  !anyNA(temporadas_partidos$temporada)
)

write_csv(
  temporadas_partidos,
  "data/raw/temporadas_partidos.csv"
)

temporadas_partidos |>
  slice_head(n = 6) |>
  print(width = Inf)

print(nrow(temporadas_partidos))