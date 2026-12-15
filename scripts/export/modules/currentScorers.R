build_current_scorers <- function(config) {
  read_goals <- function(file) {
    x <- readr::read_csv(
      file.path("data/analysis", file),
      col_types = readr::cols(
        .default = readr::col_character(),
        goles = readr::col_integer(),
        fecha_corte = readr::col_date()
      )
    )
    stopifnot(
      nrow(readr::problems(x)) == 0L,
      all(x$fecha_corte == config$cutoff_date),
      setequal(x$equipo, c("Barcelona","Zaragoza")),
      !anyNA(x$id_jugador), all(x$goles >= 0L)
    )
    x
  }
  ranking <- read_goals("ranking_goleadores_actualidad.csv")
  detail <- read_goals("goleadores_actualidad_competiciones.csv")
  stopifnot(
    !anyDuplicated(ranking[c("equipo","id_jugador")]),
    !anyDuplicated(detail[c("equipo","id_jugador","competicion_normalizada")]),
    all(detail$competicion_normalizada %in% c(
      "Primera División", "Primera Federación", "Copa del Rey", "Liga de Campeones"
    ))
  )
  split_goals <- detail |>
    dplyr::group_by(equipo,id_jugador) |>
    dplyr::summarise(
      league = sum(goles[competicion_normalizada %in% c("Primera División","Primera Federación")]),
      cup = sum(goles[competicion_normalizada == "Copa del Rey"]),
      europe = sum(goles[competicion_normalizada == "Liga de Campeones"]),
      .groups = "drop"
    )
  joined <- dplyr::full_join(
    ranking, split_goals, by = c("equipo","id_jugador"), relationship = "one-to-one"
  )
  stopifnot(all(joined$goles == joined$league + joined$cup + joined$europe))
  result <- joined |>
    dplyr::group_by(equipo) |>
    dplyr::slice_max(goles,n = 3L,with_ties = TRUE) |>
    dplyr::ungroup() |>
    dplyr::transmute(
      clubId = ifelse(equipo == "Zaragoza",config$clubs[["zaragoza"]],config$clubs[["barcelona"]]),
      playerId = id_jugador, name = nombres_fuente,
      goals = goles, league, cup, europe,
      cutoffDate = format(fecha_corte,"%Y-%m-%d")
    ) |>
    dplyr::arrange(clubId,dplyr::desc(goals),name)
  stopifnot(!anyNA(result), all(table(result$clubId) >= 3L), all(result$goals > 0L))
  result
}
