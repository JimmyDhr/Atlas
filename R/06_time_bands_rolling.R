#' Assign ATLAS movement bands
#' @export
atlas_assign_bands <- function(dt) {
  dt <- data.table::copy(data.table::as.data.table(dt))

  dt[, atlas_band := data.table::fifelse(
    is.na(atlas_score), NA_character_,
    data.table::fifelse(atlas_score < 5, "Rest zone",
    data.table::fifelse(atlas_score < 20, "Minimal movement zone",
    data.table::fifelse(atlas_score < 40, "Light movement zone",
    data.table::fifelse(atlas_score < 65, "Moderate movement zone",
    data.table::fifelse(atlas_score < 85, "Vigorous movement zone", "Peak movement zone")))))
  )]

  dt[]
}

#' Build local day labels
#' @export
atlas_build_days <- function(dt, day_tz = "UTC") {
  dt <- data.table::copy(data.table::as.data.table(dt))
  dt[, local_time := as.POSIXct(format(time, tz = day_tz, usetz = FALSE), tz = day_tz)]
  dt[, day_date := as.Date(local_time, tz = day_tz)]
  dt[, local_hour := as.integer(format(local_time, "%H")) + as.integer(format(local_time, "%M")) / 60]
  data.table::setorder(dt, id, metric_name, location, time)
  dt[]
}

#' Add rolling features used by fragmentation/motif modules
#' @export
atlas_add_rolling_features <- function(dt, window_min = 5) {
  dt <- data.table::copy(data.table::as.data.table(dt))
  data.table::setorder(dt, id, metric_name, location, day_date, time)

  dt[, epoch_min := epoch_sec / 60]
  dt[, roll_n := pmax(3L, as.integer(round(window_min / epoch_min)))]

  dt[, atlas_score_lag := data.table::shift(atlas_score, 1), by = .(id, metric_name, location, day_date)]
  dt[, atlas_delta := atlas_score - atlas_score_lag]
  dt[, atlas_abs_delta := abs(atlas_delta)]

  dt[, roll_mean_score := data.table::frollmean(atlas_score, n = roll_n[1], align = "center", na.rm = TRUE),
     by = .(id, metric_name, location, day_date)]

  dt[, roll_sd_score := data.table::frollapply(
    atlas_score, n = roll_n[1], FUN = stats::sd, align = "center", fill = NA_real_
  ), by = .(id, metric_name, location, day_date)]

  dt[, low_movement := atlas_score < 20]
  dt[, high_movement := atlas_score >= 65]
  dt[, peak_movement := atlas_score >= 85]

  dt[]
}
