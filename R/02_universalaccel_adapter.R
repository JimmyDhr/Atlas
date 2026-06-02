#' Process raw folder through a Universal Accel backend
#'
#' This is an adapter, not a reimplementation of Universal Accel.
#'
#' `ua_runner` should accept `raw_dir` plus any `ua_args`, then return either:
#' 1. a data.frame/data.table metric panel, or
#' 2. a path to a CSV metric panel.
#'
#' The metric panel must contain:
#' id, time, metric_name, metric_value, epoch_sec, location.
#'
#' @export
atlas_process_raw_with_ua <- function(raw_dir, ua_runner = NULL, ua_args = list()) {
  if (!dir.exists(raw_dir)) atlas_stop("Raw directory does not exist: ", raw_dir)

  if (is.null(ua_runner)) {
    atlas_stop(
      "Raw-folder mode requires a Universal Accel runner function in this alpha.\\n",
      "Pass `ua_runner = your_function`. The runner must return a standardized metric panel ",
      "or a CSV path containing id, time, metric_name, metric_value, epoch_sec, location."
    )
  }

  if (!is.function(ua_runner)) atlas_stop("`ua_runner` must be a function.")

  call_args <- c(list(raw_dir = raw_dir), ua_args)
  ua_out <- do.call(ua_runner, call_args)

  if (is.character(ua_out) && length(ua_out) == 1 && file.exists(ua_out)) {
    return(atlas_read_metric_panel(ua_out))
  }

  if (inherits(ua_out, "data.frame")) {
    return(atlas_check_metric_panel(ua_out))
  }

  atlas_stop(
    "Universal Accel runner returned an unsupported object. ",
    "Return a data.frame/data.table or a CSV file path."
  )
}
