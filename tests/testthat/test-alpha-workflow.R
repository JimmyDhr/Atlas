test_that("metric panel alpha workflow runs", {
  for (f in list.files("../../R", pattern = "\\.R$", full.names = TRUE)) source(f)

  out <- tempfile("atlas_out_")
  res <- atlas_run(
    input_path = "../../inst/extdata/example_metric_panel.csv",
    input_mode = "metric_panel",
    reference_file = "../../inst/extdata/atlas_reference_wrist_60s.csv",
    output_dir = out,
    day_tz = "America/Chicago"
  )

  expect_true("epoch" %in% names(res))
  expect_true("day" %in% names(res))
  expect_true("atlas_score" %in% names(res$epoch))
  expect_true("atlas_distribution_gradient" %in% names(res$day))
  expect_gt(nrow(res$day), 0)
})
