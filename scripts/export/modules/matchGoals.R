build_match_goals <- function(matches) {
  raw <- readr::read_csv(
    "data/clean/goles.csv",
    col_types = readr::cols(
      .default = readr::col_character(),
      orden_gol = readr::col_integer(),
      es_penalti = readr::col_logical(),
      es_propia_puerta = readr::col_logical()
    )
  )
  stopifnot(
    nrow(readr::problems(raw)) == 0L,
    nrow(raw) == 491L,
    all(raw$id_partido %in% matches$id),
    all(raw$equipo_beneficiado == raw$local | raw$equipo_beneficiado == raw$visitante),
    all(raw$es_propia_puerta == (raw$equipo_autor != raw$equipo_beneficiado))
  )
  goals <- raw |>
    dplyr::transmute(
      matchId = id_partido,
      goalOrder = orden_gol,
      player = jugador_original,
      minute = minuto_original,
      home = equipo_beneficiado == local,
      penalty = es_penalti,
      ownGoal = es_propia_puerta
    ) |>
    dplyr::arrange(matchId, goalOrder)
  stopifnot(!anyNA(goals), !anyDuplicated(goals[c("matchId","goalOrder")]))
  for (i in seq_len(nrow(matches))) {
    rows <- goals[goals$matchId == matches$id[i], ]
    stopifnot(
      identical(rows$goalOrder, seq_len(nrow(rows))),
      sum(rows$home) == matches$homeGoals[i],
      sum(!rows$home) == matches$awayGoals[i]
    )
  }
  goals
}
