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
    data.table::fifelse(atlas_score < 85, "Vigorous movement zone",
           "Peak movement zone")))))
  )]

  dt[]
}

#' Build local person-day labels
#' @export
atlas_build_days <- function(dt, day_tz = "UTC") {
  dt <- data.table::copy(data.table::as.data.table(dt))
  dt[, local_time := as.POSIXct(format(time, tz = day_tz, usetz = FALSE), tz = day_tz)]
  dt[, day_date := as.Date(local_time, tz = day_tz)]
  data.table::setorder(dt, id, metric_name, location, time)
  dt[]
}
