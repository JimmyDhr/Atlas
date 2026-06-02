atlas_backend_registry <- new.env(parent = emptyenv())

#' Register an ATLAS backend
#' @export
atlas_register_backend <- function(name, fun) {
  stopifnot(is.character(name), length(name) == 1)
  stopifnot(is.function(fun))
  assign(name, fun, envir = atlas_backend_registry)
  invisible(TRUE)
}

atlas_get_backend <- function(name) {
  if (!exists(name, envir = atlas_backend_registry, inherits = FALSE)) {
    atlas_stop(
      "No ATLAS backend registered with name: ", name, "\n",
      "Available backends: ", paste(ls(atlas_backend_registry), collapse = ", ")
    )
  }
  get(name, envir = atlas_backend_registry, inherits = FALSE)
}

#' Run a registered ATLAS backend
#' @export
atlas_run_backend <- function(backend, ...) {
  fun <- atlas_get_backend(backend)
  out <- fun(...)

  if (is.character(out) && length(out) == 1 && file.exists(out)) {
    return(atlas_read_metric_panel(out))
  }

  if (inherits(out, "data.frame")) {
    return(atlas_check_metric_panel(out))
  }

  atlas_stop(
    "Backend returned an unsupported object. ",
    "Backends must return a data.frame/data.table metric panel or a CSV path."
  )
}
