library(rvest)
library(readr)
library(dplyr)

fecha_corte <- as.Date("2026-12-10")

extraer_clasificacion <- function(
    url,
    competicion,
    grupo,
    club_referencia
) {
  tablas <- read_html(url) |>
    html_table(fill = TRUE)
  
  indices <- which(
    vapply(
      tablas,
      function(tabla) {
        all(
          c("Pts.", "PJ", "PG", "PE", "PP", "GF", "GC") %in%
            names(tabla)
        )
      },
      logical(1)
    )
  )
  
  if (length(indices) != 1L) {
    stop(paste("No se encuentra una única clasificación:", url))
  }
  
  tabla <- tablas[[indices]]
  
  stopifnot(
    ncol(tabla) == 13L,
    identical(
      names(tabla)[5:11],
      c("Pts.", "PJ", "PG", "PE", "PP", "GF", "GC")
    )
  )
  
  clasificacion <- tabla |>
    select(
      puesto = 2,
      equipo = 4,
      puntos = 5,
      partidos_jugados = 6,
      victorias = 7,
      empates = 8,
      derrotas = 9,
      goles_favor = 10,
      goles_contra = 11
    )
  
  stopifnot(
    nrow(clasificacion) == 20L,
    !anyNA(clasificacion),
    n_distinct(clasificacion$equipo) == 20L,
    setequal(clasificacion$puesto, 1:20),
    sum(clasificacion$equipo == club_referencia) == 1L,
    all(clasificacion$partidos_jugados > 0),
    all(
      clasificacion$partidos_jugados ==
        clasificacion$victorias +
        clasificacion$empates +
        clasificacion$derrotas
    ),
    sum(clasificacion$goles_favor) ==
      sum(clasificacion$goles_contra),
    sum(clasificacion$victorias) ==
      sum(clasificacion$derrotas),
    sum(clasificacion$partidos_jugados) %% 2L == 0L,
    sum(clasificacion$empates) %% 2L == 0L
  )
  
  clasificacion |>
    mutate(
      temporada = "2026-27",
      competicion = .env$competicion,
      grupo = .env$grupo,
      club_referencia = .env$club_referencia,
      fecha_corte = .env$fecha_corte,
      fecha_consulta = Sys.Date(),
      url_fuente = .env$url
    )
}

clasificacion_barcelona <- extraer_clasificacion(
  url = "https://www.bdfutbol.com/es/t/t2026-27.html",
  competicion = "Primera División",
  grupo = NA_character_,
  club_referencia = "Barcelona"
)

Sys.sleep(2)

clasificacion_zaragoza <- extraer_clasificacion(
  url = "https://www.bdfutbol.com/es/t/t2026-271rf2.html",
  competicion = "Primera Federación",
  grupo = "2",
  club_referencia = "Zaragoza"
)

clasificaciones_actuales <- bind_rows(
  clasificacion_barcelona,
  clasificacion_zaragoza
)

write_csv(
  clasificaciones_actuales,
  "data/raw/clasificaciones_actuales.csv"
)

print(
  clasificaciones_actuales |>
    filter(equipo == club_referencia),
  n = Inf,
  width = Inf
)