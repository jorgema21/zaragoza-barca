build_report <- function(config) {
  historical_matches <- read_csv(
    "data/analysis/historico_partidos.csv",
    col_types = cols(
      .default = col_character(),
      fecha = col_date(),
      goles_local = col_integer(),
      goles_visitante = col_integer()
    )
  )

  meeting_interval <- read_csv(
    "data/analysis/intervalo_reencuentro.csv",
    col_types = cols(
      ultimo_cruce = col_date(),
      cruce_previsto = col_date(),
      dias_entre_fechas = col_integer()
    )
  )

  clubs <- tibble(
    id = unname(config$clubs[c("zaragoza", "barcelona")]),
    source_name = c("Zaragoza", "Barcelona"),
    name = c("Real Zaragoza", "FC Barcelona")
  )

  if (nrow(historical_matches) == 0L) {
    stop("The historical match dataset is empty.")
  }

  if (anyNA(historical_matches$id_partido) ||
      anyDuplicated(historical_matches$id_partido) > 0L) {
    stop("Missing or duplicated historical match IDs.")
  }

  if (anyNA(historical_matches$fecha)) {
    stop("Missing historical match dates.")
  }

  if (nrow(meeting_interval) != 1L || anyNA(meeting_interval)) {
    stop("The meeting interval must contain one complete record.")
  }

  last_meeting <- historical_matches |>
    filter(fecha == max(fecha))

  if (nrow(last_meeting) != 1L) {
    stop("Expected exactly one latest historical match.")
  }

  if (last_meeting$fecha != meeting_interval$ultimo_cruce) {
    stop("The latest historical match does not match the meeting interval.")
  }

  if (meeting_interval$cruce_previsto <= last_meeting$fecha) {
    stop("The next meeting must take place after the last meeting.")
  }

  if (anyNA(last_meeting[c("goles_local", "goles_visitante")]) ||
      last_meeting$goles_local < 0L ||
      last_meeting$goles_visitante < 0L) {
    stop("Invalid score in the latest historical match.")
  }

  home_club_id <- clubs$id[match(last_meeting$local, clubs$source_name)]
  away_club_id <- clubs$id[match(last_meeting$visitante, clubs$source_name)]

  if (is.na(home_club_id) ||
      is.na(away_club_id) ||
      home_club_id == away_club_id) {
    stop("Invalid clubs in the latest historical match.")
  }

  elapsed_interval <- interval(
    last_meeting$fecha,
    meeting_interval$cruce_previsto
  )

  elapsed_days <- as.integer(
    meeting_interval$cruce_previsto - last_meeting$fecha
  )

  if (elapsed_days != meeting_interval$dias_entre_fechas) {
    stop("Inconsistent elapsed days between meetings.")
  }

  report <- list(
    clubs = clubs |>
      select(id, name),
    lastMeeting = list(
      id = last_meeting$id_partido,
      date = format(last_meeting$fecha, "%Y-%m-%d"),
      homeClubId = home_club_id,
      awayClubId = away_club_id,
      homeGoals = last_meeting$goles_local,
      awayGoals = last_meeting$goles_visitante
    ),
    nextMeeting = list(
      date = format(meeting_interval$cruce_previsto, "%Y-%m-%d")
    ),
    elapsed = list(
      days = meeting_interval$dias_entre_fechas,
      months = as.integer(elapsed_interval %/% months(1)),
      years = as.integer(elapsed_interval %/% years(1))
    )
  )


  if (last_meeting$fecha != config$last_meeting ||
      meeting_interval$cruce_previsto != config$next_meeting) {
    stop("Meeting dates do not match report configuration.")
  }

  report
}
