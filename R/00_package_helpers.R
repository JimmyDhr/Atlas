atlas_stop <- function(...) stop(paste0(...), call. = FALSE)
atlas_inform <- function(...) message(paste0(...))
atlas_required_cols <- function() {
  c("id", "time", "metric_name", "metric_value", "epoch_sec", "location")
}
