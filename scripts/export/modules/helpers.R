write_web_data <- function(datasets, output_dir) {

  stopifnot(
    length(datasets) > 0L,
    !is.null(names(datasets)),
    all(nzchar(names(datasets))),
    anyDuplicated(names(datasets)) == 0L
  )

  staging_dir <- tempfile(
    pattern = "web-export-"
  )

  dir.create(
    staging_dir,
    recursive = TRUE
  )

  on.exit(
    unlink(staging_dir, recursive = TRUE),
    add = TRUE
  )

  for (name in names(datasets)) {

    path <- file.path(
      staging_dir,
      paste0(name, ".json")
    )

    write_json(
      datasets[[name]],
      path,
      auto_unbox = TRUE,
      pretty = TRUE,
      na = "null"
    )

    contents <- paste(
      readLines(path, encoding = "UTF-8"),
      collapse = "\n"
    )

    if (!validate(contents)) {
      stop("Invalid JSON file: ", name)
    }
  }

  dir.create(
    output_dir,
    recursive = TRUE,
    showWarnings = FALSE
  )

  files <- file.path(
    staging_dir,
    paste0(names(datasets), ".json")
  )

  copied <- file.copy(
    files,
    output_dir,
    overwrite = TRUE
  )

  if (!all(copied)) {
    stop("Unable to copy all exported JSON files.")
  }

  invisible(datasets)
}
