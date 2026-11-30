# The tractoverse meta hex logo

Returns the tractoverse hex logo (the dark meta-package sticker) as a
pixel array, ready to be embedded in plots and documents. The array is
in the same format as \`png::readPNG()\`: \`height x width x 4\`, RGBA
values in \\\[0, 1\]\\.

## Usage

``` r
tractoverse_logo()
```

## Value

A \`height x width x 4\` numeric array (RGBA, \\\[0, 1\]\\).

## Details

The logo is shipped with the package at
\`inst/brand/logos/tractoverse.png\` (and, for documentation builds, at
\`man/figures/logo.png\`). Use \[tractoverse_logo_file()\] when you need
the file path or want to copy the logo to a known location.

## Examples

``` r
logo <- tractoverse_logo()
dim(logo)
#> [1] 1024 1024    4
```
