library(rvest)
library(readr)
library(dplyr)

source("scripts/config/report.R")

season <- report_config$season

standings_sources <- tibble(
  competition = c(
    "Primera División",
    "Segunda División",
    "Primera Federación",
    "Primera Federación"
  ),
  group = c(
    NA_character_,
    NA_character_,
    "1",
    "2"
  ),
  expected_teams = c(20L, 22L, 20L, 20L),
  reference_club = c(
    "Barcelona",
    NA_character_,
    NA_character_,
    "Zaragoza"
  ),
  reference_id = c(
    report_config$clubs[["barcelona"]],
    NA_character_,
    NA_character_,
    report_config$clubs[["zaragoza"]]
  ),
  expected_title = c(
    "Primera División",
    "Segunda División",
    "1ª RFEF Grupo I",
    "1ª RFEF Grupo II"
  ),
  url = paste0(
    "https://www.bdfutbol.com/es/t/t",
    season,
    c("", "2a", "1rf1", "1rf2"),
    ".html"
  )
)

extract_standings <- function(
    url,
    competition,
    group,
    expected_teams,
    reference_club,
    reference_id,
    expected_title,
    season
) {
  page <- read_html(url)

  page_title <- page |>
    html_element("title") |>
    html_text2()

  if (is.na(page_title) ||
      !grepl(
        paste(expected_title, season),
        page_title,
        fixed = TRUE
      )) {
    stop("Unexpected competition or season: ", url)
  }

  table_nodes <- page |>
    html_elements("table")

  tables <- table_nodes |>
    html_table(fill = TRUE)

  required_columns <- c(
    "Pts.", "PJ", "PG", "PE", "PP", "GF", "GC"
  )

  indices <- which(
    vapply(
      tables,
      function(table) {
        all(required_columns %in% names(table))
      },
      logical(1)
    )
  )

  if (length(indices) != 1L) {
    stop("Expected exactly one standings table: ", url)
  }

  table <- tables[[indices]]
  table_node <- table_nodes[[indices]]

  if (ncol(table) != 13L ||
      !identical(names(table)[5:11], required_columns)) {
    stop("Unexpected standings table structure: ", url)
  }

  rows <- table_node |>
    html_elements("tr[data-ideq]")

  team_ids <- rows |>
    html_attr("data-ideq")

  team_names <- rows |>
    html_element("td:nth-child(4)") |>
    html_text2()

  if (length(team_ids) != expected_teams) {
    stop("Unexpected number of team IDs: ", url)
  }

  if (anyNA(team_ids) ||
      any(!grepl("^[0-9]+$", team_ids))) {
    stop("Invalid team IDs: ", url)
  }

  if (anyDuplicated(team_ids) > 0L) {
    stop("Duplicated team IDs: ", url)
  }

  standings <- table |>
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

  if (nrow(standings) != expected_teams) {
    stop("Unexpected number of teams: ", url)
  }

  if (anyNA(standings)) {
    stop("Missing standings values: ", url)
  }

  if (!identical(team_names, standings$equipo)) {
    stop("Team IDs and standings rows do not match: ", url)
  }

  standings <- standings |>
    mutate(
      id_equipo = team_ids
    )

  if (n_distinct(standings$equipo) != expected_teams ||
      any(!nzchar(trimws(standings$equipo)))) {
    stop("Invalid team names: ", url)
  }

  if (!setequal(standings$puesto, seq_len(expected_teams))) {
    stop("Invalid league positions: ", url)
  }

  if (!is.na(reference_club)) {
    reference_rows <- standings |>
      filter(
        equipo == .env$reference_club,
        id_equipo == .env$reference_id
      )

    if (nrow(reference_rows) != 1L) {
      stop("Invalid reference club: ", reference_club)
    }
  }

  numeric_columns <- standings |>
    select(
      puesto,
      puntos,
      partidos_jugados,
      victorias,
      empates,
      derrotas,
      goles_favor,
      goles_contra
    )

  if (!all(vapply(
    numeric_columns,
    function(x) {
      is.numeric(x) && all(is.finite(x)) && all(x == floor(x))
    },
    logical(1)
  ))) {
    stop("Invalid numeric standings values: ", url)
  }

  if (any(standings$partidos_jugados <= 0L)) {
    stop("Invalid number of matches played: ", url)
  }

  if (any(standings$victorias < 0L) ||
      any(standings$empates < 0L) ||
      any(standings$derrotas < 0L)) {
    stop("Negative match totals: ", url)
  }

  if (any(
    standings$partidos_jugados !=
    standings$victorias +
    standings$empates +
    standings$derrotas
  )) {
    stop("Inconsistent match totals: ", url)
  }

  if (any(standings$goles_favor < 0L) ||
      any(standings$goles_contra < 0L)) {
    stop("Negative goal totals: ", url)
  }

  if (sum(standings$goles_favor) !=
      sum(standings$goles_contra)) {
    stop("Unbalanced goals scored and conceded: ", url)
  }

  if (sum(standings$victorias) !=
      sum(standings$derrotas)) {
    stop("Unbalanced wins and losses: ", url)
  }

  if (sum(standings$partidos_jugados) %% 2L != 0L ||
      sum(standings$empates) %% 2L != 0L) {
    stop("Inconsistent league match totals: ", url)
  }

  points_discrepancies <- standings |>
    filter(puntos != 3L * victorias + empates)

  if (nrow(points_discrepancies) > 0L) {
    warning(
      "Unexpected points totals for: ",
      paste(points_discrepancies$equipo, collapse = ", "),
      ". Check possible points deductions."
    )
  }

  standings |>
    mutate(
      temporada = .env$season,
      competicion = .env$competition,
      grupo = .env$group,
      club_referencia = .env$reference_club,
      fecha_consulta = Sys.Date(),
      url_fuente = .env$url
    ) |>
    select(
      id_equipo,
      equipo,
      temporada,
      competicion,
      grupo,
      puesto,
      puntos,
      partidos_jugados,
      victorias,
      empates,
      derrotas,
      goles_favor,
      goles_contra,
      club_referencia,
      fecha_consulta,
      url_fuente
    )
}

download_standings <- function(sources, season) {
  results <- vector("list", nrow(sources))

  progress <- txtProgressBar(
    min = 0,
    max = nrow(sources),
    style = 3
  )

  on.exit(close(progress), add = TRUE)

  for (i in seq_len(nrow(sources))) {
    if (i > 1L) {
      Sys.sleep(2)
    }

    results[[i]] <- extract_standings(
      url = sources$url[[i]],
      competition = sources$competition[[i]],
      group = sources$group[[i]],
      expected_teams = sources$expected_teams[[i]],
      reference_club = sources$reference_club[[i]],
      reference_id = sources$reference_id[[i]],
      expected_title = sources$expected_title[[i]],
      season = season
    )

    setTxtProgressBar(progress, i)
  }

  bind_rows(results)
}

clasificaciones_actuales <- download_standings(
  standings_sources,
  season
)

stopifnot(
  nrow(clasificaciones_actuales) ==
    sum(standings_sources$expected_teams),
  n_distinct(clasificaciones_actuales$id_equipo) ==
    sum(standings_sources$expected_teams),
  n_distinct(clasificaciones_actuales$fecha_consulta) == 1L,
  n_distinct(clasificaciones_actuales$temporada) == 1L,
  anyDuplicated(
    clasificaciones_actuales |>
      select(competicion, grupo, equipo)
  ) == 0L
)

write_csv(
  clasificaciones_actuales,
  "data/raw/clasificaciones_actuales.csv"
)
