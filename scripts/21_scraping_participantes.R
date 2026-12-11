library(rvest)
library(dplyr)
library(stringr)
library(readr)

trayectorias <- read_csv(
  "data/clean/trayectorias.csv",
  col_types = cols(
    .default = col_character(),
    anio_inicio = col_integer(),
    posicion = col_integer()
  )
)

stopifnot(
  nrow(trayectorias) == 28L,
  anyDuplicated(
    trayectorias |> select(id_equipo, temporada)
  ) == 0L
)

leer_pagina <- function(url) {
  Sys.sleep(2)
  read_html(url)
}

extraer_enlaces <- function(nodos, url_base) {
  tibble(
    texto = str_squish(html_text2(nodos)),
    enlace = html_attr(nodos, "href")
  ) |>
    filter(!is.na(enlace)) |>
    mutate(url = xml2::url_absolute(enlace, url_base)) |>
    select(texto, url) |>
    distinct()
}

enlaces_temporadas <- bind_rows(
  lapply(unique(trayectorias$id_equipo), function(id) {
    filas_equipo <- trayectorias |>
      filter(id_equipo == id)
    
    url_historial <- unique(filas_equipo$url_fuente)
    
    stopifnot(length(url_historial) == 1L)
    
    tablas <- leer_pagina(url_historial) |>
      html_elements("table.ltemporades")
    
    stopifnot(length(tablas) == 1L)
    
    extraer_enlaces(
      html_elements(tablas[[1]], "a"),
      url_historial
    ) |>
      filter(texto %in% filas_equipo$temporada) |>
      transmute(
        id_equipo = id,
        temporada = texto,
        url_temporada = url
      )
  })
)

stopifnot(
  nrow(enlaces_temporadas) == nrow(trayectorias),
  anyDuplicated(
    enlaces_temporadas |> select(id_equipo, temporada)
  ) == 0L
)

entradas <- trayectorias |>
  left_join(
    enlaces_temporadas,
    by = c("id_equipo", "temporada"),
    relationship = "one-to-one"
  )

stopifnot(!anyNA(entradas$url_temporada))

cache_clasificaciones <- new.env(parent = emptyenv())

extraer_participantes <- function(fila) {
  message(fila$equipo, " · ", fila$temporada)
  
  enlaces <- leer_pagina(fila$url_temporada) |>
    html_elements("a") |>
    extraer_enlaces(fila$url_temporada) |>
    filter(str_detect(texto, fixed("Clasificación"))) |>
    distinct(url)
  
  stopifnot(nrow(enlaces) == 1L)
  
  url_clasificacion <- enlaces$url[[1]]
  
  if (exists(
    url_clasificacion,
    envir = cache_clasificaciones,
    inherits = FALSE
  )) {
    equipos <- get(
      url_clasificacion,
      envir = cache_clasificaciones
    )
  } else {
    tablas <- leer_pagina(url_clasificacion) |>
      html_elements("table") |>
      html_table(convert = FALSE)
    
    candidatas <- vapply(
      tablas,
      function(tabla) {
        all(
          c("Pts.", "PJ", "PG", "PE", "PP", "GF", "GC") %in%
            trimws(names(tabla))
        )
      },
      logical(1)
    )
    
    stopifnot(sum(candidatas) == 1L)
    
    tabla <- tablas[[which(candidatas)]]
    
    stopifnot(ncol(tabla) == 13L)
    
    equipos <- tibble(
      puesto = as.integer(tabla[[2]]),
      equipo = str_squish(tabla[[4]]),
      partidos_jugados = as.integer(tabla[["PJ"]])
    )
    
    stopifnot(
      nrow(equipos) > 1L,
      !anyNA(equipos),
      all(equipos$equipo != ""),
      anyDuplicated(equipos$equipo) == 0L,
      anyDuplicated(equipos$puesto) == 0L,
      setequal(equipos$puesto, seq_len(nrow(equipos)))
    )
    
    assign(
      url_clasificacion,
      equipos,
      envir = cache_clasificaciones
    )
  }
  
  referencia <- equipos |>
    filter(equipo == fila$equipo)
  
  if (
    nrow(referencia) != 1L ||
    referencia$puesto[[1]] != fila$posicion
  ) {
    stop(
      paste(
        "Revisar puesto:",
        fila$equipo,
        fila$temporada
      )
    )
  }
  
  tibble(
    id_equipo = fila$id_equipo,
    equipo = fila$equipo,
    temporada = fila$temporada,
    categoria = fila$categoria,
    posicion = referencia$puesto,
    participantes = nrow(equipos),
    partidos_jugados = referencia$partidos_jugados,
    url_temporada = fila$url_temporada,
    url_clasificacion = url_clasificacion,
    fecha_consulta = Sys.Date()
  )
}

participantes <- bind_rows(
  lapply(seq_len(nrow(entradas)), function(i) {
    extraer_participantes(entradas[i, ])
  })
)

stopifnot(
  nrow(participantes) == 28L,
  anyDuplicated(
    participantes |> select(id_equipo, temporada)
  ) == 0L,
  all(participantes$posicion <= participantes$participantes)
)

print(participantes, n = Inf, width = Inf)

dir.create(
  "data/raw",
  recursive = TRUE,
  showWarnings = FALSE
)

write_csv(
  participantes,
  "data/raw/participantes_trayectorias.csv"
)