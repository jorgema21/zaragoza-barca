library(rvest)
library(dplyr)
library(stringr)
library(readr)
library(purrr)

partidos <- read_csv(
  "data/raw/partidos.csv",
  show_col_types = FALSE
)

seleccionar_filas_jugadores <- function(tabla) {
  tabla |>
    html_elements("tr") |>
    keep(function(fila) {
      enlace <- fila |>
        html_element("td:nth-child(4) a")
      
      !is.na(enlace)
    })
}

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
  plantilla <- tibble(
    jugador = character(),
    evento = character(),
    codigo = character(),
    minuto = character()
  )
  
  seleccionar_filas_jugadores(tabla) |>
    map(extraer_eventos_jugador) |>
    list_rbind(ptype = plantilla) |>
    mutate(
      equipo = .env$equipo,
      rol = .env$rol
    )
}

extraer_jugador <- function(fila, url_partido) {
  enlace <- fila |>
    html_element("td:nth-child(4) a")
  
  ruta <- enlace |>
    html_attr("href")
  
  tibble(
    dorsal = fila |>
      html_element("td:nth-child(1)") |>
      html_text2(),
    jugador = enlace |>
      html_text2(),
    id_jugador = str_extract(ruta, "(?<=/j)[0-9]+"),
    url_jugador = xml2::url_absolute(ruta, url_partido)
  )
}

extraer_alineacion_tabla <- function(tabla, equipo, rol, url_partido) {
  plantilla <- tibble(
    dorsal = character(),
    jugador = character(),
    id_jugador = character(),
    url_jugador = character()
  )
  
  seleccionar_filas_jugadores(tabla) |>
    map(extraer_jugador, url_partido = url_partido) |>
    list_rbind(ptype = plantilla) |>
    mutate(
      equipo = .env$equipo,
      rol = .env$rol,
      id_partido = str_extract(.env$url_partido, "(?<=id=)[0-9]+"),
      url_partido = .env$url_partido
    )
}

extraer_alineacion_partido <- function(tablas, local, visitante, url) {
  if (!length(tablas) %in% c(2L, 4L)) {
    stop(paste0("Número inesperado de tablas de jugadores: ", url))
  }
  
  alineaciones <- bind_rows(
    extraer_alineacion_tabla(tablas[[1]], local, "titular", url),
    extraer_alineacion_tabla(tablas[[2]], visitante, "titular", url)
  )
  
  if (length(tablas) == 4L) {
    alineaciones <- bind_rows(
      alineaciones,
      extraer_alineacion_tabla(tablas[[3]], local, "suplente", url),
      extraer_alineacion_tabla(tablas[[4]], visitante, "suplente", url)
    )
  }
  
  alineaciones
}

extraer_entrenador_tabla <- function(tabla, equipo, url_partido) {
  enlaces <- tabla |>
    html_elements("tr.entren td:nth-child(3) a")
  
  rutas <- enlaces |>
    html_attr("href")
  
  tibble(
    entrenador = enlaces |>
      html_text2(),
    id_entrenador = str_extract(rutas, "(?<=/l)[0-9]+"),
    url_entrenador = xml2::url_absolute(rutas, url_partido)
  ) |>
    mutate(
      equipo = .env$equipo,
      id_partido = str_extract(.env$url_partido, "(?<=id=)[0-9]+"),
      url_partido = .env$url_partido
    )
}

extraer_ficha <- function(url, local, visitante) {
  Sys.sleep(2)
  
  tablas <- read_html(url) |>
    html_elements("table.taula_estil")
  
  es_entrenador <- map_lgl(
    tablas,
    function(tabla) {
      length(html_elements(tabla, "tr.entren")) > 0
    }
  )
  
  tablas_jugadores <- tablas[!es_entrenador]
  tablas_entrenadores <- tablas[es_entrenador]
  
  if (!length(tablas_jugadores) %in% c(2L, 4L)) {
    stop(paste0("Número inesperado de tablas de jugadores: ", url))
  }
  
  if (length(tablas_entrenadores) != 2L) {
    stop(paste0("Número inesperado de tablas de entrenadores: ", url))
  }
  
  eventos <- bind_rows(
    extraer_eventos_tabla(tablas_jugadores[[1]], local, "titular"),
    extraer_eventos_tabla(tablas_jugadores[[2]], visitante, "titular")
  )
  
  if (length(tablas_jugadores) == 4L) {
    eventos <- bind_rows(
      eventos,
      extraer_eventos_tabla(tablas_jugadores[[3]], local, "suplente"),
      extraer_eventos_tabla(tablas_jugadores[[4]], visitante, "suplente")
    )
  }
  
  eventos <- eventos |>
    mutate(
      id_partido = str_extract(.env$url, "(?<=id=)[0-9]+"),
      url_partido = .env$url
    )
  
  alineaciones <- extraer_alineacion_partido(
    tablas_jugadores, local, visitante, url
  )
  
  entrenadores <- bind_rows(
    extraer_entrenador_tabla(tablas_entrenadores[[1]], local, url),
    extraer_entrenador_tabla(tablas_entrenadores[[2]], visitante, url)
  )
  
  list(
    eventos = eventos,
    alineaciones = alineaciones,
    entrenadores = entrenadores
  )
}

extraer_ficha_seguro <- safely(extraer_ficha)

resultados_fichas <- partidos |>
  select(url = url_partido, local, visitante) |>
  pmap(extraer_ficha_seguro, .progress = TRUE)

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

write_csv(registro_fichas, "data/raw/registro_fichas.csv")

if (!all(registro_fichas$correcto)) {
  stop("Hay fichas con errores. Revisa data/raw/registro_fichas.csv.")
}

fichas_correctas <- resultados_fichas |>
  map("result")

eventos_raw <- fichas_correctas |>
  map("eventos") |>
  list_rbind()

alineaciones_raw <- fichas_correctas |>
  map("alineaciones") |>
  list_rbind()

entrenadores_raw <- fichas_correctas |>
  map("entrenadores") |>
  list_rbind()

write_csv(eventos_raw, "data/raw/eventos.csv")
write_csv(alineaciones_raw, "data/raw/alineaciones.csv")
write_csv(entrenadores_raw, "data/raw/entrenadores.csv")