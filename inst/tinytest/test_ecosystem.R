# Unit tests for the tractoverse ecosystem diagram

# tractoverse_ecosystem() produces the expected structure
svg <- tractoverse_ecosystem()

expect_true(is.character(svg))
expect_true(nchar(svg) > 10000)

# Single SVG root, standalone
expect_match(svg, '^<svg id="diagram"')
expect_match(svg, "</svg>$")

# The 8 nodes and 11 edges of the diagram
expect_length(gregexpr('class="node default ', svg, fixed = TRUE)[[1]], 8)
expect_length(gregexpr('data-et="edge"', svg, fixed = TRUE)[[1]], 11)

# All seven colored labels carry pure-black ink, rvtk keeps subdued ink
expect_length(gregexpr("fill:#000000 !important", svg, fixed = TRUE)[[1]], 7)
expect_match(svg, ">rvtk</text>", fixed = TRUE)
expect_match(svg, "fill:#333333 !important", fixed = TRUE)

# macOS Quick Look/Preview renders black: no per-class color rules remain
expect_false(grepl(".fiber>*", svg, fixed = TRUE))
expect_false(grepl(".fiber span", svg, fixed = TRUE))

# Every core package node (and the tractoverse hub) wraps its whole card in a
# link to that package's website; the external rvtk node has no site to link
# to and stays bare.
expect_length(
  gregexpr('<a href="https://tractoverse.github.io/', svg, fixed = TRUE)[[1]],
  7
)
for (pkg in c(
  "tractoverse",
  "fiber",
  "master",
  "rtists",
  "riot",
  "toad",
  "bot"
)) {
  expect_match(
    svg,
    paste0('<a href="https://tractoverse.github.io/', pkg, '/"'),
    fixed = TRUE
  )
}
expect_false(grepl('<a href="[^"]*"[^>]*><g class="node default rvtk"', svg))

# The shipped diagram stores coordinates as mermaid emitted them (JS shortest
# round-trip, e.g. 408.9289321881345) while the generator prints doubles with
# R's %.17g (408.92893218813452). Both parse to the same double; normalize to
# compare geometry, not formatting.
normalize_coords <- function(x) {
  nums <- regmatches(x, gregexpr("-?[0-9]+(\\.[0-9]+)?", x, perl = TRUE))[[1]]
  paste(
    vapply(nums, function(n) sprintf("%.6f", as.numeric(n)), character(1)),
    collapse = " "
  )
}

edge_paths <- function(x) {
  d <- regmatches(x, gregexpr('d="M[^"]*"', x, perl = TRUE))[[1]]
  d[grepl('^d="M[0-9]', d)]
}

node_transforms <- function(x) {
  regmatches(
    x,
    gregexpr(
      'transform="translate\\(-?[0-9]+\\.?[0-9]*, -?[0-9]+\\.?[0-9]*\\)"',
      x,
      perl = TRUE
    )
  )[[1]]
}

# tractoverse_ecosystem() rebuilds the shipped diagram's geometry
svg <- tractoverse_ecosystem()
shipped <- readChar(
  tractoverse_ecosystem_file(),
  nchars = file.info(tractoverse_ecosystem_file())$size
)

# Same 11 edge routes, straight and chamfered corners included.
expect_identical(
  unname(vapply(edge_paths(svg), normalize_coords, character(1))),
  unname(vapply(edge_paths(shipped), normalize_coords, character(1)))
)

# Same nodes, same centers (the tractoverse hub on the left, the core family
# on the middle column, fiber and rvtk on the right).
expect_identical(
  unname(vapply(node_transforms(svg), normalize_coords, character(1))),
  unname(vapply(node_transforms(shipped), normalize_coords, character(1)))
)

# tractoverse_ecosystem_file() returns the shipped diagram
path <- tractoverse_ecosystem_file()

expect_true(file.exists(path))
expect_match(path, "ecosystem\\.svg$")
# Package resources load from the installed copy or the source tree under
# load_all(); either way the file is the canonical diagram.
expect_true(file.info(path)$size > 10000)

# tractoverse_ecosystem_file() copies to a user path
dest <- tempfile(fileext = ".svg")

result <- tractoverse_ecosystem_file(dest)

expect_true(file.exists(dest))
expect_identical(result, dest)
expect_identical(
  unname(tools::md5sum(dest)),
  unname(tools::md5sum(tractoverse_ecosystem_file()))
)
