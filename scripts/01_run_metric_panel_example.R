# Run from repo root:
# source("scripts/01_run_metric_panel_example.R")

for (f in list.files("R", pattern = "\\.R$", full.names = TRUE)) source(f)

res <- atlas_run(
  input_mode = "metric_panel",
  input_path = "inst/extdata/example_metric_panel.csv",
  reference_file = "inst/extdata/atlas_reference_wrist_60s.csv",
  output_dir = "outputs/example_metric_panel",
  day_tz = "America/Chicago"
)

print(res$validity)
print(head(res$day))
print(head(res$episodes))
print(head(res$sleep_rest))

png("outputs/example_metric_panel/example_24h_profile.png", width = 1200, height = 600)
atlas_plot_24h(res$epoch)
dev.off()

message("Done. See outputs/example_metric_panel/")
