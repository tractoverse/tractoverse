# Tractoverse — project memory

Working notes for building the tractoverse R package family and its
shared brand. This file holds **durable, cross-task project facts** only
— things that are useful to a prompt regardless of the specific task.
Task-specific decisions and the running to-do list live in
[DECISIONS.md](https://tractoverse.github.io/tractoverse/DECISIONS.md)
(git-versioned, `Rbuildignore`’d).

The brand artifacts (final logos + `_brand.yml` + theme) live in
`inst/brand/` as the single source of truth; each package consumes them.

## Package family (roles)

tractoverse is a curated family of R packages for diffusion MRI
tractography, modeled on the tidyverse. The roles, as decided:

| Package | Role |
|----|----|
| fiber | Handles **data structures** to host tractography data (S7: `streamline`, `bundle`, `bundle_set`) |
| master | Handles **simulation** of streamlines/bundles/bundle sets, with possibly microstructural parameters superimposed (merges the current `midi` package, which handles simulation of said microstructure) |
| rtists | Handles **visualization** (interactive 3D) |
| riot | Handles **data I/O** (through `rvtk`) |
| toad | **Tractography Open Atlases Data** — companion dataset package (new name for the old `mascot` package, renamed because “mascot” is retained for Matrix Science’s mascot software, <https://www.matrixscience.com/mascot_support_v2_6.html>) |
| bot | **Bundle Optimal Transport** — implements statistical methods for tractography data |

## Signature palette (single source of truth, matches `inst/brand/_brand.yml`)

| Package | Signature color |
|---------|-----------------|
| fiber   | `#59aaea`       |
| master  | `#ff9441`       |
| rtists  | `#a980fc`       |
| riot    | `#3ec4b2`       |
| toad    | `#ffcf1b`       |
| bot     | `#3fb950`       |

Each package’s logo name, tract glyph, and FontAwesome icon all use the
package’s signature color. Per-package background tints and FA icons are
recorded in the logo build notes in DECISIONS.md.

## Working conventions

- **R is the live workspace.** The running R session is the workspace;
  the assistant **cannot see rendered images**, so anything visual is
  validated by measurable pixel properties plus user feedback on the
  Positron Plots pane.

- **License: MIT** (meta-package, `MIT + file LICENSE`). Before shipping
  anything that vendors/bundles third-party code (from
  `astamm.github.io` / the rtists package, or any other project), verify
  every vendored file’s license permits the exact use
  (embedding/minification/re-export) and record provenance in
  `inst/brand/NOTICE`. See also the global licensing rule in user
  memory.

- **Do not** use any external reference image (license may be
  incompatible).

- **Do not** edit rtists source (used as a library, not vendored).

- **Solo PR merges work via admin exemption:** every tractoverse repo’s
  branch protection has `enforce_admins: false`, so astamm (sole admin)
  bypasses the 1-required-review rule and can merge their own PRs. Use
  `gh pr merge <n> --merge --admin` (or the web UI’s admin override);
  this is how riot and toad brand PRs were merged. Standard merge
  commit, not squash. No protection change is needed for a solo
  contributor.

- **Branch protection needs ≥1 real R source file:** a bare skeleton
  package with an empty `R/` dir (no source) fails BOTH required
  toad/base-6 CI checks — test-coverage’s covr errors
  (`cannot open '.../R/<pkg>'`) and R-CMD-check’s
  `no parsed files found` + example `unstated dependencies` WARNING
  (with `error_on=warning` → exit 1). Land at least one real R file
  (e.g. a placeholder export) via a PR and get CI green BEFORE applying
  protection to a branch, or the required checks can never pass. (Found
  when protecting bot’s `main`.)

- **Keep responses in small chunks.** When reading large files or
  writing multi-file changes (e.g. editing a long workflow YAML or an R
  package across several files), work in small batches and keep each
  response short — one or two tool calls per response, verify with
  `git diff` between edits, and split implementation into multiple
  sequential responses rather than one long turn. Long single-turn
  outputs hit the per-response token limit and truncate mid-work (hit
  while implementing `R/pyramid.R` in `master`, 2026-11-24).

- RNG seeds must be a random integer in 1–10,000 (never 123/42/etc.).

- Prefer [`file.exists()`](https://rdrr.io/r/base/files.html) over
  [`dir.exists()`](https://rdrr.io/r/base/files2.html) for existence
  checks.

- **Filename convention: dashes, not underscores** in `data-raw/`
  scripts (e.g. `compose-logo.R`, `crown-sample.R`, `build-scene.R`,
  `logo-family.R`, `screenshot.R`). R **function/object names stay
  snake_case** (e.g. `compose_logo()`, `crown_sample()`), as do
  variables, fields, and `.R` files outside `data-raw/` (e.g. package
  `R/` files). Apply dashes broadly to future multi-word script/resource
  filenames unless a convention (e.g. an existing package layout)
  mandates underscores.

## Testing & coverage (PRs \#16, \#17, merged)

- **Unit tests use tinytest, not testthat** (converted 2026-11-30, PR
  \#16). Tests live in `inst/tinytest/test_*.R`, run by the
  `tests/tinytest.R` runner
  (`if (requireNamespace("tinytest", quietly = TRUE)) tinytest::test_package("tractoverse")`).
  CI greps `tinytest.Rout*` and `*_tests.Rout*` (test-coverage.yaml),
  never `testthat.Rout*`.
- **tinytest mechanics**: `test_package()` stops on failure in
  non-interactive sessions; bare `expect_*` calls only (a
  `tinytest::expect_*` double-colon warns “results not collected”);
  there is NO `expect_gt()`/`expect_type()` — use `expect_true()` with a
  comparison instead.
- **Coverage is pinned to 100%** (PR \#17) via `# nocov start/end`
  around genuinely untestable branches: defensive
  [`stop()`](https://rdrr.io/r/base/stop.html)s for missing assets
  ([`tractoverse_logo()`](https://tractoverse.github.io/tractoverse/reference/tractoverse_logo.md),
  [`tractoverse_logo_file()`](https://tractoverse.github.io/tractoverse/reference/tractoverse_logo_file.md),
  [`tractoverse_ecosystem_file()`](https://tractoverse.github.io/tractoverse/reference/tractoverse_ecosystem_file.md)),
  the real-install loop body in
  [`install_core_packages()`](https://tractoverse.github.io/tractoverse/reference/install_core_packages.md),
  and the network-only `@CRAN@`/NULL mirror fallback in `.on_cran()`.
  `test_startup.R` covers the `.onAttach()` early return via
  [`withVisible()`](https://rdrr.io/r/base/withVisible.html) +
  `DEVTOOLS_LOAD=tractoverse`; `test_install.R` exercises `.on_cran()`
  against a **local fake CRAN repo**.
- **Windows portability of fake-CRAN tests**:
  `paste0("file://", tempdir())` is malformed on Windows; use
  `as_file_repo()` (`normalizePath(winslash = "/")` +
  `paste0("file:///", p)`) and pin `options(pkgType = "source")`.

## CRAN release (v0.1.0, in progress)

- **CRAN status (2026-12-22)**: fiber 0.3.0, riot 1.2.3, rtists 0.1.0
  are published. master 0.1.0, toad 0.1.0, bot 0.1.0 are submitted and
  sitting in CRAN `incoming/newbies` (not yet published). The
  meta-package’s own submission stays blocked until those three publish
  — CRAN rejects a meta-package whose Imports include non-CRAN strong
  deps.

- **`Remotes:` must be removed from DESCRIPTION before submission** —
  CRAN’s incoming check flags it (“Unknown, possibly misspelled,
  fields”); it exists only for GitHub dev installs.

- The org-root URL `https://tractoverse.github.io/` is a 404 (no Pages
  site at the org root): use
  `https://tractoverse.github.io/tractoverse/` instead. Fixed everywhere
  in PR \#18 (DESCRIPTION URL, `man/tractoverse-package.Rd`, README/qmd,
  `inst/brand/_brand.yml` `meta.link.home`).

- `CODE_OF_CONDUCT.md` lives at repo root and is `.Rbuildignore`’d (kept
  on GitHub + pkgdown site, excluded from the CRAN tarball to avoid the
  “non-standard file at top level” NOTE). README links it via the GitHub
  blob URL (always 200 after push), not the pkgdown URL (site may lag).

- `cran-comments.md` is the maintainer-facing check log
  (`.Rbuildignore`’d).

- Local check command: `R CMD build .` then
  `R CMD check --as-cran --no-manual tractoverse_0.1.0.tar.gz`, with
  pandoc on PATH from
  `/Applications/Positron.app/Contents/Resources/app/quarto/bin/tools/aarch64`
  (Quarto-bundled; without it the README/NEWS check is skipped as a
  NOTE).

- **Badges** go in `README.qmd` (source of truth) inside the
  `<!-- badges: start -->` / `<!-- badges: end -->` block, and
  `README.md` is regenerated with quarto. CI badges link to the workflow
  page
  (`https://github.com/<org>/<repo>/actions/workflows/<workflow>.yaml/badge.svg`);
  the Codecov badge links to `https://app.codecov.io/gh/<org>/<repo>`
  and **must be branch-pinned** to the default branch:
  `https://codecov.io/gh/<org>/<repo>/branch/main/graph/badge.svg`. The
  unpinned `.../graph/badge.svg` renders codecov’s stored default
  branch, which can be stale after a repo rename (toad showed 38% while
  `main` was at 100%; see DECISIONS.md). Add the CRAN status badge
  (`https://www.r-pkg.org/badges/version/<pkg>`) only after the package
  is on CRAN — it 404s/500s before publication.

## Website & vignettes (pkgdown, PRs \#19-#21, merged)

- **Three quarto vignettes** live in `vignettes/` (`tractoverse.qmd`
  “Get started”, `packages.qmd` “The core packages”,
  `tractoverse-api.qmd` “For contributors”). They are `.Rbuildignore`’d
  (`^vignettes$`) so they stay out of the CRAN tarball but build on the
  pkgdown site — a deliberate decision: vignettes reach the public site,
  the tarball stays lean.
- **Navbar structure** (`_pkgdown.yml`): `intro` (Get started) is a flat
  link; Packages and Articles are **pure dropdown buttons** (no `href`,
  a `<button>` with `menu:` items) so clicking them never opens a
  landing page. Articles dropdown lists only the two non-intro
  vignettes; Get started is already the first navbar item.
  `_pkgdown.yml` gets the default navbar components (reference,
  packages, articles, news) explicitly so the “Articles” tab becomes a
  text+menu component.
- **Quarto vignette links differ from Rmd**: pkgdown rewrites relative
  links only for `.Rmd` vignettes, never for quarto `.qmd` ones. Author
  `.qmd` links in the form the built page needs: `../reference/foo.html`
  for reference pages, bare `packages.html` / `tractoverse-api.html` for
  sibling articles. The ecosystem card in `tractoverse.qmd` wraps
  `cat(tractoverse_ecosystem())` in a white `div` (`echo: false`)
  because the SVG has black-ink labels that vanish on the darkly theme.
- `articles/index.html` is always generated by pkgdown even when unused;
  no navbar item links to it.
- **pkgdown quirks**: needs pandoc on PATH (see CRAN release notes);
  `pkgdown::check_pkgdown(".")` is the config sanity check. Article
  index sections are ordered via the `articles:` config block (title +
  desc + contents), not the alphabetical default.

## Logo pipeline

The full 6-package logo family is regenerated from scratch by a single
driver: `Rscript data-raw/logo-family.R` (from repo root; `--pkg fiber`
smoke-tests one). The canonical pipeline, approved art direction, and
build details are recorded in DECISIONS.md under *Logo family*.

## ecosystem.svg hand-routing runbook (2026-12-21)

- Token-limit protocol (recurring): never dump raw SVG path `d` strings
  — print compact vertex lists/counts only (≤1–5 lines); ≤2 tool calls
  per response; a truncated turn is a scope signal, shrink the next
  step, don’t re-emit; batch independent calls together. Record protocol
  entries here in AGENTS.md (user preference), not DECISIONS.md.
- Clean 1-crossing .gv is data-raw/ecosystem-diagram.gv (win-clean form:
  invis rank chains only, no force-vertical block, no dup
  tractoverse-\>fiber). Renders 18 edges, 1 crossing (7x16:
  master-\>fiber descent x=450 x bot-\>S7 y=-137).
- .gv-level port hints fail (headport=n -\> 7/14 crossings); the fix is
  hand-routing the SVG via a self-contained script (explicit polylines
  in absolute coords + arrowhead-polygon translation + check4 verify).
- Final route for current render: tv-\>fiber lane y=-190; master-\>S7
  y=-119; riot-\>rvtk y=-437; bot-\>fiber y=-195; master-\>fiber
  rerouted to x=698 (frees bot-\>fiber, kills 7x16) -\> expect 0
  crossings.
- SOLVED 2026-12-21: clean render reached 0 crossings. Final hand-route
  (brand-routed3.svg, saved from clean-current.svg): only master-\>fiber
  and rtists-\>fiber change — both descend between bot-\>S7’s end
  (x=694) and rtists-\>S7’s descent (x=739.1): master-\>fiber
  \[(453,-128) -\> (710,-128) -\> (710,-190) -\> (701,-190)\],
  rtists-\>fiber \[(445,-18) -\> (725,-18) -\> (725,-200) -\>
  (701,-200)\]; arrowhead polygons translated by endpoint delta. .gv
  stays 1-crossing generator source; shipped SVG is the hand-routed
  render. route-clean.py in scratch holds the router logic.
- DONE 2026-12-21: ecosystem diagram at 0 crossings. Canonical SVG (md5
  043ed8a0…) shipped byte-identical to inst/brand/, man/figures/,
  astamm.github.io/talks/2026-11-26-tractoverse/,
  tractoverse.github.io/. R/ecosystem.R is now a thin wrapper
  (tractoverse_ecosystem() returns inst/brand/ecosystem.svg content
  verbatim; mermaid emulator deleted). test_ecosystem.R rewritten: 27
  tests, all pass (10 nodes/class=“node”, 18 edges/class=“edge”, 3 hub
  borders \#64748b, byte-identical vs shipped, file-copy md5). Coverage
  98.78%: pre-existing zero on R/attach.R same_library line 23 (out of
  scope; CI pins 100% so revisit).
