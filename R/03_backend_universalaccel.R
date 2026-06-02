#' Universal Accel backend
#'
#' Calls universalaccel::accel_summaries(), then collects epoch-level outputs
#' into the ATLAS metric-panel contract.
#'
#' @export
atlas_backend_universalaccel <- function(raw_dir,
                                         ua_output_dir,
                                         device = "actigraph",
                                         metrics = c("MIMS", "COUNTS", "AI", "ENMO", "MAD", "ROCAM"),
                                         epochs = c(60),
                                         collect_epoch = 60,
                                         sample_rate = 50,
                                         dynamic_range = c(-8, 8),
                                         apply_nonwear = TRUE,
                                         autocalibrate = TRUE,
                                         location = "unknown",
                                         recursive = TRUE,
                                         ...) {
  if (!requireNamespace("universalaccel", quietly = TRUE)) {
    atlas_stop(
      "The universalaccel package is required for this backend. ",
      "Install it with remotes::install_github('PAHPLabResearch/universalaccel')."
    )
  }

  if (!dir.exists(raw_dir)) atlas_stop("raw_dir does not exist: ", raw_dir)
  dir.create(ua_output_dir, recursive = TRUE, showWarnings = FALSE)

  universalaccel::accel_summaries(
    device        = device,
    data_folder   = raw_dir,
    output_folder = ua_output_dir,
    metrics       = metrics,
    epochs        = epochs,
    sample_rate   = sample_rate,
    dynamic_range = dynamic_range,
    apply_nonwear = apply_nonwear,
    autocalibrate = autocalibrate,
    ...
  )

  atlas_collect_ua_epoch_metrics(
    ua_output_folder = ua_output_dir,
    epoch_sec = collect_epoch,
    location = location,
    recursive = recursive
  )
}

atlas_register_backend("universalaccel", atlas_backend_universalaccel)
