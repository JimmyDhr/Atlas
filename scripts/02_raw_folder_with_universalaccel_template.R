# Template: raw-folder mode with a Universal Accel backend.
#
# Replace the body of `my_ua_runner()` with the actual Universal Accel call.

for (f in list.files("R", pattern = "\\.R$", full.names = TRUE)) source(f)

my_ua_runner <- function(raw_dir,
                         epoch_sec = 60,
                         location = "right_wrist",
                         output_dir = tempfile("ua_metric_panel_")) {

  # Example sketch only:
  #
  # ua_out <- universalaccel::ua_process_folder(
  #   input_dir = raw_dir,
  #   output_dir = output_dir,
  #   epoch_sec = epoch_sec,
  #   metrics = c("MIMS", "ENMO", "MAD", "AI", "counts"),
  #   location = location
  # )
  #
  # Return standardized columns:
  # id, time, metric_name, metric_value, epoch_sec, location, wear_flag

  stop("Replace `my_ua_runner()` with an actual Universal Accel call.")
}

# Example once my_ua_runner is implemented:
# res <- atlas_run(
#   input_path = "path/to/raw_folder",
#   input_mode = "raw_folder",
#   ua_runner = my_ua_runner,
#   ua_args = list(epoch_sec = 60, location = "right_wrist"),
#   reference_file = "inst/extdata/atlas_reference_wrist_60s.csv",
#   output_dir = "outputs",
#   day_tz = "America/Chicago"
# )
