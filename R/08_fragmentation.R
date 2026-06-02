#' Add simple fragmentation states
#' @export
atlas_add_fragmentation_states <- function(dt,
                                           low_threshold = 20,
                                           active_threshold = 40) {
  dt <- data.table::copy(data.table::as.data.table(dt))
  data.table::setorder(dt, id, metric_name, location, day_date, time)

  dt[, fragment_state := data.table::fifelse(
    atlas_score < low_threshold, "low_movement",
    data.table::fifelse(atlas_score >= active_threshold, "active_movement", "intermediate_movement")
  )]

  dt[, fragment_state_change := fragment_state != data.table::shift(fragment_state),
     by = .(id, metric_name, location, day_date)]
  dt[is.na(fragment_state_change), fragment_state_change := TRUE]
  dt[, fragment_episode_id := cumsum(fragment_state_change),
     by = .(id, metric_name, location, day_date)]

  dt[]
}

atlas_fragmentation_summary <- function(dt) {
  dt <- data.table::as.data.table(dt)

  ep <- dt[wear_flag == 1 & atlas_supported == TRUE, {
    epoch_min0 <- median(epoch_sec, na.rm = TRUE) / 60
    .(
      fragment_state = fragment_state[1],
      duration_min = .N * epoch_min0,
      mean_atlas_score = mean(atlas_score, na.rm = TRUE)
    )
  }, by = .(id, day_date, metric_name, location, fragment_episode_id)]

  out <- ep[, .(
    low_movement_bout_count = sum(fragment_state == "low_movement"),
    active_movement_bout_count = sum(fragment_state == "active_movement"),
    mean_low_movement_bout_min = mean(duration_min[fragment_state == "low_movement"], na.rm = TRUE),
    mean_active_movement_bout_min = mean(duration_min[fragment_state == "active_movement"], na.rm = TRUE),
    median_low_movement_bout_min = stats::median(duration_min[fragment_state == "low_movement"], na.rm = TRUE),
    median_active_movement_bout_min = stats::median(duration_min[fragment_state == "active_movement"], na.rm = TRUE)
  ), by = .(id, day_date, metric_name, location)]

  out[, atlas_fragmentation_index := low_movement_bout_count / pmax(mean_low_movement_bout_min, 1e-9)]
  out[]
}
