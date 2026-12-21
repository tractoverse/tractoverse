# The tractoverse ecosystem diagram.
#
# The canonical diagram is `inst/brand/ecosystem.svg`: a single graphviz
# render (source: `data-raw/ecosystem-diagram.gv`) hand-routed to zero edge
# crossings. `tractoverse_ecosystem()` returns its content verbatim, so the
# string returned and the file shipped can never drift apart.

#' The tractoverse ecosystem diagram
#'
#' Returns the tractoverse ecosystem diagram as a static SVG string. The
#' diagram places the `tractoverse` meta-package on the left, the six core
#' packages on a central column, and the external `fiber` backbone and `rvtk`
#' infrastructure on the right, with the dependency edges among them.
#'
#' The returned markup is byte-identical to the `ecosystem.svg` shipped in
#' `inst/brand/` (an 18-edge render with zero crossings and solid hub
#' borders).
#'
#' @return A single string holding the SVG markup.
#' @export
#'
#' @examples
#' svg <- tractoverse_ecosystem()
#' cat(substr(svg, 1, 80), "...\n")
tractoverse_ecosystem <- function() {
  src <- tractoverse_ecosystem_file()
  if (!file.exists(src)) {
    # nocov start - unreachable: the diagram always ships with the installed package
    stop(
      "tractoverse is not installed with the ecosystem diagram; ",
      "reinstall the package.",
      call. = FALSE
    )
    # nocov end
  }
  paste(readLines(src, warn = FALSE), collapse = "\n")
}

#' Path to the tractoverse ecosystem diagram
#'
#' Returns the file path for the ecosystem flowchart. The diagram is shipped
#' with the package as a static SVG, so this function works with no
#' generation step.
#'
#' @param path Where to write a copy of the diagram. If `NULL` (default),
#'   returns the path of the file shipped in the installed package. If a path
#'   is given, the shipped diagram is copied there and the copy's path is
#'   returned (invisibly).
#'
#' @return An absolute file path.
#' @export
#'
#' @examples
#' tractoverse_ecosystem_file()
tractoverse_ecosystem_file <- function(path = NULL) {
  src <- system.file("brand", "ecosystem.svg", package = "tractoverse")
  if (!nzchar(src)) {
    # nocov start - unreachable: the diagram always ships with the installed package
    stop(
      "tractoverse is not installed with the ecosystem diagram; ",
      "reinstall the package.",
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
