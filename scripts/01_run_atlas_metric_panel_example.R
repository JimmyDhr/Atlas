# Run from the repository root:
# source("scripts/01_run_atlas_metric_panel_example.R")

for (f in list.files("R", pattern = "\\.R$", full.names = TRUE)) source(f)

res <- atlas_run(
  input_path = "inst/extdata/example_metric_panel.csv",
  input_mode = "metric_panel",
  reference_file = "inst/extdata/atlas_reference_wrist_60s.csv",
  output_dir = "outputs",
  day_tz = "America/Chicago"
)

print(res$validity)
print(head(res$day))
print(head(res$episodes))

png("outputs/example_24h_profile.png", width = 1200, height = 600)
atlas_plot_24h(res$epoch)
dev.off()

message("ATLAS metric-panel example complete. Outputs written to outputs/.")
