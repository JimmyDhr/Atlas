#' Add alpha sleep/rest-like context
#'
#' This is NOT a validated sleep algorithm. It is a clock-informed,
#' low-movement context flag for the alpha architecture.
#'
#' @export
atlas_add_sleep_rest_context <- function(dt,
                                         low_threshold = 20,
                                         plausible_sleep_hours = c(20, 12),
                                         min_roll_mean = 25) {
  dt <- data.table::copy(data.table::as.data.table(dt))

  start_h <- plausible_sleep_hours[1]
  end_h <- plausible_sleep_hours[2]

  if (start_h > end_h) {
    dt[, plausible_sleep_clock := local_hour >= start_h | local_hour < end_h]
  } else {
    dt[, plausible_sleep_clock := local_hour >= start_h & local_hour < end_h]
  }

  dt[, sleep_rest_like := plausible_sleep_clock &
       atlas_score < low_threshold &
       (is.na(roll_mean_score) | roll_mean_score < min_roll_mean)]

  dt[]
}

#' Summarize sleep/rest-like context
#' @export
atlas_summarize_sleep_rest <- function(dt) {
  dt <- data.table::as.data.table(dt)

  out <- dt[wear_flag == 1 & atlas_supported == TRUE, {
    epoch_min0 <- median(epoch_sec, na.rm = TRUE) / 60
    .(
      sleep_rest_like_minutes = sum(sleep_rest_like, na.rm = TRUE) * epoch_min0,
      sleep_rest_like_percent = 100 * mean(sleep_rest_like, na.rm = TRUE),
      first_sleep_rest_time = if (any(sleep_rest_like, na.rm = TRUE)) min(local_time[sleep_rest_like], na.rm = TRUE) else as.POSIXct(NA),
      last_sleep_rest_time = if (any(sleep_rest_like, na.rm = TRUE)) max(local_time[sleep_rest_like], na.rm = TRUE) else as.POSIXct(NA)
    )
  }, by = .(id, day_date, metric_name, location)]

  out[]
}
