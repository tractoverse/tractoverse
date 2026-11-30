## R CMD check results

0 errors | 0 warnings | 0 notes (blocking items below)

* R CMD check was run locally on the `tractoverse_0.1.0.tar.gz` source tarball
  with `--no-manual --as-cran` and returned **1 WARNING** from CRAN incoming
  feasibility (details below). Everything else, including the tinytest suite,
  is clean.

## CRAN incoming feasibility WARNING (to be resolved before submission)

* `Unknown, possibly misspelled, fields in DESCRIPTION: 'Remotes'` — the
  `Remotes:` field will be removed from DESCRIPTION before submission; it is
  only used for GitHub dev installs.

* `Strong dependencies not in the CRAN or BioC software repositories: master,
  rtists, toad, bot` — four of the six core packages are not yet on CRAN. The
  plan is for each of fiber, master, rtists, riot, toad, bot to be submitted to
  CRAN (fiber and riot are expected to be ready first; master, rtists, toad and
  bot are still in development). tractoverse will be submitted once all six are
  on CRAN.

## URL check note

* The README Code of Conduct link was 404 in a local `--as-cran` run because
  `CODE_OF_CONDUCT.md` was not yet on the default branch at check time; it ships
  in this repository on `main` (validated 200 after merge) and the check will
  be re-run at submission time.

## Reverse dependencies

Not applicable. tractoverse is a meta-package that installs and attaches its
six core packages (fiber, master, rtists, riot, toad, bot); it has no code of
its own beyond helpers such as `install_core_packages()` and the shared brand
objects, so there are no downstream reverse dependencies to check.

## Notes for CRAN maintainers

* tractoverse declares its six core packages in `Imports:` and attaches them on
  load (tidyverse convention). Nested packages are developed alongside this
  meta-package; `install_core_packages()` prefers the released CRAN version of
  each where available.

* This is a new submission.
