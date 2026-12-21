# Unit tests for the tractoverse ecosystem diagram
#
# The canonical diagram is `inst/brand/ecosystem.svg` (a graphviz render
# hand-routed to zero crossings). `tractoverse_ecosystem()` must return its
# content verbatim; these tests check the shipped file's real invariants and
# the wrapper's fidelity.

shipped <- tractoverse_ecosystem_file()
expect_true(file.exists(shipped))
expect_match(shipped, "ecosystem\\.svg$")

shipped_md5 <- unname(tools::md5sum(shipped))

# 10 nodes, 18 edges: the full current dependency manifest
svg <- tractoverse_ecosystem()
expect_true(is.character(svg))
expect_true(nchar(svg) > 10000)
expect_length(gregexpr('class="node"', svg, fixed = TRUE)[[1]], 10)
expect_length(gregexpr('class="edge"', svg, fixed = TRUE)[[1]], 18)

# tractoverse_ecosystem() returns the shipped diagram byte-for-byte
expect_identical(svg, paste(readLines(shipped, warn = FALSE), collapse = "\n"))

# All ten nodes present (six core packages + S7/reticulate/rvtk hubs + meta)
for (label in c(
  "tractoverse",
  "fiber",
  "master",
  "rtists",
  "riot",
  "toad",
  "bot",
  "S7",
  "reticulate",
  "rvtk"
)) {
  expect_match(svg, paste0("<title>", label, "</title>"), fixed = TRUE)
}

# The three infrastructure hubs carry a visible solid border
hubs <- gregexpr('<title>(S7|reticulate|rvtk)</title>', svg)[[1]]
expect_true(length(hubs) == 3)
expect_length(
  gregexpr('stroke="#64748b" stroke-width="1.6"', svg, fixed = TRUE)[[1]],
  3
)

# 18 edges means both directions of the manifest are drawn
expect_length(gregexpr('class="edge"', svg, fixed = TRUE)[[1]], 18)
expect_match(svg, "tractoverse&#45;&gt;fiber", fixed = TRUE)
expect_match(svg, "master&#45;&gt;fiber", fixed = TRUE)
expect_match(svg, "riot&#45;&gt;rvtk", fixed = TRUE)
expect_match(svg, "bot&#45;&gt;reticulate", fixed = TRUE)

# tractoverse_ecosystem_file() copies to a user path
dest <- tempfile(fileext = ".svg")

result <- tractoverse_ecosystem_file(dest)

expect_true(file.exists(dest))
expect_identical(result, dest)
expect_identical(unname(tools::md5sum(dest)), shipped_md5)
