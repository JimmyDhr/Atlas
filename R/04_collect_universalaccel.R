#' Collect Universal Accel epoch-level metric outputs
#' @export
atlas_collect_ua_epoch_metrics <- function(ua_output_folder,
                                           epoch_sec = 60,
                                           location = "unknown",
                                           recursive = TRUE,
                                           id_from_filename = TRUE) {
  if (!dir.exists(ua_output_folder)) atlas_stop("UA output folder does not exist: ", ua_output_folder)

  files <- list.files(
    ua_output_folder,
    pattern = "\\.(csv|csv\\.gz|rds|RDS)$",
    full.names = TRUE,
    recursive = recursive,
    ignore.case = TRUE
  )

  if (length(files) == 0) atlas_stop("No CSV/RDS files found in UA output folder: ", ua_output_folder)

  bad_patterns <- c(
    "daily", "weekly", "summary", "summaries", "nhanes",
    "ig", "intensity", "volume", "percentile", "mx",
    "valid_day", "participant"
  )

  bad <- Reduce(`|`, lapply(bad_patterns, function(p) grepl(p, basename(files), ignore.case = TRUE)))
  candidate_files <- files[!bad]
  if (length(candidate_files) == 0) candidate_files <- files

  panels <- list()

  for (file in candidate_files) {
    dt <- tryCatch(
      {
        if (grepl("\\.rds$|\\.RDS$", file)) data.table::as.data.table(readRDS(file)) else data.table::fread(file)
      },
      error = function(e) NULL
    )

    if (is.null(dt) || nrow(dt) == 0) next

    panel <- tryCatch(
      atlas_from_ua_wide(
        ua_dt = dt,
        epoch_sec = epoch_sec,
        location = location,
        source_file = file,
        id_from_filename = id_from_filename
      ),
      error = function(e) NULL
    )

    if (!is.null(panel) && nrow(panel) > 0) panels[[length(panels) + 1]] <- panel
  }

  if (length(panels) == 0) {
    atlas_stop(
      "Could not find readable epoch-level Universal Accel metric outputs. ",
      "Inspect the UA output folder and adapt atlas_from_ua_wide() to the actual column names."
    )
  }

  out <- data.table::rbindlist(panels, use.names = TRUE, fill = TRUE)
  out <- unique(out)
  atlas_check_metric_panel(out)
}

#' Convert one wide Universal Accel metric table to ATLAS long format
#' @export
atlas_from_ua_wide <- function(ua_dt,
                               epoch_sec,
                               location,
                               source_file = NA_character_,
                               id_from_filename = TRUE) {
  ua_dt <- data.table::as.data.table(ua_dt)
  data.table::setnames(ua_dt, names(ua_dt), trimws(names(ua_dt)))

  id_col <- atlas_find_first_col(names(ua_dt), c("id", "ID", "participant_id", "ParticipantID", "subject_id", "file_id"))
  time_col <- atlas_find_first_col(names(ua_dt), c("time", "Time", "timestamp", "Timestamp", "datetime", "DateTime", "date_time", "start_time", "start"))

  if (is.na(time_col)) atlas_stop("No recognizable time column found in UA output.")

  if (is.na(id_col)) {
    if (!isTRUE(id_from_filename) || is.na(source_file)) atlas_stop("No id column found and id_from_filename is unavailable.")
    ua_dt[, id := tools::file_path_sans_ext(basename(source_file))]
    id_col <- "id"
  }

  metric_aliases <- list(
    MIMS   = c("MIMS", "MIMS_UNIT", "MIMS_UNIT_VM", "MIMS_VM", "mims", "mims_unit"),
    ENMO   = c("ENMO", "enmo", "ENMO_mg", "enmo_mg"),
    MAD    = c("MAD", "mad"),
    AI     = c("AI", "ActivityIndex", "activity_index", "activityindex"),
    ROCAM  = c("ROCAM", "rocam"),
    COUNTS = c("COUNTS", "Counts", "counts", "Vector.Magnitude", "VectorMagnitude", "vector_magnitude", "VM", "vm")
  )

  metric_cols <- list()
  for (metric_name in names(metric_aliases)) {
    col <- atlas_find_first_col(names(ua_dt), metric_aliases[[metric_name]])
    if (!is.na(col)) metric_cols[[metric_name]] <- col
  }

  if (length(metric_cols) == 0) {
    atlas_stop("No recognized metric columns found. Available columns: ", paste(names(ua_dt), collapse = ", "))
  }

  keep_cols <- c(id_col, time_col, unname(unlist(metric_cols)))
  x <- ua_dt[, ..keep_cols]
  data.table::setnames(x, id_col, "id")
  data.table::setnames(x, time_col, "time")

  metric_map <- data.table::data.table(
    metric_name = names(metric_cols),
    metric_column = unname(unlist(metric_cols))
  )

  long <- data.table::melt(
    x,
    id.vars = c("id", "time"),
    measure.vars = metric_map$metric_column,
    variable.name = "metric_column",
    value.name = "metric_value"
  )

  long <- merge(long, metric_map, by = "metric_column", all.x = TRUE)
  long[, metric_column := NULL]
  long[, epoch_sec := as.integer(epoch_sec)]
  long[, location := location]
  long[, wear_flag := 1L]
  long[, source_file := basename(source_file)]
  long <- long[!is.na(metric_value)]

  long[, .(id, time, metric_name, metric_value, epoch_sec, location, wear_flag, source_file)]
}
