atlas_stop <- function(...) stop(paste0(...), call. = FALSE)
atlas_inform <- function(...) message(paste0(...))

atlas_required_cols <- function() {
  c("id", "time", "metric_name", "metric_value", "epoch_sec", "location")
}

atlas_find_first_col <- function(available, candidates) {
  hit <- candidates[candidates %in% available]
  if (length(hit) == 0) return(NA_character_)
  hit[1]
}

atlas_clip <- function(x, lower = 0, upper = 1) {
  pmin(pmax(x, lower), upper)
}

atlas_row_normalize <- function(dt, cols, ambiguous_col = "p_ambiguous") {
  s <- rowSums(dt[, ..cols], na.rm = TRUE)
  s[!is.finite(s) | s <= 0] <- NA_real_

  for (col in cols) {
    dt[, (col) := get(col) / s]
  }

  bad <- !is.finite(s)
  if (any(bad) && ambiguous_col %in% cols) {
    for (col in cols) dt[bad, (col) := 0]
    dt[bad, (ambiguous_col) := 1]
  }

  dt[]
}
