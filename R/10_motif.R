#' Add alpha structural motif probabilities
#'
#' These are not validated activity labels. They are structural movement motifs
#' defined on ATLAS scores and local temporal features.
#'
#' @export
atlas_add_motif_probabilities <- function(dt) {
  dt <- data.table::copy(data.table::as.data.table(dt))

  score <- atlas_clip(dt$atlas_score / 100, 0, 1)
  roll_sd <- dt$roll_sd_score
  roll_sd[!is.finite(roll_sd)] <- stats::median(roll_sd, na.rm = TRUE)
  if (!is.finite(roll_sd[1])) roll_sd <- rep(0, length(score))
  sd_scaled <- atlas_clip(roll_sd / 35, 0, 1)

  delta <- dt$atlas_abs_delta
  delta[!is.finite(delta)] <- 0
  delta_scaled <- atlas_clip(delta / 40, 0, 1)

  dt[, p_rest_like := atlas_clip((1 - score * 3), 0, 1)]
  dt[, p_sleep_rest_like := atlas_clip(as.numeric(sleep_rest_like) * (1 - score), 0, 1)]
  dt[, p_light_ambient := atlas_clip(1 - abs(atlas_score - 30) / 30, 0, 1) * (1 - sd_scaled * 0.5)]
  dt[, p_intermittent_task_like := atlas_clip(1 - abs(atlas_score - 50) / 45, 0, 1) * (0.35 + sd_scaled)]
  dt[, p_sustained_movement := atlas_clip((atlas_score - 45) / 45, 0, 1) * (1 - sd_scaled * 0.75)]
  dt[, p_burst_like := atlas_clip((atlas_score - 60) / 40, 0, 1) * atlas_clip(sd_scaled + delta_scaled, 0, 1)]
  dt[, p_ambiguous := 0.05]

  cols <- c(
    "p_rest_like",
    "p_sleep_rest_like",
    "p_light_ambient",
    "p_intermittent_task_like",
    "p_sustained_movement",
    "p_burst_like",
    "p_ambiguous"
  )

  atlas_row_normalize(dt, cols, ambiguous_col = "p_ambiguous")

  dt[, atlas_primary_motif := cols[max.col(as.matrix(.SD), ties.method = "first")],
     .SDcols = cols]

  dt[]
}
