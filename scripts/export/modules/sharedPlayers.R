build_shared_players <- function() {
  load_table <- function(name) {
    data <- readr::read_csv(
      file.path("data/analysis", paste0(name, ".csv")),
      col_types = readr::cols(.default = readr::col_character())
    )
    stopifnot(nrow(readr::problems(data)) == 0L)
    data
  }
  players <- load_table("participantes_ambos")
  labels <- load_table("rotulos_jugadores")
  goals <- load_table("ranking_goleadores")
  stopifnot(
    nrow(players) == 25L,
    !anyDuplicated(players$id_jugador),
    !anyDuplicated(goals[c("id_jugador", "equipo_autor")]),
    all(as.integer(goals$goles) > 0L)
  )
  totals <- goals |>
    dplyr::group_by(id_jugador) |>
    dplyr::summarise(
      zg = sum(as.integer(goles[equipo_autor == "Zaragoza"])),
      bg = sum(as.integer(goles[equipo_autor == "Barcelona"])),
      .groups = "drop"
    )
  result <- players |>
    dplyr::left_join(
      dplyr::select(labels, id_jugador, nombre_visible),
      by = "id_jugador", relationship = "one-to-one"
    ) |>
    dplyr::left_join(totals, by = "id_jugador", relationship = "one-to-one") |>
    dplyr::transmute(
      id = id_jugador,
      name = nombre_visible,
      zMatches = as.integer(partidos_zaragoza),
      bMatches = as.integer(partidos_barcelona),
      total = as.integer(partidos_totales),
      zGoals = dplyr::coalesce(zg, 0L),
      bGoals = dplyr::coalesce(bg, 0L)
    ) |>
    dplyr::arrange(dplyr::desc(total), name)
  games <- load_table("historico_partidos")
  apps <- readr::read_csv("data/clean/participaciones.csv",
    col_types = readr::cols(.default = readr::col_character(), jugo = readr::col_logical()))
  stopifnot(!nrow(readr::problems(apps)))
  format_years <- function(dates) {
    years <- sort(unique(as.integer(substr(dates, 1, 4))))
    stopifnot(!anyNA(dates), length(years) > 0L)
    groups <- split(years, cumsum(c(TRUE, diff(years) > 1L)))
    paste(vapply(groups, function(x) {
      paste(unique(range(x)), collapse = "–")
    }, character(1)), collapse = ", ")
  }
  periods <- apps |>
    dplyr::filter(jugo, id_jugador %in% result$id) |>
    dplyr::left_join(dplyr::select(games, id_partido, fecha), by = "id_partido",
                     relationship = "many-to-one") |>
    dplyr::group_by(id_jugador, equipo) |>
    dplyr::summarise(
      count = dplyr::n(),
      years = format_years(fecha),
      .groups = "drop"
    )
  stopifnot(nrow(periods) == 50L, !anyNA(periods), !any(grepl("NA", periods$years)))
  for (club in c("Zaragoza","Barcelona")) {
    side <- periods[periods$equipo == club, ]
    side <- side[match(result$id, side$id_jugador), ]
    prefix <- if (club == "Zaragoza") "z" else "b"
    stopifnot(all(side$count == result[[paste0(prefix,"Matches")]]))
    result[[paste0(prefix,"Years")]] <- side$years
  }
  result$name[result$id == "486"] <- "Dani García Lara"
  both <- result$zGoals > 0L & result$bGoals > 0L
  stopifnot(
    !anyNA(result), all(nzchar(result$name)),
    all(result$zMatches > 0L & result$bMatches > 0L),
    all(result$total == result$zMatches + result$bMatches),
    result$id[1] == "2591", result$total[1] == 22L,
    setequal(result$id[both], c("2933","3012","554","8378","944"))
  )
  result
}
