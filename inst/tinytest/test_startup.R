# Unit tests for package startup and the unused-imports guard

# .onAttach() skips attaching when the package is loaded for tests
old <- Sys.getenv("DEVTOOLS_LOAD", unset = NA_character_)
Sys.setenv(DEVTOOLS_LOAD = "tractoverse")
res <- withVisible(tractoverse:::.onAttach())
expect_false(res$visible)
expect_true(tractoverse:::is_loading_for_tests())
if (is.na(old)) {
  Sys.unsetenv("DEVTOOLS_LOAD")
} else {
  Sys.setenv(DEVTOOLS_LOAD = old)
}

# The unused-imports guard resolves one symbol from each core package, keeping
# R CMD check happy about the Imports field while the family is attached on
# load rather than called with ::.
expect_identical(
  tractoverse:::ignore_unused_imports(),
  bot::gmm_distance
)

# same_library() attaches a package whose namespace is already loaded, using
# the namespace's library location so library() finds it (the loaded-namespace
# branch of the loc lookup).
if ("package:fiber" %in% search()) {
  detach("package:fiber", character.only = TRUE)
}
requireNamespace("fiber", quietly = TRUE)
expect_false("package:fiber" %in% search())
tractoverse:::same_library("fiber")
expect_true("package:fiber" %in% search())
detach("package:fiber", character.only = TRUE)
