build_episodes <- function(matches) {
  episodes <- readr::read_csv(
    "data/manual/episodios.csv",
    col_types = readr::cols(.default = readr::col_character(), orden = readr::col_integer())
  ) |>
    dplyr::arrange(orden)

  links <- readr::read_csv(
    "data/manual/episodios_relaciones.csv",
    col_types = readr::cols(
      .default = readr::col_character(),
      orden_partido = readr::col_integer(),
      sede_neutral = readr::col_logical()
    )
  ) |>
    dplyr::arrange(orden_partido)

  stopifnot(
    identical(episodes$orden, seq_len(8L)),
    !anyNA(episodes$id_episodio), !anyDuplicated(episodes$id_episodio),
    nrow(links) == 12L, !anyNA(links), !anyDuplicated(links$id_partido),
    setequal(links$id_episodio, episodes$id_episodio),
    all(links$id_partido %in% matches$id),
    all(links$papel %in% c("principal", "contexto"))
  )

  result <- lapply(episodes$id_episodio, function(key) {
    rows <- links[links$id_episodio == key, ]
    games <- matches[match(rows$id_partido, matches$id), ]
    main <- which(rows$papel == "principal")
    stopifnot(
      length(main) == 1L, nrow(rows) %in% 1:2,
      identical(rows$orden_partido, seq_len(nrow(rows))),
      !is.unsorted(games$date, strictly = TRUE),
      length(unique(games$season)) == 1L,
      length(unique(games$competition)) == 1L
    )
    tibble::tibble(
      id = key,
      mainMatchId = games$id[main],
      neutralVenue = rows$sede_neutral[main],
      matchIds = list(I(games$id))
    )
  }) |>
    dplyr::bind_rows()

  dates <- matches$date[match(result$mainMatchId, matches$id)]
  stopifnot(!is.unsorted(dates, strictly = TRUE))
  result
}
