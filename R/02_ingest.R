#' Ingest ATLAS input
#' @export
atlas_ingest <- function(input_path = NULL,
                         input_mode = c("metric_panel", "backend"),
                         backend = NULL,
                         backend_args = list()) {
  input_mode <- match.arg(input_mode)

  if (input_mode == "metric_panel") {
    if (is.null(input_path)) atlas_stop("input_path is required for metric_panel mode.")
    return(atlas_read_metric_panel(input_path))
  }

  if (input_mode == "backend") {
    if (is.null(backend)) atlas_stop("backend is required when input_mode = 'backend'.")
    return(do.call(atlas_run_backend, c(list(backend = backend), backend_args)))
  }

  atlas_stop("Unsupported input_mode: ", input_mode)
}

#' Read standardized metric panel
#' @export
atlas_read_metric_panel <- function(file) {
  if (!file.exists(file)) atlas_stop("Input file does not exist: ", file)
  dt <- data.table::fread(file)
  atlas_check_metric_panel(dt)
}

#' Check standardized metric panel
#' @export
atlas_check_metric_panel <- function(dt) {
  dt <- data.table::as.data.table(dt)

  missing <- setdiff(atlas_required_cols(), names(dt))
  if (length(missing) > 0) {
    atlas_stop("Metric panel missing required columns: ", paste(missing, collapse = ", "))
  }

  dt[, id := as.character(id)]
  dt[, metric_name := toupper(as.character(metric_name))]
  dt[metric_name %in% c("COUNT", "COUNTS_VM", "VECTOR.MAGNITUDE", "VECTORMAGNITUDE", "VM"), metric_name := "COUNTS"]
  dt[, location := as.character(location)]
  dt[, epoch_sec := as.integer(epoch_sec)]
  dt[, metric_value := as.numeric(metric_value)]

  if (!inherits(dt$time, "POSIXct")) {
    dt[, time := as.POSIXct(time, tz = "UTC")]
  }

  if (any(is.na(dt$time))) atlas_stop("Some timestamps could not be parsed.")

  if (!"wear_flag" %in% names(dt)) dt[, wear_flag := 1L]
  dt[, wear_flag := as.integer(wear_flag)]

  data.table::setorder(dt, id, metric_name, location, time)
  dt[]
}
