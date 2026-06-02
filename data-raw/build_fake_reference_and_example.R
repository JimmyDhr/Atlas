# Builds fake example files used only for alpha testing.
# These are NOT scientific ATLAS references.

library(data.table)
set.seed(4)
dir.create("inst/extdata", recursive = TRUE, showWarnings = FALSE)

metrics <- c(MIMS = 80, ENMO = 250, counts = 6000, MAD = 120, AI = 10)

ref <- rbindlist(lapply(names(metrics), function(metric) {
  p <- seq(0, 1, length.out = 501)
  pp <- pmin(pmax(p, 0.001), 0.999)
  data.table(
    metric_name = metric,
    epoch_sec = 60L,
    location = "right_wrist",
    metric_value = unname(metrics[metric]) * (p ^ 2.2),
    atlas_percentile = p,
    atlas_z = qnorm(pp)
  )
}))

fwrite(ref, "inst/extdata/atlas_reference_wrist_60s.csv")
