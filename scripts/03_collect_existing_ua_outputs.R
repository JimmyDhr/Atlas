# Use this when you already ran universalaccel::accel_summaries().
# It converts UA outputs to the ATLAS metric-panel contract.

for (f in list.files("R", pattern = "\\.R$", full.names = TRUE)) source(f)

ua_out_dir <- "C:/Users/.../ua_outputs_for_atlas"

atlas_panel <- atlas_collect_ua_epoch_metrics(
  ua_output_folder = ua_out_dir,
  epoch_sec = 60,
  location = "ndw"
)

dir.create("outputs", showWarnings = FALSE)
data.table::fwrite(atlas_panel, "outputs/ua_metric_panel_for_atlas.csv")

res <- atlas_run(
  input_mode = "metric_panel",
  input_path = "outputs/ua_metric_panel_for_atlas.csv",
  reference_file = "inst/extdata/atlas_reference_wrist_60s.csv",
  output_dir = "outputs/atlas_from_existing_ua",
  day_tz = "America/Chicago"
)

print(res$validity)
print(head(res$day))
