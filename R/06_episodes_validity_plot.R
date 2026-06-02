#' Detect simple ATLAS episodes
#' @export
atlas_detect_episodes <- function(dt) {
  dt <- data.table::copy(data.table::as.data.table(dt))
  if (!"day_date" %in% names(dt)) atlas_stop("day_date missing. Run atlas_build_days() first.")

  data.table::setorder(dt, id, metric_name, location, day_date, time)
  dt[, band_change := atlas_band != data.table::shift(atlas_band, type = "lag"),
     by = .(id, metric_name, location, day_date)]
  dt[is.na(band_change), band_change := TRUE]
  dt[, episode_id := cumsum(band_change), by = .(id, metric_name, location, day_date)]

  ep <- dt[wear_flag == 1 & atlas_supported == TRUE & !is.na(atlas_band), {
    epoch_min <- median(epoch_sec, na.rm = TRUE) / 60
    .(
      start_time = min(time),
      end_time = max(time),
      duration_min = .N * epoch_min,
      dominant_band = atlas_band[1],
      mean_atlas_score = mean(atlas_score, na.rm = TRUE),
      max_atlas_score = max(atlas_score, na.rm = TRUE),
      n_epochs = .N
    )
  }, by = .(id, day_date, metric_name, location, episode_id)]

  ep[]
}

#' Create alpha validity report
#' @export
atlas_validity_report <- function(epoch_dt, day_dt = NULL) {
  epoch_dt <- data.table::as.data.table(epoch_dt)

  rep <- epoch_dt[, .(
    n_epochs = .N,
    n_supported = sum(atlas_supported, na.rm = TRUE),
    support_rate = mean(atlas_supported, na.rm = TRUE),
    missing_atlas_score_rate = mean(is.na(atlas_score)),
    min_time = min(time, na.rm = TRUE),
    max_time = max(time, na.rm = TRUE)
  ), by = .(metric_name, epoch_sec, location)]

  rep[, atlas_score_validity := data.table::fifelse(
    support_rate >= 0.99, "supported",
    data.table::fifelse(support_rate >= 0.80, "partially_supported", "not_supported")
  )]

  rep[, atlas_distribution_validity_alpha := data.table::fifelse(
    atlas_score_validity == "supported", "supported_on_atlas_score_scale", "not_supported"
  )]

  rep[, atlas_pattern_validity_alpha := data.table::fifelse(
    epoch_sec <= 5, "pattern_indices_possible",
    data.table::fifelse(epoch_sec <= 60, "coarse_pattern_indices_only", "pattern_indices_not_recommended")
  )]

  rep[, atlas_behavior_type_validity_alpha := "not_supported_in_alpha"]
  rep[]
}

#' Plot 24-hour ATLAS profile
#' @export
atlas_plot_24h <- function(dt, id_value = NULL, day_value = NULL) {
  dt <- data.table::as.data.table(dt)
  if (!"day_date" %in% names(dt)) atlas_stop("day_date missing. Run atlas_build_days() first.")

  if (is.null(id_value)) id_value <- unique(dt$id)[1]
  if (is.null(day_value)) day_value <- unique(dt[id == id_value]$day_date)[1]

  x <- dt[id == id_value & day_date == day_value & atlas_supported == TRUE]
  data.table::setorder(x, time)

  if (nrow(x) == 0) atlas_stop("No plottable rows for selected id/day.")

  graphics::plot(
    x$local_time, x$atlas_score,
    type = "l",
    xlab = "Local time",
    ylab = "ATLAS Movement Score",
    main = paste("ATLAS 24-hour profile:", id_value, day_value),
    ylim = c(0, 100)
  )
  graphics::abline(h = c(5, 20, 40, 65, 85), lty = 3)
  invisible(x)
}
