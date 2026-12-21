# The tractoverse ecosystem diagram

Builds the tractoverse ecosystem flowchart as a static SVG string. The
diagram places the \`tractoverse\` meta-package on the left, the six
core packages on a central column, and the external \`fiber\` backbone
and \`rvtk\` infrastructure on the right, with the dependency edges
among them.

## Usage

``` r
tractoverse_ecosystem()
```

## Value

A single string holding the SVG markup.

## Details

The output is a standalone SVG (no external assets) meant to be embedded
in web pages and documents. It matches, pixel for pixel, the
\`ecosystem.svg\` shipped with the package; see the package-level note
for the two deliberate ink fixes.

## Examples

``` r
svg <- tractoverse_ecosystem()
cat(substr(svg, 1, 80), "...\n")
#> <?xml version="1.0" encoding="UTF-8" standalone="no"?>
#> <!DOCTYPE svg PUBLIC "-// ...
```
