#' Compute ATLAS distribution indices
#' @export
atlas_compute_distribution_indices <- function(x, epoch_min) {
  x <- x[is.finite(x)]
  if (length(x) == 0) {
    return(list(
      atlas_distribution_gradient = NA_real_,
      atlas_mx_1 = NA_real_,
      atlas_mx_5 = NA_real_,
      atlas_mx_30 = NA_real_,
      atlas_mx_60 = NA_real_
    ))
  }

  thresholds <- seq(1, 99, by = 1)
  minutes_above <- vapply(thresholds, function(th) sum(x >= th) * epoch_min, numeric(1))
  keep <- minutes_above > 0

  if (sum(keep) >= 5) {
    atlas_distribution_gradient <- stats::coef(stats::lm(log(minutes_above[keep]) ~ thresholds[keep]))[2]
  } else {
    atlas_distribution_gradient <- NA_real_
  }

  mx <- function(mins) {
    n <- max(1, round(mins / epoch_min))
    if (length(x) < n) return(NA_real_)
    mean(sort(x, decreasing = TRUE)[seq_len(n)], na.rm = TRUE)
  }

  list(
    atlas_distribution_gradient = as.numeric(atlas_distribution_gradient),
    atlas_mx_1 = mx(1),
    atlas_mx_5 = mx(5),
    atlas_mx_30 = mx(30),
    atlas_mx_60 = mx(60)
  )
}

#' Summarize daily ATLAS phenotypes
#' @export
atlas_summarize_day <- function(dt, valid_wear_min = 600) {
  dt <- data.table::as.data.table(dt)
  if (!"day_date" %in% names(dt)) atlas_stop("day_date missing. Run atlas_build_days() first.")

  day <- dt[wear_flag == 1 & atlas_supported == TRUE, {
    epoch_min0 <- median(epoch_sec, na.rm = TRUE) / 60
    dist <- atlas_compute_distribution_indices(atlas_score, epoch_min0)

    motif_cols <- grep("^p_", names(.SD), value = TRUE)
    motif_sums <- list()
    if (length(motif_cols) > 0) {
      for (mc in motif_cols) motif_sums[[paste0(mc, "_minutes")]] <- sum(get(mc), na.rm = TRUE) * epoch_min0
    }

    c(list(
      epoch_sec = median(epoch_sec, na.rm = TRUE),
      valid_wear_minutes = .N * epoch_min0,
      atlas_mean_score = mean(atlas_score, na.rm = TRUE),
      atlas_volume = sum(atlas_score * epoch_min0, na.rm = TRUE),
      atlas_mean_z = mean(atlas_z, na.rm = TRUE),
      rest_zone_minutes = sum(atlas_band == "Rest zone", na.rm = TRUE) * epoch_min0,
      minimal_movement_zone_minutes = sum(atlas_band == "Minimal movement zone", na.rm = TRUE) * epoch_min0,
      light_movement_zone_minutes = sum(atlas_band == "Light movement zone", na.rm = TRUE) * epoch_min0,
      moderate_movement_zone_minutes = sum(atlas_band == "Moderate movement zone", na.rm = TRUE) * epoch_min0,
      vigorous_movement_zone_minutes = sum(atlas_band == "Vigorous movement zone", na.rm = TRUE) * epoch_min0,
      peak_movement_zone_minutes = sum(atlas_band == "Peak movement zone", na.rm = TRUE) * epoch_min0,
      upper_tail_80_minutes = sum(atlas_score >= 80, na.rm = TRUE) * epoch_min0,
      upper_tail_90_minutes = sum(atlas_score >= 90, na.rm = TRUE) * epoch_min0,
      upper_tail_95_minutes = sum(atlas_score >= 95, na.rm = TRUE) * epoch_min0,
      transition_count = sum(atlas_band != data.table::shift(atlas_band), na.rm = TRUE),
      transition_rate_per_hour = sum(atlas_band != data.table::shift(atlas_band), na.rm = TRUE) /
        max((.N * epoch_min0) / 60, 1e-9),
      sleep_rest_like_minutes = sum(sleep_rest_like, na.rm = TRUE) * epoch_min0
    ), dist, motif_sums)
  }, by = .(id, day_date, metric_name, location)]

  day[, valid_day_alpha := valid_wear_minutes >= valid_wear_min]
  day[]
}
