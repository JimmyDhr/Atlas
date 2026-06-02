#' Load ATLAS reference table
#' @export
atlas_load_reference <- function(file) {
  if (!file.exists(file)) atlas_stop("Reference file does not exist: ", file)
  ref <- data.table::fread(file)

  required <- c("metric_name", "epoch_sec", "location", "metric_value", "atlas_percentile", "atlas_z")
  missing <- setdiff(required, names(ref))
  if (length(missing) > 0) atlas_stop("Reference table missing required columns: ", paste(missing, collapse = ", "))

  ref[, metric_name := toupper(as.character(metric_name))]
  ref[metric_name %in% c("COUNT", "COUNTS_VM", "VECTOR.MAGNITUDE", "VECTORMAGNITUDE", "VM"), metric_name := "COUNTS"]
  ref[, location := as.character(location)]
  ref[, epoch_sec := as.integer(epoch_sec)]
  ref[, metric_value := as.numeric(metric_value)]
  ref[, atlas_percentile := as.numeric(atlas_percentile)]
  ref[, atlas_z := as.numeric(atlas_z)]

  data.table::setorder(ref, metric_name, epoch_sec, location, metric_value)
  ref[]
}

#' Regularize metric values into ATLAS score space
#' @export
atlas_regularize_metric <- function(dt, ref) {
  dt <- data.table::copy(data.table::as.data.table(dt))
  ref <- data.table::as.data.table(ref)

  dt[, atlas_score := NA_real_]
  dt[, atlas_z := NA_real_]
  dt[, atlas_supported := FALSE]

  combos <- unique(dt[, .(metric_name, epoch_sec, location)])

  for (i in seq_len(nrow(combos))) {
    m <- combos$metric_name[i]
    e <- combos$epoch_sec[i]
    l <- combos$location[i]

    idx <- dt$metric_name == m & dt$epoch_sec == e & dt$location == l
    r <- ref[metric_name == m & epoch_sec == e & location == l]

    if (nrow(r) < 2) next
    data.table::setorder(r, metric_value)

    p <- stats::approx(
      x = r$metric_value,
      y = r$atlas_percentile,
      xout = dt$metric_value[idx],
      rule = 2,
      ties = "ordered"
    )$y

    z <- stats::approx(
      x = r$metric_value,
      y = r$atlas_z,
      xout = dt$metric_value[idx],
      rule = 2,
      ties = "ordered"
    )$y

    dt[idx, atlas_score := 100 * p]
    dt[idx, atlas_z := z]
    dt[idx, atlas_supported := TRUE]
  }

  dt[]
}
