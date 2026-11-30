# Path to the tractoverse ecosystem diagram

Returns the file path for the ecosystem flowchart. The diagram is
shipped with the package as a static SVG, so this function works with no
generation step.

## Usage

``` r
tractoverse_ecosystem_file(path = NULL)
```

## Arguments

- path:

  Where to write a copy of the diagram. If \`NULL\` (default), returns
  the path of the file shipped in the installed package. If a path is
  given, the shipped diagram is copied there and the copy's path is
  returned (invisibly).

## Value

An absolute file path.

## Examples

``` r
tractoverse_ecosystem_file()
#> [1] "/home/runner/work/_temp/Library/tractoverse/brand/ecosystem.svg"
```
