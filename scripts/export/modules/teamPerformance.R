performance_rows <- function(x, config, date) {
  groups <- c("Primera División", "Segunda División", "Primera Federación 1", "Primera Federación 2")
  result <- x |>
    dplyr::transmute(
      id = id_equipo, name = equipo,
      league = ifelse(is.na(grupo) | grupo == "", competicion, paste(competicion, grupo)),
      played = partidos_jugados, points = puntos,
      scored = goles_favor, conceded = goles_contra,
      asOf = format(date, "%Y-%m-%d")
    ) |>
    dplyr::arrange(name)
  stopifnot(
    nrow(result) == 82L, !anyNA(result), !anyDuplicated(result$id),
    all(config$clubs %in% result$id), all(x$temporada == config$season),
    all(table(factor(result$league, levels = groups)) == c(20L,22L,20L,20L)),
    all(result$played > 0L), all(result$points >= 0L),
    all(result$points <= 3L * result$played),
    all(result$scored >= 0L), all(result$conceded >= 0L)
  )
  result
}

build_team_performance <- function(config) {
  path <- "data/analysis/rendimiento_equipos.csv"
  if (!file.exists(path)) stop("Run analysis 18 with synchronized standings first.")
  x <- readr::read_csv(path, col_types = readr::cols(
    .default = readr::col_character(), partidos_jugados = readr::col_integer(),
    puntos = readr::col_integer(), goles_favor = readr::col_integer(),
    goles_contra = readr::col_integer(), fecha_corte = readr::col_date()
  ))
  stopifnot(nrow(readr::problems(x)) == 0L, all(x$fecha_corte == config$cutoff_date))
  result <- performance_rows(x, config, config$cutoff_date)
  games <- readr::read_csv("data/clean/actualidad.csv",col_types = readr::cols(
    .default = readr::col_character(), goles_favor = readr::col_integer(),
    goles_contra = readr::col_integer(), fecha_corte = readr::col_date()
  ))
  stopifnot(!nrow(readr::problems(games)), all(games$fecha_corte == config$cutoff_date))
  for (club in config$clubs) {
    row <- result[result$id == club, ]
    g <- games[games$equipo == row$name & games$competicion == "Liga", ]
    stopifnot(nrow(g) == row$played, sum(g$goles_favor) == row$scored,
              sum(g$goles_contra) == row$conceded,
              3L * sum(g$resultado == "Victoria") + sum(g$resultado == "Empate") == row$points)
  }
  result
}
