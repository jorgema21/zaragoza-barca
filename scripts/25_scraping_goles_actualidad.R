library(rvest)
library(readr)
library(dplyr)
library(purrr)
library(stringr)
library(tibble)

actualidad <- read_csv(
  "data/clean/actualidad.csv",
  col_types = cols(
    .default = col_character(),
    fecha = col_date(),
    fecha_corte = col_date(),
    goles_local = col_integer(),
    goles_visitante = col_integer()
  )
)

stopifnot(
  n_distinct(actualidad$fecha_corte) == 1L,
  !anyNA(actualidad$fecha_corte),
  all(actualidad$fecha <= actualidad$fecha_corte)
)

pendientes <- actualidad |>
  filter(
    is.na(url_partido) |
      !nzchar(trimws(url_partido))
  )

fichas <- actualidad |>
  filter(
    !is.na(url_partido),
    nzchar(trimws(url_partido))
  ) |>
  select(
    fecha, fecha_corte, local, visitante,
    goles_local, goles_visitante, url_partido
  ) |>
  distinct() |>
  mutate(
    id_partido = str_extract(
      url_partido,
      "(?<=id=)[0-9]+"
    )
  )

stopifnot(
  nrow(fichas) > 0L,
  !anyNA(fichas$id_partido),
  anyDuplicated(fichas$id_partido) == 0L
)

plantilla_goles <- tibble(
  id_jugador = character(),
  jugador_original = character(),
  equipo_autor = character(),
  codigo = character(),
  minuto_original = character()
)

extraer_goles <- function(url, local, visitante) {
  Sys.sleep(2)
  
  tablas <- read_html(url) |>
    html_elements("table.taula_estil")
  
  tablas <- tablas[
    !map_lgl(
      tablas,
      function(tabla) {
        length(html_elements(tabla, "tr.entren")) > 0L
      }
    )
  ]
  
  if (!length(tablas) %in% c(2L, 4L)) {
    stop("Número inesperado de tablas de jugadores.")
  }
  
  goles <- map(
    seq_along(tablas),
    function(i) {
      equipo <- if (i %% 2L == 1L) local else visitante
      
      filas <- tablas[[i]] |>
        html_elements("tr") |>
        keep(
          function(fila) {
            length(
              html_elements(fila, "td:nth-child(4) a")
            ) > 0L
          }
        )
      
      map(
        filas,
        function(fila) {
          enlace <- fila |>
            html_element("td:nth-child(4) a")
          
          eventos <- fila |>
            html_elements("div.cosa")
          
          codigos <- eventos |>
            html_element("div") |>
            html_attr("class")
          
          seleccion <- which(
            codigos %in% c("G", "GP", "GPP")
          )
          
          if (length(seleccion) == 0L) {
            return(plantilla_goles)
          }
          
          tibble(
            id_jugador = rep(
              str_extract(
                html_attr(enlace, "href"),
                "(?<=/j)[0-9]+"
              ),
              length(seleccion)
            ),
            jugador_original = rep(
              html_text2(enlace),
              length(seleccion)
            ),
            equipo_autor = rep(
              equipo,
              length(seleccion)
            ),
            codigo = codigos[seleccion],
            minuto_original = html_text2(
              eventos[seleccion]
            )
          )
        }
      ) |>
        list_rbind(ptype = plantilla_goles)
    }
  ) |>
    list_rbind(ptype = plantilla_goles) |>
    mutate(
      es_penalti = codigo == "GP",
      es_propia_puerta = codigo == "GPP",
      equipo_beneficiado = case_when(
        !es_propia_puerta ~ equipo_autor,
        equipo_autor == local ~ visitante,
        equipo_autor == visitante ~ local
      )
    )
  
  stopifnot(
    !anyNA(goles$id_jugador),
    !anyNA(goles$equipo_beneficiado),
    !anyNA(goles$minuto_original),
    all(goles$jugador_original != ""),
    all(
      grepl(
        "^[0-9]+(\\+[0-9]+)?$",
        goles$minuto_original
      )
    )
  )
  
  goles
}

extraer_seguro <- safely(extraer_goles)

resultados <- pmap(
  fichas |>
    select(url = url_partido, local, visitante),
  extraer_seguro,
  .progress = TRUE
)

registro <- fichas |>
  mutate(
    correcto = map_lgl(
      resultados,
      function(x) is.null(x$error)
    ),
    mensaje_error = map_chr(
      resultados,
      function(x) {
        if (is.null(x$error)) {
          NA_character_
        } else {
          conditionMessage(x$error)
        }
      }
    ),
    fecha_extraccion = Sys.Date()
  )

dir.create(
  "data/raw",
  recursive = TRUE,
  showWarnings = FALSE
)

write_csv(
  registro,
  "data/raw/registro_fichas_actualidad.csv"
)

write_csv(
  pendientes,
  "data/raw/partidos_sin_ficha_actualidad.csv"
)

if (!all(registro$correcto)) {
  print(
    registro |> filter(!correcto),
    n = Inf,
    width = Inf
  )
  
  stop("Hay fichas con errores. Revisa el registro.")
}

goles_actualidad <- map(
  seq_len(nrow(fichas)),
  function(i) {
    resultados[[i]]$result |>
      mutate(
        id_partido = fichas$id_partido[[i]],
        url_partido = fichas$url_partido[[i]],
        fecha = fichas$fecha[[i]],
        fecha_corte = fichas$fecha_corte[[i]],
        local = fichas$local[[i]],
        visitante = fichas$visitante[[i]]
      )
  }
) |>
  list_rbind()

reconstruidos <- goles_actualidad |>
  group_by(id_partido) |>
  summarise(
    reconstruidos_local = sum(
      equipo_beneficiado == local
    ),
    reconstruidos_visitante = sum(
      equipo_beneficiado == visitante
    ),
    .groups = "drop"
  )

control <- fichas |>
  left_join(
    reconstruidos,
    by = "id_partido",
    relationship = "one-to-one"
  ) |>
  mutate(
    reconstruidos_local = coalesce(
      reconstruidos_local, 0L
    ),
    reconstruidos_visitante = coalesce(
      reconstruidos_visitante, 0L
    ),
    coincide = goles_local == reconstruidos_local &
      goles_visitante == reconstruidos_visitante
  )

write_csv(
  control,
  "data/raw/control_goles_actualidad.csv"
)

if (!all(control$coincide)) {
  print(
    control |> filter(!coincide),
    n = Inf,
    width = Inf
  )
  
  stop("Hay marcadores que no coinciden con los goles extraídos.")
}

write_csv(
  goles_actualidad,
  "data/raw/goles_actualidad_bdfutbol.csv"
)

control |>
  summarise(
    fichas = n(),
    marcadores_correctos = sum(coincide)
  ) |>
  print()

goles_actualidad |>
  count(codigo, name = "goles") |>
  print(n = Inf)

pendientes |>
  select(
    equipo, fecha, local, visitante,
    goles_local, goles_visitante
  ) |>
  print(n = Inf, width = Inf)
