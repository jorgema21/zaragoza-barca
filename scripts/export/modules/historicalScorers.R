build_historical_scorers <- function() {
  scores <- readr::read_csv(
    "data/analysis/ranking_goleadores.csv",
    col_types = readr::cols(
      .default = readr::col_character(),
      goles = readr::col_integer(),
      partidos_con_gol = readr::col_integer()
    )
  )
  labels <- readr::read_csv(
    "data/analysis/rotulos_jugadores.csv",
    col_types = readr::cols(.default = readr::col_character())
  )
  stopifnot(
    !nrow(readr::problems(scores)), !nrow(readr::problems(labels)),
    !anyDuplicated(scores[c("equipo_autor", "id_jugador")]),
    !anyDuplicated(labels$id_jugador),
    setequal(scores$equipo_autor, c("Barcelona", "Zaragoza")),
    all(scores$goles >= scores$partidos_con_gol),
    all(scores$partidos_con_gol > 0L)
  )
  events <- readr::read_csv("data/clean/goles.csv",
    col_types = readr::cols(.default = readr::col_character(), es_propia_puerta = readr::col_logical()))
  games <- readr::read_csv("data/analysis/historico_partidos.csv",
    col_types = readr::cols(.default = readr::col_character(), fecha = readr::col_date()))
  stopifnot(!nrow(readr::problems(events)), !nrow(readr::problems(games)),
            !anyNA(events$es_propia_puerta), !anyNA(games$fecha))
  years <- events |>
    dplyr::filter(!es_propia_puerta) |>
    dplyr::left_join(dplyr::select(games, id_partido, fecha),
                     by = "id_partido", relationship = "many-to-one") |>
    dplyr::group_by(equipo_autor, id_jugador) |>
    dplyr::summarise(
      firstYear = as.integer(format(min(fecha), "%Y")),
      lastYear = as.integer(format(max(fecha), "%Y")),
      goles = dplyr::n(),
      partidos_con_gol = dplyr::n_distinct(id_partido),
      .groups = "drop"
    )
  scores <- dplyr::left_join(scores, years,
    by = c("equipo_autor", "id_jugador", "goles", "partidos_con_gol"),
    relationship = "one-to-one")
  leaders <- scores |>
    dplyr::group_by(equipo_autor) |>
    dplyr::slice_max(goles, n = 10, with_ties = TRUE) |>
    dplyr::ungroup() |>
    dplyr::left_join(labels, by = "id_jugador", relationship = "many-to-one") |>
    dplyr::transmute(
      clubId = ifelse(equipo_autor == "Zaragoza", "39", "1"),
      playerId = id_jugador,
      name = nombre_visible,
      goals = goles,
      scoringMatches = partidos_con_gol, firstYear, lastYear
    ) |>
    dplyr::arrange(clubId, dplyr::desc(goals), name)
  stopifnot(!anyNA(leaders), all(nzchar(leaders$name)), all(table(leaders$clubId) >= 10L))
  leaders
}
