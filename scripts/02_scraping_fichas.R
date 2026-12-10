library(rvest)
library(dplyr)
library(stringr)
library(readr)
library(purrr)

partidos <- read_csv(
  "data/raw/partidos.csv",
  show_col_types = FALSE
)

extraer_eventos_jugador <- function(fila) {
  nombre <- fila |>
    html_element("td:nth-child(4) a") |>
    html_text2()
  
  eventos <- fila |>
    html_elements("div.cosa")
  
  tibble(
    jugador = nombre,
    evento = eventos |>
      html_element("div") |>
      html_attr("title"),
    codigo = eventos |>
      html_element("div") |>
      html_attr("class"),
    minuto = eventos |>
      html_text2()
  )
}

extraer_eventos_tabla <- function(tabla, equipo, rol) {
  filas <- tabla |>
    html_elements("tr") |>
    keep(function(fila) {
      enlace <- fila |>
        html_element("td:nth-child(4) a")
      
      !is.na(enlace)
    })
  
  plantilla <- tibble(
    jugador = character(),
    evento = character(),
    codigo = character(),
    minuto = character()
  )
  
  filas |>
    map(extraer_eventos_jugador) |>
    list_rbind(ptype = plantilla) |>
    mutate(
      equipo = .env$equipo,
      rol = .env$rol
    )
}

extraer_eventos_partido <- function(url, local, visitante) {
  tablas <- read_html(url) |>
    html_elements("table.taula_estil")
  
  if (length(tablas) < 4) {
    stop(
      paste0(
        "La ficha contiene menos de cuatro tablas de jugadores: ",
        url
      )
    )
  }
  
  id_partido <- str_extract(url, "(?<=id=)[0-9]+")
  
  bind_rows(
    extraer_eventos_tabla(tablas[[1]], local, "titular"),
    extraer_eventos_tabla(tablas[[2]], visitante, "titular"),
    extraer_eventos_tabla(tablas[[3]], local, "suplente"),
    extraer_eventos_tabla(tablas[[4]], visitante, "suplente")
  ) |>
    mutate(
      id_partido = .env$id_partido,
      url_partido = .env$url
    )
}

extraer_eventos_con_pausa <- function(url, local, visitante) {
  Sys.sleep(2)
  
  extraer_eventos_partido(
    url = url,
    local = local,
    visitante = visitante
  )
}

extraer_eventos_seguro <- safely(extraer_eventos_con_pausa)

resultados_fichas <- partidos |>
  select(url = url_partido, local, visitante) |>
  pmap(extraer_eventos_seguro, .progress = TRUE)

registro_fichas <- partidos |>
  select(fecha, local, visitante, url_partido) |>
  mutate(
    correcto = map_lgl(
      resultados_fichas,
      function(x) is.null(x$error)
    ),
    mensaje_error = map_chr(
      resultados_fichas,
      function(x) {
        if (is.null(x$error)) {
          NA_character_
        } else {
          conditionMessage(x$error)
        }
      }
    )
  )

eventos_raw <- resultados_fichas |>
  map("result") |>
  list_rbind(
    ptype = tibble(
      jugador = character(),
      evento = character(),
      codigo = character(),
      minuto = character(),
      equipo = character(),
      rol = character(),
      id_partido = character(),
      url_partido = character()
    )
  )

write_csv(eventos_raw, "data/raw/eventos.csv")
write_csv(registro_fichas, "data/raw/registro_fichas.csv")