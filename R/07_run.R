#' Run ATLAS alpha workflow
#' @export
atlas_run <- function(input_path,
                      input_mode = c("metric_panel", "raw_folder"),
                      reference_file,
                      output_dir = "outputs",
                      day_tz = "UTC",
                      ua_runner = NULL,
                      ua_args = list()) {
  input_mode <- match.arg(input_mode)

  if (!dir.exists(output_dir)) dir.create(output_dir, recursive = TRUE)

  metric_panel <- atlas_ingest(
    input_path = input_path,
    input_mode = input_mode,
    ua_runner = ua_runner,
    ua_args = ua_args
  )

  reference <- atlas_load_reference(reference_file)

  epoch <- atlas_regularize_metric(metric_panel, reference)
  epoch <- atlas_assign_bands(epoch)
  epoch <- atlas_build_days(epoch, day_tz = day_tz)

  day <- atlas_summarize_day(epoch)
  episodes <- atlas_detect_episodes(epoch)
  validity <- atlas_validity_report(epoch, day)

  data.table::fwrite(epoch, file.path(output_dir, "epoch_atlas.csv"))
  data.table::fwrite(day, file.path(output_dir, "day_atlas.csv"))
  data.table::fwrite(episodes, file.path(output_dir, "episodes_atlas.csv"))
  data.table::fwrite(validity, file.path(output_dir, "validity_report.csv"))

  list(
    metric_panel = metric_panel,
    epoch = epoch,
    day = day,
    episodes = episodes,
    validity = validity
  )
}
