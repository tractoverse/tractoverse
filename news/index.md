# Changelog

## tractoverse (development version)

- [`tractoverse_logo()`](https://tractoverse.github.io/tractoverse/reference/tractoverse_logo.md)
  returns the meta hex logo as a pixel array and
  [`tractoverse_logo_file()`](https://tractoverse.github.io/tractoverse/reference/tractoverse_logo_file.md)
  returns (or copies) its path, matching the
  `tractoverse_ecosystem[_file]()` pattern for the shared brand assets.
- The meta hex logo shipped with the package was regenerated from
  scratch (`data-raw/compose-hex-logo.R`, deterministic, base R + png)
  and now matches the artwork’s six signature-colour strand bundles
  radiating from the centre to the vertex discs.
- [`tractoverse_ecosystem()`](https://tractoverse.github.io/tractoverse/reference/tractoverse_ecosystem.md)
  rebuilds the tractoverse ecosystem flowchart as a static SVG string,
  using the shared brand palette.
- [`tractoverse_ecosystem_file()`](https://tractoverse.github.io/tractoverse/reference/tractoverse_ecosystem_file.md)
  returns the path to the SVG shipped with the package, or copies it to
  a user-chosen path.
- The test suite moved from testthat to tinytest (unit tests live in
  `inst/tinytest/`, new tests cover the logo and brand helpers).
- riot now requires v1.2.0 (the `read_bundle()`/`write_bundle()` I/O
  surface; the S7 model lives in fiber).
- toad now requires v0.1.0 (renamed from `mascot`, MIT-licensed code,
  new `import_bundle()` API and per-subject `TractSeg` dataset).

## tractoverse 0.1.0

- Initial release of the tractoverse meta-package: installs and, with
  [`library(tractoverse)`](https://github.com/tractoverse/tractoverse),
  attaches the six core packages (fiber, master, rtists, riot, toad,
  bot) in one call.

- [`install_core_packages()`](https://tractoverse.github.io/tractoverse/reference/install_core_packages.md)
  installs any selection of the family, preferring the CRAN release and
  falling back to the development version on GitHub when a package is
  not (yet) on CRAN.

- [`tractoverse_packages()`](https://tractoverse.github.io/tractoverse/reference/tractoverse_packages.md)
  lists the family with each package’s role.

- The shared tractoverse brand (colors, theme and logo family) ships in
  the package
  ([`tractoverse_brand()`](https://tractoverse.github.io/tractoverse/reference/tractoverse_brand.md),
  [`tractoverse_theme()`](https://tractoverse.github.io/tractoverse/reference/tractoverse_theme.md))
  as a single source of truth reused by the individual package websites
  and applications.
