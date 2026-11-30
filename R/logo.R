#' The tractoverse meta hex logo
#'
#' Returns the tractoverse hex logo (the dark meta-package sticker) as a pixel
#' array, ready to be embedded in plots and documents. The array is in the same
#' format as `png::readPNG()`: `height x width x 4`, RGBA values in \eqn{[0, 1]}.
#'
#' The logo is shipped with the package at
#' `inst/brand/logos/tractoverse.png` (and, for documentation builds, at
#' `man/figures/logo.png`). Use [tractoverse_logo_file()] when you need the file
#' path or want to copy the logo to a known location.
#'
#' @return A `height x width x 4` numeric array (RGBA, \eqn{[0, 1]}).
#' @export
#'
#' @examples
#' logo <- tractoverse_logo()
#' dim(logo)
tractoverse_logo <- function() {
  src <- system.file("brand", "logos", "tractoverse.png", package = "tractoverse")
  if (!nzchar(src)) {
    # nocov start - unreachable: the logo always ships with the installed package
    stop(
      "tractoverse is not installed with the hex logo; reinstall the package.",
      call. = FALSE
    )
    # nocov end
  }
  png::readPNG(src)
}

#' Path to the tractoverse meta hex logo
#'
#' Returns the file path for the tractoverse hex logo. The logo is shipped with
#' the package as a static PNG, so this function works with no generation step.
#'
#' @param path Where to write a copy of the logo. If `NULL` (default), returns
#'   the path of the file shipped in the installed package. If a path is given,
#'   the shipped logo is copied there and the copy's path is returned
#'   (invisibly).
#'
#' @return An absolute file path.
#' @export
#'
#' @examples
#' tractoverse_logo_file()
tractoverse_logo_file <- function(path = NULL) {
  src <- system.file("brand", "logos", "tractoverse.png", package = "tractoverse")
  if (!nzchar(src)) {
    # nocov start - unreachable: the logo always ships with the installed package
    stop(
      "tractoverse is not installed with the hex logo; reinstall the package.",
      call. = FALSE
    )
    # nocov end
  }
  if (is.null(path)) {
    return(src)
  }
  dir.create(dirname(path), showWarnings = FALSE, recursive = TRUE)
  file.copy(src, path, overwrite = TRUE)
  invisible(path)
}
