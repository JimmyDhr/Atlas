#' Detect ATLAS episodes
#' @export
atlas_detect_episodes <- function(dt, episode_col = "atlas_band") {
  dt <- data.table::copy(data.table::as.data.table(dt))
  if (!"day_date" %in% names(dt)) atlas_stop("day_date missing. Run atlas_build_days() first.")

  data.table::setorder(dt, id, metric_name, location, day_date, time)
  dt[, episode_value := get(episode_col)]
  dt[, episode_change := episode_value != data.table::shift(episode_value, type = "lag"),
     by = .(id, metric_name, location, day_date)]
  dt[is.na(episode_change), episode_change := TRUE]
  dt[, episode_id := cumsum(episode_change), by = .(id, metric_name, location, day_date)]

  ep <- dt[wear_flag == 1 & atlas_supported == TRUE & !is.na(episode_value), {
    epoch_min0 <- median(epoch_sec, na.rm = TRUE) / 60
    .(
      start_time = min(time),
      end_time = max(time),
      duration_min = .N * epoch_min0,
      episode_type = episode_value[1],
      mean_atlas_score = mean(atlas_score, na.rm = TRUE),
      max_atlas_score = max(atlas_score, na.rm = TRUE),
      n_epochs = .N
    )
  }, by = .(id, day_date, metric_name, location, episode_id)]

  ep[]
}

#' Create ATLAS validity report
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

  rep[, distribution_validity := data.table::fifelse(
    atlas_score_validity == "supported", "supported_on_atlas_score_scale", "not_supported"
  )]

  rep[, fragmentation_validity := data.table::fifelse(
    atlas_score_validity == "supported" & epoch_sec <= 60, "coarse_supported",
    data.table::fifelse(epoch_sec > 60, "not_recommended_due_to_epoch", "not_supported")
  )]

  rep[, sleep_rest_validity := "alpha_clock_low_movement_context_not_validated_sleep"]
  rep[, motif_validity := "alpha_structural_motifs_not_activity_labels"]
  rep[, behavior_type_validity := "not_supported_in_alpha"]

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
