build_current_form <- function(config) {
  games <- readr::read_csv(
    "data/clean/actualidad.csv",
    col_types = readr::cols(
      .default = readr::col_character(),
      fecha = readr::col_date(),
      fecha_corte = readr::col_date(),
      goles_local = readr::col_integer(),
      goles_visitante = readr::col_integer()
    )
  )
  stopifnot(
    nrow(readr::problems(games)) == 0L,
    all(games$fecha_corte == config$cutoff_date),
    all(games$fecha <= config$cutoff_date),
    all(games$temporada == config$season),
    setequal(games$equipo, c("Barcelona","Zaragoza")),
    all(games$equipo == games$local | games$equipo == games$visitante),
    all(games$goles_local >= 0L & games$goles_visitante >= 0L),
    !anyDuplicated(games[c("equipo","fecha")])
  )
  form <- games |>
    dplyr::group_by(equipo) |>
    dplyr::slice_max(fecha, n = 5L, with_ties = FALSE) |>
    dplyr::ungroup() |>
    dplyr::arrange(equipo, dplyr::desc(fecha)) |>
    dplyr::transmute(
      clubId = ifelse(equipo == "Zaragoza", config$clubs[["zaragoza"]], config$clubs[["barcelona"]]),
      date = format(fecha, "%Y-%m-%d"),
      competition = competicion_normalizada,
      home = local,
      away = visitante,
      homeGoals = goles_local,
      awayGoals = goles_visitante,
      atHome = equipo == local
    )
  stopifnot(
    !anyNA(form), nrow(form) == 10L,
    all(table(form$clubId) == 5L),
    all(form$competition %in% c("Primera División", "Primera Federación", "Copa del Rey", "Liga de Campeones"))
  )
  form
}
