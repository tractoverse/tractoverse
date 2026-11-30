# Unit tests for install_core_packages() and its CRAN-availability helper

# Build a portable file:// URL for a local fake repository (Windows needs an
# extra slash, and tempdir() on Windows uses backslashes).
as_file_repo <- function(path) {
  p <- normalizePath(path, winslash = "/")
  if (.Platform$OS.type == "windows") paste0("file:///", p) else paste0("file://", p)
}

# Unknown package names are rejected before anything is installed
expect_error(
  install_core_packages(c("fiber", "not-a-package")),
  pattern = "Unknown tractoverse package"
)

# An already-installed core package is skipped (no install side effects)
repo <- tempfile()
dir.create(file.path(repo, "src/contrib"), recursive = TRUE)
writeLines(
  c("Package: fiber", "Version: 9.9.9", "License: MIT"),
  file.path(repo, "src/contrib", "PACKAGES")
)

res <- install_core_packages("fiber", repos = as_file_repo(repo))
expect_identical(res, c(fiber = "already_installed"))

# .on_cran() finds the intersection with the configured repository. Force the
# source layout so the test is identical on all platforms (Windows defaults to
# a binary layout with a different path).
old_pkg_type <- getOption("pkgType")
options(pkgType = "source")
on.exit(options(pkgType = old_pkg_type), add = TRUE)

expect_identical(
  tractoverse:::.on_cran(c("fiber", "bot"), c(CRAN = as_file_repo(repo))),
  "fiber"
)

unlink(repo, recursive = TRUE)

# A failing repository query falls back to "assume GitHub", with a warning
bad_repo <- tempfile()
dir.create(file.path(bad_repo, "src/contrib"), recursive = TRUE)

expect_warning(
  tractoverse:::.on_cran(c("fiber", "bot"), c(CRAN = as_file_repo(bad_repo))),
  pattern = "Could not query CRAN availability"
)

unlink(bad_repo, recursive = TRUE)
