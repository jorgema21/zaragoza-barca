library(rvest)
library(dplyr)
library(stringr)
library(lubridate)
library(readr)

url <- "https://www.bdfutbol.com/es/p/vs.php?e1=1&e2=39"

pagina <- read_html(url)

filas <- pagina |>
  html_elements("tr.comp_partit")

partidos_raw <- tibble(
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
    html_element("td.resultat div.resultat-gols:nth-of-type(1)") |>
    html_text2() |>
    as.integer(),
  
  goles_visitante = filas |>
    html_element("td.resultat div.resultat-gols:nth-of-type(2)") |>
    html_text2() |>
    as.integer(),
  
  url_partido = filas |>
    html_element("td:nth-child(1) a") |>
    html_attr("href") |>
    xml2::url_absolute(url)
)

write_csv(
  partidos_raw,
  "data/raw/partidos.csv"
)
