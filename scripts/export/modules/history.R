build_history <- function(config) {
  read_history <- function(name) {
    rows <- readr::read_csv(
      file.path("data/analysis", paste0(name, ".csv")),
      col_types = readr::cols(.default = readr::col_character())
    )
    stopifnot(nrow(readr::problems(rows)) == 0L)
    rows
  }

  club_ids <- c(
    Zaragoza = config$clubs[["zaragoza"]],
    Barcelona = config$clubs[["barcelona"]]
  )
  club_id <- function(x) {
    stopifnot(all(x %in% names(club_ids)))
    unname(club_ids[x])
  }

  matches <- read_history("historico_partidos") |>
    dplyr::transmute(
      id = id_partido,
      date = fecha,
      season = temporada,
      competition = competicion_normalizada,
      round = ronda,
      homeClubId = club_id(local),
      awayClubId = club_id(visitante),
      homeGoals = as.integer(goles_local),
      awayGoals = as.integer(goles_visitante)
    ) |>
    dplyr::arrange(date, id)

  stopifnot(
    nrow(matches) == 144L, !anyNA(matches),
    !anyDuplicated(matches$id), !anyNA(as.Date(matches$date)),
    all(matches$homeClubId != matches$awayClubId),
    all(matches$homeGoals >= 0L), all(matches$awayGoals >= 0L),
    tail(matches$id, 1L) == "27328",
    as.Date(tail(matches$date, 1L)) == config$last_meeting
  )

  end_year <- as.integer(substr(matches$season, 1, 4)) + 1L
  stopifnot(all(matches$season == sprintf("%d-%02d", end_year - 1L, end_year %% 100L)))

  calendar <- matches |>
    dplyr::transmute(matchId = id, endYear = .env$end_year) |>
    dplyr::group_by(endYear) |>
    dplyr::mutate(cellOrder = dplyr::row_number(), cellCount = dplyr::n()) |>
    dplyr::ungroup()

  stopifnot(
    dplyr::n_distinct(calendar$endYear) == 59L,
    min(calendar$endYear) == 1940L, max(calendar$endYear) == 2013L,
    max(calendar$cellCount) == 6L
  )

  z_home <- matches$homeClubId == club_ids[["Zaragoza"]]
  zg <- ifelse(z_home, matches$homeGoals, matches$awayGoals)
  bg <- ifelse(z_home, matches$awayGoals, matches$homeGoals)
  cup <- matches$competition == "Copa del Rey"
  stopifnot(
    sum(zg > bg) == 34L, sum(zg == bg) == 31L, sum(zg < bg) == 79L,
    sum(cup) == 22L, sum(cup & zg > bg) == 9L, sum(cup & zg < bg) == 9L
  )

  links <- read_history("partidos_por_cruce")
  stopifnot(
    !anyDuplicated(links$id_partido),
    setequal(links$id_partido, matches$id[matches$competition != "Primera División"])
  )
  ties <- read_history("cruces") |>
    dplyr::transmute(
      id = id_cruce, season = temporada, competition = competicion_normalizada,
      stage = fase, winnerClubId = club_id(ganador_cruce),
      zaragozaGoals = as.integer(goles_zaragoza),
      barcelonaGoals = as.integer(goles_barcelona),
      matchCount = as.integer(partidos)
    )
  stopifnot(
    nrow(ties) == 14L, !anyDuplicated(ties$id), !anyNA(ties),
    setequal(ties$id, links$id_cruce)
  )
  ties$matchIds <- lapply(seq_len(nrow(ties)), function(i) {
    ids <- links$id_partido[links$id_cruce == ties$id[i]]
    idx <- which(matches$id %in% ids)
    stopifnot(
      length(idx) == ties$matchCount[i],
      all(matches$season[idx] == ties$season[i]),
      all(matches$competition[idx] == ties$competition[i]),
      sum(zg[idx]) == ties$zaragozaGoals[i],
      sum(bg[idx]) == ties$barcelonaGoals[i]
    )
    I(matches$id[idx])
  })
  winners <- ties$winnerClubId[ties$competition == "Copa del Rey"]
  stopifnot(length(winners) == 12L, sum(winners == club_ids[["Zaragoza"]]) == 7L)

  runs <- read_history("partidos_por_racha")
  streaks <- read_history("rachas_destacadas") |>
    dplyr::transmute(
      id = id_racha, clubId = club_id(equipo),
      kind = dplyr::recode(tipo, sin_perder = "unbeaten", victorias = "wins",
                           .default = NA_character_),
      startDate = inicio, endDate = fin, matchCount = as.integer(partidos)
    )
  stopifnot(
    nrow(streaks) == 4L, !anyNA(streaks), !anyDuplicated(streaks$id),
    setequal(streaks$id, runs$id_racha)
  )
  streaks$matchIds <- lapply(seq_len(nrow(streaks)), function(i) {
    rows <- runs[runs$id_racha == streaks$id[i], ]
    idx <- which(matches$date >= streaks$startDate[i] & matches$date <= streaks$endDate[i])
    margin <- if (streaks$clubId[i] == club_ids[["Zaragoza"]]) zg - bg else bg - zg
    stopifnot(
      length(idx) == streaks$matchCount[i],
      identical(matches$id[idx], rows$id_partido[order(as.integer(rows$orden_racha))]),
      all(margin[idx] >= as.integer(streaks$kind[i] == "wins"))
    )
    I(matches$id[idx])
  })

  list(matches = matches, calendar = calendar, ties = ties, streaks = streaks)
}
