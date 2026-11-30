# Path to the tractoverse meta hex logo

Returns the file path for the tractoverse hex logo. The logo is shipped
with the package as a static PNG, so this function works with no
generation step.

## Usage

``` r
tractoverse_logo_file(path = NULL)
```

## Arguments

- path:

  Where to write a copy of the logo. If \`NULL\` (default), returns the
  path of the file shipped in the installed package. If a path is given,
  the shipped logo is copied there and the copy's path is returned
  (invisibly).

## Value

An absolute file path.

## Examples

``` r
tractoverse_logo_file()
#> [1] "/home/runner/work/_temp/Library/tractoverse/brand/logos/tractoverse.png"
```
