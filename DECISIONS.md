# Tractoverse — recorded decisions & running task list

This file holds **task-specific decisions** and the **running to-do list** for
tractoverse. It is git-versioned but excluded from the R build via
`.Rbuildignore`. Durable, cross-task project facts live in
[AGENTS.md](AGENTS.md) (which is prepended to every prompt and should stay lean).

## Running task list

Meta-package build-out (in progress). Status: `[ ]` = open, `[x]` = done,
`[~]` = in progress.

- [x] Clean `data-raw/` to a minimal set regenerating the whole logo family.
- [x] Rename `data-raw/` scripts to representative, dash-prefixed filenames
      (function/object names stay snake_case).
- [x] Split task-specific decisions/todo out of AGENTS.md into this file
      (git-versioned, Rbuildignore'd). **(this file)**
- [x] Replace the Python `screenshot.py` with an R script using webshot2
      (now `screenshot.R`, driven by chromote, the webshot2 browser lib).
- [~] Rename `{mascot}` to `{toad}` (Tractography Open Atlases Data).
      Meta-package + logo done; mascot repo local package rename + disk
      folder mascot/ -> toad/ done (committed 841efdb); **GitHub repo
      rename tractoverse/mascot -> tractoverse/toad still pending** (after it,
      .git/config origin and the release-download URLs already point to toad and
      will follow the redirect).
- [x] Install core packages preferably from CRAN if available, else main branch
      of repo -> add `install_core_packages()` (committed b41c15d). Note: bot's
      default branch is `master` (only family member not on `main`), so a
      `branch="main"` default fails for bot; install via `ref="master"`.
- [x] Confirm MIT licensing is appropriate for the pieces involved. MIT is
      appropriate (see *MIT licensing decision* below). tractoverse ships only
      in-house artwork (logos/theme/palette from the user's own useR! 2026
      talk) plus Font Awesome Free icon glyphs embedded in the logos (CC BY 4.0
      with attribution recorded in inst/brand/NOTICE). No third-party
      JS/CSS/fonts are bundled: three.js stays in rtists (MIT, not
      redistributed here), and Inter/JetBrains Mono are loaded at runtime from
      Google Fonts (SIL OFL 1.1), not vendored.
- [x] Roxygenize/document (bot + master installable), add README +
      `_pkgdown.yml` + brand. `.onAttach()` hook attaches the 6 core packages
      (tidyverse-style). R CMD check: 0 WARNING, 2 deliberate NOTEs (Imports
      unused for meta-package; .onAttach changes search path). pkgdown site
      builds cleanly with the dark brand (see *pkgdown dark theme* note below).
- [x] Update package roles across AGENTS.md / other files to the agreed role text.

**Item 7 — 6-package docs/brand + protection campaign** (one package at a time,
pausing before each `master`→`main` rename for approval):
- [x] Fix CI macOS link error (drop `-Wl,-all_load` on static VTK link) — rvtk
      PR #6 (`fix/macos-all-load`, base `main`).
- [x] Fix CI `bot::optimal_transport` missing-export WARNING — bot PR #1
      (`placeholder/optimal-transport`, base `master`).
- [x] Add mermaid dependency diagram to tractoverse README.qmd + build_readme
      (committed 0824643, pushed to `step6-docs-brand`).
- [x] Decide branch protection: **per-repo, as in toad** (org rulesets blocked
      on free plan) — see *Branch protection* decision below.
- [x] tractoverse: push `cb7c4aa..0824643` to origin/step6-docs-brand (PR #1) —
      **PR #1 MERGED → main (2026-11-15)** via standard merge commit `4ffdb49`
      after re-pushing local `main`'s 5 previously-unpublished campaign commits
      (origin/main 1f32274). Added `workflow_dispatch` to R-CMD-check +
      test-coverage (`6748442`) so CI can be re-run manually on `main`. Merged
      branch deleted.
- [x] fiber: pkgdown dark brand (committed 5599b11 on
      `fix/bundle-set-methods-and-attributes`); **logo corrected** to authored
      `inst/brand/logos/fiber.png` + favicons regenerated + dropped obsolete
      `data-raw/logo-fiber.R` (committed f3da830). **Renamed `master`→`main`**
      (default branch now `main`; remote `master` deleted; local `main` tracks
      `origin/main`; CI triggers already list `main`) and applied the **toad-model
      protection** to `main` — fiber is protected per toad model (see *Branch
      protection*).
- [x] master (already on `main`): pkgdown dark brand + README (committed
      49d5b10); **logo corrected** to authored `inst/brand/logos/master.png` +
      favicons regenerated (committed 10d1ca2). **Protection applied to `main`**
      matching master's CI (pkgdown.yaml only, no R-CMD-check/test-coverage):
      1 approving review + required `pkgdown` status check (strict), force-push
      block, enforce-admins off — NOT the full toad 6-check model, since master
      does not run those checks.
- [x] rtists: pkgdown brand (`#a980fc`; dark darkly + arrow-dark theme,
      extra.scss tokens, authored logo at `man/figures/logo.png`, favicons,
      pkgdown in Suggests) committed on `fix/brand-docs` (PR #2). README.qmd
      already referenced the logo path (README.md now resolves it); no further
      build_readme needed. NOTE: `_pkgdown.yml` articles currently list only
      `rtists` — `rtists-api` must be readded once the `threejs-binary-backend`
      PR (#1, which introduces that vignette) is merged/reopened. **Renamed
      `master`→`main`** (default branch now `main`; remote `master` deleted;
      local `main` created from `origin/master`, now tracks `origin/main`, stale
      local `master` deleted; `origin/HEAD`→`main`) and applied the **full
      toad-model protection** to `main` (1 review + all 6 checks incl. devel,
      strict, force-push block, enforce-admins off). **CAVEAT: deleting remote
      `master` auto-CLOSED (did not merge) open PRs #1 (`threejs-binary-backend`)
      and #2 (`fix/brand-docs`); both were closed-not-merged with work preserved
      on the branches. Recovered by opening replacement PRs against `main`:
      **PR #3** = `fix/brand-docs` (brand work, corrected articles note) and
      **PR #4** = `threejs-binary-backend` (three.js backend, full original
      body restored) — both OPEN, unmerged. Old #1/#2 stay closed (history
      kept). `rtists-api` can only be added to `_pkgdown.yml` after #4 merges.**
- [x] riot: use_logo (**authored `inst/brand/logos/riot.png`**), README.qmd +
      build_readme, pkgdown brand (`#3ec4b2`), then `master`→`main` rename +
      protection. **COMPLETE (Nov 15).** Brand (PR #14) + a functional fix
      (PR #15) both merged onto `master`, then renamed `master`→`main` and
      protected. Sequence & caveats:
      - PR #14 (docs/brand only) initially FAILED all R-CMD-check jobs: a real
        pre-existing bug in `bundle_to_flat_list()` (R/bundle.R) read the
        per-streamline `@streamline_data` slots, which fiber's modern API hoists
        to the bundle level — so the bundle→flat-list round-trip silently dropped
        `streamline_data` columns. Riot's test_bundle.R lines 62-63/86 asserted
        the stale per-streamline semantics.
      - **Shipped the fix as a SEPARATE PR** (`fix/bundle-flatlist2` → master,
        **PR #15**), keeping concerns clean vs. the docs-only brand PR #14. Fix:
        `bundle_to_flat_list()` now reads bundle-level `x@streamline_data`
        (broadcasting `[[i]]` over `n_pts`) plus any not-lifted per-streamline
        keys via `setdiff`; test lines 62-63 switched to the public `[[` accessor.
        Full riot tinytest suite passes locally (111/111) and all CI checks green.
      - **Rebase-without-force-push:** after #15 merged, PR #14's branch still had
        the old base, so its re-run failed on the stale test. Couldn't force-push
        (policy). Fixed by **merging `origin/master` into `fix/brand`** (forward
        merge, non-force push) → branch inherits the fix, diff vs master stays
        docs-only, CI turns green, merge state CLEAN. (Retargeting a PR's head via
        `gh api` PATCH is NOT supported by GitHub; the merge approach is the way.)
      - Rename + protection applied to `main` (default_branch PATCH → `main`,
        origin/HEAD → `main`, remote & local `master` deleted, local `main`
        tracks `origin/main`), full toad-model protection (1 review, strict,
        force-push/deletion blocked, enforce-admins off). **DEVIATION from toad**
        (decided with user, stricter): riot's `main` requires **8** status checks
        (riot's full matrix incl. `ubuntu-latest (release) - without preinstalled
        VTK` and `pkgdown`), not the base 6.
- [x] toad (already on `main`): use_logo (**authored
      `inst/brand/logos/toad.png`**; currently uses a non-authored logo),
      README.qmd + build_readme, pkgdown brand (`#ffcf1b`). **DONE (Nov 15):**
      brand work on `fix/brand` → **PR #15 MERGED** (merge commit `2a76771`,
      merge commit, not squash — matches riot). Docs-only: authored logo →
      `man/figures/logo.png`, `pkgdown/extra.scss` `#ffcf1b` accent, dark brand
      `_pkgdown.yml`, favicons regenerated, `pkgdown` to Suggests; README.md
      verified in sync. All 8 CI checks passed. **Merge note — the 1-review rule
      is NOT a solo blocker:** `enforce_admins` is `false` on every tractoverse
      repo, so astamm (sole admin) bypasses the required-review check — that's
      how riot's #14/#15 were also merged by the author. CLI: `gh pr merge 15
      --merge --admin`. Web UI: admin sees the merge override. No protection
      change was needed (toad matches the family: 1 review, strict, checks =
      base 6).
- [x] bot (on `master`, bare skeleton pkg): use_logo (**authored
      `inst/brand/logos/bot.png`**), README.qmd + build_readme,
      pkgdown brand (`#3fb950`), DESCRIPTION license cleanup) — brand done,
      **PAUSE before `master`→`main` rename + protection**. **DONE (Nov 15):**
      brand work on `fix/brand`, **PR #2 MERGED** into `master` (merge commit
      `d39c0be`, standard merge). Docs-only: authored logo →
      `man/figures/logo.png` (240x277, bot-green `#3FB950` family verified),
      dark `_pkgdown.yml` + `pkgdown/extra.scss` (`#3fb950`) + favicons,
      README.qmd/README.md (honest stub status; **no badges** — bot has NO
      R-CMD-check/Codecov workflows, only pkgdown.yaml added), DESCRIPTION
      cleaned (placeholder → real text, `MIT + file LICENSE` + LICENSE file,
      `pkgdown` to Suggests), `.Rbuildignore` updated. **pkgdown check PASSED**
      (2m47s); PR was CLEAN/MERGEABLE (bot `master` unprotected → no review or
      `--admin` needed). Local `master` synced to `d39c0be`, `fix/brand`
      deleted. Deferred to rename+protection phase: live GitHub Pages
      deploy + the full CI matrix (R-CMD-check/test-coverage) bot still lacks.
  **RENAME + PROTECTION DONE (Nov 15):** bot `master`→`main` (default set via
  `gh repo edit --default-branch main`, origin/HEAD updated, old `master`
  deleted). Copied toad's pure-R CI into bot (R-CMD-check.yaml +
  test-coverage.yaml, checkout@v7 / check-r-package@v2 / codecov v7.1.1, plus
  `workflow_dispatch` trigger `0eb80c8`), `.gitignore` `docs`, pkgdown.yaml
  push → `[main]` (`91973b8`). **Blocker discovered:** bot `main` had an empty
  `R/` dir (no source at all) → both required checks failed (test-coverage covr
  `cannot open .../bot/R/bot`; R-CMD-check `no parsed files found` +
  `unstated dependencies` example WARNING with `error_on=warning`). Protection
  requires ≥1 real R source file. **Unlocked via PR #3** (`feat/optimal-
  transport-placeholder`, base `main`): ported `R/zzz.R` +
  `man/optimal_transport.Rd` (the `optimal_transport` stub from superseded PR
  #1, kept for the meta-package's `ignore_unused_imports()` →
  `bot::optimal_transport`), DESCRIPTION kept `RoxygenNote: 8.0.0` (removed
  roxygen 8.1.1's auto-added `Config/roxygen2/version` — campaign precedent).
  CI green (R-CMD-check 5/5 + test-coverage), merge commit `3bb27d9` (standard
  merge, main still unprotected). **Then applied base-6 protection to `main`**
  (toad template): 6 required status checks (5 R-CMD-check matrix +
  `test-coverage`), strict=true, 1 required approving review, dismiss_stale
  false, enforce_admins=false (solo bypass intact), force-push/deletion
  blocked. Local feat branch deleted. Note: PR #1 (`placeholder/optimal-
  transport`, base `master`) was closed-not-merged by the rename; its work is
  superseded by PR #3. Stale remote `placeholder/optimal-transport` branch left
  in place.
- [x] After rvtk #6 + bot #1 (now #3) merge, re-run tractoverse CI to confirm green.
      **CONFIRMED GREEN (Nov 15, workflow_dispatch on `main`): R-CMD-check all 5
      platforms incl. macOS (now pulling fixed rvtk `49b8cfc`), test-coverage, and
      pkgdown all pass. README.qmd/README.md (mermaid dependency diagram) shipped
      to `main` via PR #1.**
- [x] pkgdown SVG-favicon smart-quote fix (meta-package only): pkgdown 2.2.1's
      installed `BS5/templates/head.html` line 9 ships
      `<link rel="icon" type="”image/svg+xml”">` with typographic U+201D quotes —
      an **upstream pkgdown bug**, present in every package's *generated* `docs/`
      (browsers ignore the `type` attr, so it does not break rendering). Fixed
      locally by vendoring a byte-identical override at
      `pkgdown/templates/head.html` (line 9 quotes corrected to straight `"`;
      `^pkgdown$` in `.Rbuildignore` keeps it out of the built package). Only the
      meta-package gets the override (brand hub); the other package sites inherit
      the fix when pkgdown updates. **Upstream issue filed: r-lib/pkgdown#3038**
      (bug confirmed still present on pkgdown `main` in both BS3+BS5 head.html;
      no existing open issue). Override + note landed via PR #2.

## Decisions log

### MIT licensing decision (Step 5, closed)

The meta-package is `MIT + file LICENSE` (Copyright 2026 Aymeric Stamm). This is
appropriate: the package redistributes ONLY in-house artwork (logos, theme SCSS,
palette, all derived from the user's own useR! 2026 talk) plus Font Awesome Free
icon glyphs rasterized into the logos, which is permitted under CC BY 4.0 with
attribution (recorded in `inst/brand/NOTICE`, which also covers the three.js
render-scene provenance even though three.js is NOT redistributed here). No
third-party JS/CSS/fonts are bundled:
- **three.js** stays in rtists (MIT) — tractoverse ships only the PNG renders.
- **Inter / JetBrains Mono** are declared `source: google` and loaded at runtime
  from Google Fonts (both SIL OFL 1.1) — not vendored, so no redistribution
  concern. Switching to self-hosted copies later WOULD require OFL notice +
  rename compliance, so prefer keeping Google-hosted if possible.
- **pkgdown favicons** are rasterized from the in-house tractoverse logo by the
  RealFaviconGenerator service (attribution metadata embedded in
  `pkgdown/favicon/favicon.svg`); the output is the user's own artwork, so no
  third-party copyrightable content is introduced.
Re-check via `inst/brand/NOTICE` before shipping any new bundled asset (per the
global licensing rule).

### Branch protection (Item 7, decided)

- **Org-level repository rulesets require a paid GitHub Team plan** (free orgs
  only get classic per-repo branch protection). Org **Settings → Repository →
  Rulesets** (https://github.com/organizations/<org>/settings/repository/rules)
  is the correct location, but the UI blocks enforcement without the upgrade.
- **Decision: keep free per-repo protection, modeled on toad.** Apply the same
  policy to each remaining package as it completes its `master`→`main` rename
  (rtists, riot, bot). `tractoverse`, `master`, `toad`, `fiber` are already on
  `main`; toad and fiber are protected per the toad model, and master is
  protected matching its pkgdown-only CI (see the master item above for the
  deviation).
- **The toad model** (the template for every repo's default branch):
  - Required PR reviews: **1** approving review (dismiss-stale off, codeowner
    off, last-push-approval off).
  - Required status checks: `macos-latest (release)`, `windows-latest (release)`,
    `ubuntu-latest (devel)`, `ubuntu-latest (release)`,
    `ubuntu-latest (oldrel-1)`, `test-coverage` — with strict = true
    (require branches up to date).
  - Block force-pushes (non-fast-forward): on.
  - Enforce for admins: **off** (matches toad — admin escape hatch).
- **Revisit org-level rulesets if the org ever upgrades to Team** — a draft
  spec lives in the scratch copy of `tractoverse-ruleset.md` (not git-versioned).
- `mascot` → `toad` GitHub rename is still pending (see running task list); the
  `midi` repo is legacy (merged into `master`) and intentionally left unprotected
  unless it needs to be archived.

---

### pkgdown dark theme (pkgdown 2.2.1 architecture)

The dark brand for the pkgdown site is wired via `template.bootstrap: 5` +
`template.bootswatch: darkly` + `template.theme: arrow-dark` +
`pkgdown/extra.scss` in `_pkgdown.yml`.

**There is no separate `pkgdown.css` file in pkgdown 2.2.1 for Bootstrap 5.**
Custom Sass is compiled by bslib directly into
`docs/deps/bootstrap-5.3.8/bootstrap.min.css` (via `build_bslib()`). A "missing
pkgdown.css" therefore does NOT mean the theme failed — the compiled
`bootstrap.min.css` should contain `--bslib-preset-name: darkly`, the
`extra.scss` brand tokens (e.g. `#0d1117` bg, `#58a6ff` accent, `#161b22`
surface), and the `pre code span.*` arrow-dark highlighting rules. Verify by
grepping those markers in the compiled file.

`pkgdown/` being in `.Rbuildignore` is irrelevant: `bs_theme_rules()` reads
`pkg/extra.scss` via `pkg$src_path` from the source directory, not the
temp-installed library. `template.theme` (default `arrow-light`) controls the
syntax-highlight palette independent of the lightswitch toggle; set
`arrow-dark` for a dark shell.

`build_site()` reports an accessibility check for README images missing
alt-text — give the color swatches descriptive alt text (e.g. "fiber signature
color #59aaea").

---

### Filenames

- **Dashes, not underscores** for file/script/resource names (esp. in
  `data-raw/`); R function/object/variable names and `.R` files outside
  `data-raw/` stay snake_case. (Recorded here and in AGENTS.md for future tasks.)

---

### Codecov badge (toad, 2026-11-21)

- toad's Codecov badge showed `38%` while its `main` branch measured `100%`
  coverage (CI + v4 API + branch badge all confirmed 100%). **Root cause:** the
  codecov repo record keeps `master` as its default branch (left over from the
  old `mascot` repo; one stale session 2026-10-01 at 37.77%). The unpinned
  badge `https://codecov.io/gh/<org>/<repo>/graph/badge.svg` renders that
  stored default-branch aggregate; the branch-pinned form
  `.../branch/main/graph/badge.svg` renders the real `main` total.
- **Fix:** pin Codecov badges to the default branch — toad PR #18
  (`b842382`/`17b3a1f`), matching rtists' existing convention. fiber/riot/bot
  still use the unpinned form (their codecov default currently matches
  `main`).
- **Optional future cleanup (not done):** set Codecov's default branch to
  `main` in the Codecov web UI (Settings → Repositories) so unpinned URLs also
  resolve. Not required once badges are pinned.
- **How to add a badge**: convention recorded in AGENTS.md ("Badges").

---

## Logo family (approved art direction, light-bg redesign)

Task-specific logo build decisions — kept here, out of AGENTS.md, because they
are specific to the logo-generation task and its regeneration runs.

The 6 package logos share a common shell:

- **Elements (only 3):** the **package name** (much larger), a **glyph** (a
  transparent **symmetric pyramidal tract** that fans left/right and fills the
  hexagon), and a **FontAwesome icon** emblem.
- **Background:** white / light. **Border:** black hexagon `#111111`,
  **pointy-top**, `R = 300`, canvas `W = 520` (round(sqrt(3)*R)),
  `H = 600` (round(2*R)).
- **Cone glyph:** the **exact-symmetric butterfly** built from a single
  hemisphere via `mirror_x_side="L"` in `build-scene.R`: `bL = cl[iL]` (30
  crown-sampled CST_L streamlines) as the left wing, right wing =
  `mirror_x(bL)` reflected across X = 0. This gives a perfectly symmetric cone
  (the two anatomy halves differ and would otherwise render right-hemisphere-
  heavier). Rendered at `splay 0` (raw, uncanted anatomy), tinted with the
  package color.
- **Per-package color everywhere:** tract, name, and icon all use the package
  palette color.

### Emblem = FontAwesome icons

Use FontAwesome icons, per package (`fontawesome` v0.5.3; `rsvg` renders SVG →
600×600 RGBA PNG with the shape in the alpha channel, which is chroma-keyed
into an alpha mask and tinted with the package color):

| Package | FontAwesome icon |
|---------|------------------|
| riot   | `feather-pointed` |
| rtists | `palette` |
| bot    | `magnifying-glass-chart` |
| fiber  | `bezier-curve` |
| toad   | `book-atlas` |
| master | `blender` |

### Shared layout requirements

- **Horizontal centering of the tract is the common layout issue across all 6.**
  It is a *render/scene* rotational asymmetry (the two anatomy halves differ:
  left bundle 5577 streamlines, right 2397; right half comes out consistently
  denser ⇒ right-hemisphere-heavier in every render, e.g. LR occupancy ratio
  ~0.94–0.99). Bbox-centering alone leaves the glyph subtly off the hex's
  vertical axis. Guarantee the tract's **content centre-of-mass lands on the
  hex center (col W/2 = 260)** rather than centering only the bounding box.
- Vertical placement fills the pointy-top hexagon symmetrically (apexes near
  top/bottom).

### Render parameters (agreed)

- **30 streamlines per side** (`nL = 30`, `nR = 30`).
- **Downsampling is done in the densest areas on the top area** (the crown /
  uppermost part of each bundle), so the sparse fan stays even near the apex.
- **Re-implemented and PERSISTED** in `data-raw/crown-sample.R` (canonical):
  `crown_sample(bundle, n=30, z_frac=0.25)` selects the crown (points at
  Z >= zmin + 0.25*(zmax-zmin), the uppermost slab), orders streamlines by
  their crown fan position (mean X of their crown points), then takes
  DETERMINISTIC even spacing (~ns/n rank step) for full-width, even-near-apex
  coverage. `make_crown_strat(path, n)` writes the `list(iL=, iR=)` index rds.
  The selection is validated by measurable pixel properties + user review
  (measured span: left crown-X ~[-48.8,-11.1], peak-Z ~[50.4,77.1]).

### Build pipeline (canonical: `data-raw/`, driver = `logo-family.R`)

The minimal `data-raw/` set regenerates the full 6-package light-bg family from
scratch. Single entry point: `Rscript data-raw/logo-family.R` (from repo root;
`--pkg fiber` smoke-tests one). Runs the exact-symmetric butterfly:

1. `crown-sample.R` — `crown_sample()`, `make_crown_strat()`.
2. `build-scene.R` — `PALETTE`, `make_scene()` (`mirror_x_side="L"`
   single-hemisphere exact-symmetric butterfly: `bL = cl[iL]`, `bR =
   mirror_x(bL)` across X=0; `cam_view=c(0,1,0)`, `cam_up=c(0,0,1)`,
   `cam_dist=1.9`), `mirror_x()`, `patch_camera()`, `patch_axes()`,
   `mirror_depth()`, `splay_bundle()`.
3. `compose-core.R` (low-level raster helpers) + `compose-logo.R`
   (`compose_logo()`, `fa_tile()`), which chroma-keys the white tract from the
   black-bg screenshot and **centers the content centre-of-mass on col 260**.
4. `screenshot.R` — chromote (the webshot2 browser lib) + a Chrome-for-Testing
   build screenshots the served widget (`--use-gl=swiftshader`, 1200x1200
   viewport, DPR=2).
5. Widget is served in-process by **`httpuv::runStaticServer`** (no Python
   subprocess; `srv$getPort()` → `screenshot.R`; `on.exit(httpuv::stopServer)`).

**cl/cr sourcing**: `logo-family.R` loads CST_L/CST_R from the gitignored
`data-raw/.render/` cache (seeded: `HCP1065_CST_L.rds` 3.08MB / `CST_R.rds`
1.26MB). On a cold cache it pulls `toad::HCP1065_CST_L/R()` (GitHub-releases
download, no caching in toad) and caches ~4.3MB. Verified identical to `cl`
(5577) / `cr` (2397). `make_crown_strat` regenerates `.render/crown_strat_30.rds`.

Outputs → `inst/brand/logos/{pkg}.png` + `tractoverse.png` (1290x1680 white,
2x3 grid on a 600x520 canvas at 1-based origins: fiber(30,30), master(30,580),
rtists(30,1130), riot(660,30), toad(660,580), bot(660,1130)).

**Determinism**: screenshot, compose, and crown-strat are all deterministic (two
screenshots of one scene are byte-identical; crown indices reproduce exactly
from the cached bundles). Regenerated logos should be structurally identical to
the shipped ones (tract axis col 260, same bbox, glyph fills the hexagon);
verify visually via the Positron Plots pane before overwriting
`inst/brand/logos/` (back up first).

## 2026-12: meta logo on a brand-black rounded-square tile

The meta hex logo (`inst/brand/logos/tractoverse.png` ==
`man/figures/logo.png`) is now self-contained on any background: the artwork
(hexagon outlines, disc centers, strand bundles, all 6 palette colors) is
unchanged, but the canvas background moved from opaque `#121C18` to the brand
`black` `#0d1117` and a rounded-square border ring is baked in (brand `border`
`#30363d`, ~7px at 1024px = 1px at the 140px display height, corner radius
~58px = 8px at 140px). This matches the tractoverse org landing page
(`tractoverse/tractoverse.github.io`) hero frame so the PNG stands alone
against any page color.

Provenance: `data-raw/compose-hex-logo.R` constants (`BG`, `TILE_INSET`,
`BORDER_W`, `BORDER_COL`, `CORNER_R`, `rounded_square_dist()`) and
`compose_meta_logo()`; re-generated with `Rscript data-raw/compose-hex-logo.R
--write`. Core artwork changed 0 px in the diff report; the 1.1% diff is
exactly the new tile + ring. Bias free: hex geometry constants were MEASURED
from the 2026-08 artwork; the tile/border scales are pure CSS values.

## 2026-12-22 — CRAN status snapshot (before any submission work)

- fiber 0.3.0, riot 1.2.3, rtists 0.1.0 are on CRAN.
- **master 0.1.0, toad 0.1.0, bot 0.1.0 are submitted** — all three found in
  CRAN's `incoming/newbies` stage (2026-12-22 sweep). Not yet published.
- Imports (from repo DESCRIPTIONs): bot = S7, fiber, reticulate, stats (no
  master dep); master = S7, cli, fiber, rlang; toad = fiber. So the removal of
  `Remotes:` from the meta-package can proceed once these three publish — the
  strong deps will then all resolve on CRAN.

## 2026-12-21 — Talk ecosystem SVG / model token-limit incident

Trigger: a remote session repeatedly stopped with "reached a model token
limit" while editing the Nov talk's `ecosystem.svg` (bot→fiber edge, possible
bot/riot box swap). Root cause was NOT the SVG: the assistant batched heavy
dump probes (full edge-path `d` strings, all node rects, raw `<g>` markup);
every follow-up response must re-absorb that accumulated tool output while
composing, and the per-response output cap blew mid-turn.

Fix (process): probe SVGs/XML with compact minidom one-liners printing only
`id → label` rows and short geometry; never raw markup or full path dumps; at
most 1-2 probes per response. The bot→fiber edge itself was already applied
to all three ecosystem.svg copies and XML-validates; the bot/riot inversion
was being evaluated but NOT decided when the incident hit — revisit layout
from the compact node table before changing anything.
2026-12-21 (2nd): same cap blew again; even 'compact' probes must cap at ~8 short lines and never include whole path `d` strings or raw markup. SVG edits are done as one fully-scripted pass so stdout stays minimal.

2026-12-21 - Token-limit root cause + DEFINITIVE fix (third hit).
Root cause: any probe that prints SVG internals (d-strings, markup, many node
rows) grows tool output; the response composing it must re-absorb ALL prior
tool output and blows the per-response cap mid-turn. DEFINITIVE FIX to stop
hitting this every few minutes: NEVER dump SVG internals into tool output.
Do all inspection+transformation inside ONE self-contained python script that
reads the file itself, rewrites attributes, and prints <=1 summary line per
file (swap-bot-riot.py / fixup-swap.py in scratch dir). Keep <=2 tool calls
per response and probe only open questions (which node owns which transform).

2026-12-21 (4th, final): the next blow came from RUNNING gen-ecosystem.py — its
failure path printed the ENTIRE crossing list (hundreds of tuples) into tool
output, and the follow-up response re-absorbed it while composing the fix.
Fixed at source: the generator now raises
`crossing: n overlaps, first 5: [...]` (one line, capped). Standing rule for
this workflow: EVERY script/command must print <=1 short line on ANY outcome,
success or failure; never re-run a heavy probe "to see" — cap before running.

## 2026-12-21 (addendum) — token-limit definitive escalation

Repeated truncations continued even under the discipline at 442-451 because single
turns still re-absorbed large tool outputs (SVG probes, crossing lists, whole-file
reads) while composing narration. **Escalation (2026-12-21):** heavy generator
iteration is DELEGATED to a subagent (fresh context, report capped at ≤6 lines);
assistant turns stay at ≤2 tool calls with ≤1-line outputs; any restocked read is a
sign to shrink, never to retry at the same size. The ecosystem SVG routing work was
handed to a subagent this way.

## 2026-12-21 — token-limit: delegation is the final fix

Root cause of every truncation: the main context re-absorbed large tool outputs (crossing lists, SVG dumps, whole-file reads) in the same turn as long prose. Diagnosis alone did not stick because retrying the same oversized pattern at the same size IS the failure mode. Structural fix now enforced: heavy iterative work (SVG routing/validation, big-file inspection) is delegated to a subagent with the task spec in a file; the main thread only ever re-absorbs a short report and tiny md5 outputs. Never retry a truncated step at the same size — shrink or delegate.

## 2026-12-21 (evening) — ecosystem.svg regeneration with graphviz

- **New canonical source**: `dot` (graphviz) `.gv` file with `splines=ortho`,
  edges colored to match package signature colors, node fills at signature colors.
  Right angles + no crossing guaranteed by graphviz's orthogonal router.
- **Nodes**: tractoverse, fiber, master, rtists, riot, toad, bot, rvtk, S7, reticulate.
- **Edges**: tractoverse→each core (6), fiber→master/rtists/toad/bot/riot (5),
  riot→rvtk (1), master/fiber/rtists/bot→S7 (4), bot/riot→reticulate (2). Total 18.
- **Why graphviz**: mermaid versions tried (dagre, ELK via CDN) produced either
  diagonal polylines or failed ELK registration; the pure-Python router failed to
  converge (crossings). graphviz `splines=ortho` is deterministic + verified.
- **Why S7 appears**: user clarification — S7 (not fiber) is the shared
  infrastructure hub; fiber/master/rtists/bot plug into it. reticulate: riot/bot.
- **Token-cap fix (from 14:xx-16:xx)**: root cause = re-absorbing large tool
  outputs (SVG dumps, crossing lists, whole-file reads) in long single-turn
  prose. Discipline recorded 2026-12-21: ≤2 tool calls/response, scripts print
  ≤1 line per file, never dump raw SVG internals, shrink next step on truncation.
- **Follow-up**: generate to all 4 copies byte-identical (verified via md5),
  commit+push 3 repos, verify live deploy, wire into data-raw as
  `data-raw/ecosystem-diagram.gv` + note provenance in NOTICE if vendored.

## ecosystem.svg layout — token-limit incident + clean .gv (2026-12-21)

- Error: two consecutive replies died at "reached a model token limit" while dumping full edge `<path d>` strings and narrating the plan. Fix (standing rule): print only compact vertex lists/counts, ≤2 tool calls per response, switch to edits as soon as the design is clear; a truncated response is a scope signal, not a retry signal.
- data-raw/ecosystem-diagram.gv is now the clean solid-border form (win-clean.gv: invis rank chains only, no force-vertical block, no duplicate tractoverse→fiber). Verified render: 18 edges, 1 crossing (pair 7×16 = master→fiber descent at x=450.1 × bot→S7 horizontal at y=−146.09).
- Next: structural reroute (approved): free the −204.67 lane for bot→fiber via a master→fiber port change; optionally hand-route 7×16 to reach 0 crossings; then per-edge dips (route-final2.py style) and canonical regeneration.
