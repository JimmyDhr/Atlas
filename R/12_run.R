#' Run ATLAS alpha workflow
#' @export
atlas_run <- function(input_path = NULL,
                      input_mode = c("metric_panel", "backend"),
                      backend = NULL,
                      backend_args = list(),
                      reference_file,
                      output_dir = "outputs",
                      day_tz = "UTC",
                      run_distribution = TRUE,
                      run_fragmentation = TRUE,
                      run_sleep_rest = TRUE,
                      run_motif = TRUE,
                      rolling_window_min = 5) {
  input_mode <- match.arg(input_mode)
  if (!dir.exists(output_dir)) dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)

  metric_panel <- atlas_ingest(
    input_path = input_path,
    input_mode = input_mode,
    backend = backend,
    backend_args = backend_args
  )

  reference <- atlas_load_reference(reference_file)

  epoch <- atlas_regularize_metric(metric_panel, reference)
  epoch <- atlas_assign_bands(epoch)
  epoch <- atlas_build_days(epoch, day_tz = day_tz)
  epoch <- atlas_add_rolling_features(epoch, window_min = rolling_window_min)

  if (isTRUE(run_fragmentation)) {
    epoch <- atlas_add_fragmentation_states(epoch)
  }

  if (isTRUE(run_sleep_rest)) {
    epoch <- atlas_add_sleep_rest_context(epoch)
  } else {
    epoch[, sleep_rest_like := FALSE]
  }

  if (isTRUE(run_motif)) {
    epoch <- atlas_add_motif_probabilities(epoch)
  }

  day <- atlas_summarize_day(epoch)
  episodes <- atlas_detect_episodes(epoch, episode_col = "atlas_band")
  sleep_rest <- atlas_summarize_sleep_rest(epoch)
  validity <- atlas_validity_report(epoch, day)

  if (isTRUE(run_fragmentation)) {
    frag <- atlas_fragmentation_summary(epoch)
    day <- merge(day, frag, by = c("id", "day_date", "metric_name", "location"), all.x = TRUE)
  }

  data.table::fwrite(epoch, file.path(output_dir, "epoch_atlas.csv"))
  data.table::fwrite(day, file.path(output_dir, "day_atlas.csv"))
  data.table::fwrite(episodes, file.path(output_dir, "episodes_atlas.csv"))
  data.table::fwrite(sleep_rest, file.path(output_dir, "sleep_rest_atlas.csv"))
  data.table::fwrite(validity, file.path(output_dir, "validity_report.csv"))

  list(
    metric_panel = metric_panel,
    epoch = epoch,
    day = day,
    episodes = episodes,
    sleep_rest = sleep_rest,
    validity = validity
  )
}
