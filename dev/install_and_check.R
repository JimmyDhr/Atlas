install.packages(setdiff(c("data.table", "testthat"), rownames(installed.packages())))

for (f in list.files("R", pattern = "\\.R$", full.names = TRUE)) source(f)

res <- atlas_run(
  input_mode = "metric_panel",
  input_path = "inst/extdata/example_metric_panel.csv",
  reference_file = "inst/extdata/atlas_reference_wrist_60s.csv",
  output_dir = "outputs/dev_check",
  day_tz = "America/Chicago"
)

print(res$validity)
print(head(res$day))
