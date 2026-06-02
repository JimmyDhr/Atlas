# Run from repo root after installing Universal Accel:
#
# install.packages("remotes")
# remotes::install_github("PAHPLabResearch/universalaccel")
#
# Then edit paths below and run:
# source("scripts/02_run_universalaccel_backend_template.R")

for (f in list.files("R", pattern = "\\.R$", full.names = TRUE)) source(f)

res <- atlas_run(
  input_mode = "backend",
  backend = "universalaccel",
  backend_args = list(
    raw_dir       = "C:/Users/.../raw_files",
    ua_output_dir = "C:/Users/.../ua_outputs_for_atlas",
    device        = "actigraph",
    metrics       = c("MIMS", "COUNTS", "AI", "ENMO", "MAD", "ROCAM"),
    epochs        = c(60),
    collect_epoch = 60,
    sample_rate   = 50,
    dynamic_range = c(-8, 8),
    apply_nonwear = TRUE,
    autocalibrate = TRUE,
    location      = "ndw"
  ),
  reference_file = "inst/extdata/atlas_reference_wrist_60s.csv",
  output_dir = "outputs/atlas_from_raw",
  day_tz = "America/Chicago"
)

print(res$validity)
print(head(res$day))
