build_trajectories <- function(config, report) {
  clubs <- report$clubs

  trajectory_data <- read_csv(
    "data/clean/trayectorias_grafico.csv",
    col_types = cols(
      .default = col_character(),
      anio_inicio = col_integer(),
      posicion = col_integer(),
      participantes = col_integer(),
      fecha_corte = col_date()
    )
  )

  if (nrow(problems(trajectory_data)) > 0L) {
    stop("Parsing errors in the trajectory dataset.")
  }

  trajectories <- trajectory_data |>
    transmute(
      clubId = id_equipo,
      season = temporada,
      startYear = anio_inicio,
      division = categoria,
      position = posicion,
      teamCount = participantes,
      group = grupo,
      status = estado,
      cutoffDate = format(fecha_corte, "%Y-%m-%d")
    ) |>
    arrange(clubId, startYear)

  required_fields <- c(
    "clubId",
    "season",
    "startYear",
    "division",
    "position",
    "teamCount",
    "status"
  )

  if (anyNA(trajectories[required_fields])) {
    stop("Missing required trajectory values.")
  }

  if (anyDuplicated(trajectories[c("clubId", "season")]) > 0L) {
    stop("Duplicated club and season combinations.")
  }

  if (!setequal(trajectories$clubId, clubs$id)) {
    stop("Unknown or missing clubs in the trajectory dataset.")
  }

  if (!all(trajectories$status %in% c("final", "provisional"))) {
    stop("Unknown trajectory status.")
  }

  if (!all(trajectories$division %in% c(
    "Primera División",
    "Segunda División",
    "Primera Federación"
  ))) {
    stop("Unknown football division.")
  }

  if (any(trajectories$teamCount < 2L) ||
      any(trajectories$position < 1L) ||
      any(trajectories$position > trajectories$teamCount)) {
    stop("Invalid league positions or team counts.")
  }

  expected_seasons <- sprintf(
    "%d-%02d",
    trajectories$startYear,
    (trajectories$startYear + 1L) %% 100L
  )

  if (any(trajectories$season != expected_seasons)) {
    stop("Inconsistent season labels and start years.")
  }

  if (any(
    trajectories$division == "Primera Federación" &
    is.na(trajectories$group)
  )) {
    stop("Missing group for Primera Federación.")
  }

  if (any(
    trajectories$status == "final" &
    !is.na(trajectories$cutoffDate)
  )) {
    stop("Final standings must not have a provisional cutoff date.")
  }

  provisional_trajectories <- trajectories |>
    filter(status == "provisional")

  if (nrow(provisional_trajectories) != nrow(clubs) ||
      !setequal(provisional_trajectories$clubId, clubs$id)) {
    stop("Expected one provisional standing per club.")
  }

  if (anyNA(provisional_trajectories$cutoffDate) ||
      n_distinct(provisional_trajectories$cutoffDate) != 1L) {
    stop("Missing or inconsistent provisional cutoff dates.")
  }

  if (any(
    provisional_trajectories$startYear != max(trajectories$startYear)
  )) {
    stop("Provisional standings must belong to the latest season.")
  }

  expected_years <- seq.int(
    year(config$last_meeting) - 1L,
    year(config$next_meeting)
  )

  complete_trajectories <- trajectories |>
    group_by(clubId) |>
    summarise(
      complete = setequal(startYear, expected_years),
      .groups = "drop"
    )

  if (!all(complete_trajectories$complete)) {
    stop("Incomplete season coverage in club trajectories.")
  }

  trajectories
}

build_milestones <- function(trajectories) {
  milestone_data <- read_csv(
    "data/manual/hitos_trayectorias.csv",
    col_types = cols(
      .default = col_character(),
      fecha = col_date(),
      fecha_revision_fuentes = col_date()
    )
  )

  if (nrow(problems(milestone_data)) > 0L) {
    stop("Parsing errors in the milestone dataset.")
  }

  milestones <- milestone_data |>
    transmute(
      id = id_hito,
      clubId = id_equipo,
      date = format(fecha, "%Y-%m-%d"),
      season = temporada,
      category = case_when(
        grupo_hito == "deportivo" ~ "sport",
        grupo_hito == "personas" ~ "people",
        grupo_hito == "institucional" ~ "institutional",
        .default = NA_character_
      ),
      kind = tipo,
      display = case_when(
        uso_previsto == "anotacion_y_consulta" ~ "annotation",
        uso_previsto == "consulta" ~ "detail",
        .default = NA_character_
      ),
      sourceUrl = url_fuente
    ) |>
    arrange(date, clubId, id)

  if (nrow(milestones) != 41L) {
    stop("Unexpected number of milestones.")
  }

  if (anyNA(milestones)) {
    stop("Missing required milestone values.")
  }

  if (any(vapply(
    milestones,
    function(x) any(!nzchar(trimws(x))),
    logical(1)
  ))) {
    stop("Empty milestone values.")
  }

  if (anyDuplicated(milestones$id) > 0L) {
    stop("Duplicated milestone IDs.")
  }

  if (any(!grepl("^https?://", milestones$sourceUrl))) {
    stop("Invalid milestone source URLs.")
  }

  if (sum(milestones$category == "sport") != 14L ||
      sum(milestones$category == "people") != 12L ||
      sum(milestones$category == "institutional") != 15L) {
    stop("Unexpected milestone category counts.")
  }

  if (any(
    (milestones$category == "sport") !=
      (milestones$display == "annotation")
  )) {
    stop("Inconsistent milestone display rules.")
  }

  unmatched_milestones <- milestones |>
    anti_join(
      trajectories |>
        select(clubId, season),
      by = c("clubId", "season")
    )

  if (nrow(unmatched_milestones) > 0L) {
    stop("Milestones without a matching club trajectory.")
  }

  milestones
}
