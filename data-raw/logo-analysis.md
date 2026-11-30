# tractoverse hex logo — pixel-analysis notes (2026-11-30)

Working notes feeding the not-yet-written `data-raw/compose-hex-logo.R` (the
meta-package hex-logo compositor; `compose-logo.R` builds the *per-package*
light-bg logos and must NOT be repurposed). All coordinates are R image
coordinates (row, col), 1-based, row increases downward, on a 1024×1024 canvas.

## Source

- `man/figures/logo.png` = `inst/brand/logos/tractoverse.png` =
  talk-deck `tractoverse-hex.png` (md5 `1550312d9d0cef2a9cd147ba20d3de68`,
  157766 B, 1024×1024, fully opaque alpha). IDENTICAL copies (verified).
- No generator script exists anywhere (searched repos + git history). The
  original was authored outside the repos, likely with hexSticker in a
  throwaway script.

## Confirmed structure

1. **Canvas** `#121C18` = rgb(18,28,24). Covers all corners AND the whole
   interior: the hexagon is drawn as OUTLINES, not a filled blob.

2. **Hexagon geometry** — center (512.5, 512.5), circumradius **R = 429**,
   orientation = compose-core `hex_vertices()` (angles 90/30/-30/-90/-150/150°),
   i.e. THE SAME pointy-top orientation as the per-package logos
   (`hex_vertices(R, cx, cy)` reproduces the vertices exactly). Vertical side
   flanks at col 141.7 (L) and 882.4 (R), rows ~299–726. Measured vertices:

   | vertex | row | col | disc |
   |--------|-----|-----|------|
   | top | 83.1 | 512.4 | fiber |
   | upper-left | 298.6 | 141.7 | master |
   | upper-right | 299.7 | 882.4 | bot |
   | lower-left | 726.4 | 141.7 | rtists |
   | lower-right | 725.4 | 882.5 | toad |
   | bottom | 941.7 | 512.4 | riot |

   Sanity checks: R = 512.5 − 83.1 = 429.4 ≈ 429; half-width 512.5 − 141.7 =
   370.8 ≈ R·√3/2 = 371.5.

3. **Six solid discs**, radius ≈ **28 px** (fiber blue-core radius 27–29 by
   angle; master orange 26–30), centered on the vertices. Solid fill, **NO
   grey rim** (early "rim" readings were the hexagon outline strokes passing
   near the discs); edge AA is ~1–2 px (orange core ends median r=28, bg
   begins median r=30). Measured center-pixel colors (slightly off the brand
   hexes — likely rounded from hexSticker rendering):

   | package | rgb | hex |
   |---------|-----|-----|
   | fiber | (74,152,229) | #4A98E5 |
   | master | (253,128,51) | #FD8033 |
   | rtists | (151,100,251) | #9764FB |
   | riot | (54,186,163) | #36BAA3 |
   | toad | (254,199,23) | #FEC717 |
   | bot | (54,175,63) | #36AF3F |

   Brand palette (AGENTS.md) differs slightly: fiber #59aaea, master #ff9441,
   rtists #a980fc, riot #3ec4b2, toad #ffcf1b, bot #3fb950.

4. **Two concentric hexagon outlines** (light-grey family — the meta logo does
   NOT use the per-package black #111111 border):
   - **outer** stroke at R=429: ~3 px band; core rgb(193,201,207) #C1C9CF,
     flanked by AA rgb(120,129,131) / rgb(135,143,145). Row-450 left flank:
     c139=(120,129,131), c140=(193,201,207), c141=(135,143,145); right flank
     mirrored at c884–c886.
   - **inner** stroke at R≈379: ~1–3 px dark rgb(64,73,72) #404948 family;
     col 184 (L) / 841 (R) on the flanks; dark at its top/bottom vertices
     (45,54,52)/(42,52,49).
   The earlier "double hexagon" / "chevron foot" readings are explained: the
   grey "V arms" at rows 770–929 (cols 211→486, 814→539) are the BOTTOM EDGES
   of these two outlines converging on the bottom vertex (hidden under the riot
   disc), not a separate chevron.

## Central motif (RESOLVED 2026-11-30 — six signature-colour strand bundles)

Between the discs there is a radial motif NOT mentioned in the user's spec
("circles filled with signature colors at the nodes of the hexagon"). Decision:
REPRODUCE it (user chose reverse-engineering over dropping).

Correct structure (verified 2026-11-30 by whole-image pixel census; the earlier
"three blue + three teal central strands" reading was an artifact of scanning
only the central column — it picked up the two vertical strands and missed the
four diagonal ones):

- **Six bundles**, one per vertex disc, each bundle = **three thin wavy
  streamlines** in that node's signature colour. Bundles radiate from near the
  centre (r ≈ 42–50) to just short of the inner outline (r ≈ 371); the centre
  itself (r < 30) is pure background — there is no hub.
- Strands are free-floating: there is a pure-bg gap between strand tips and
  the discs (strands end r ≈ 371, inner outline at r = 379, disc edges at
  r ≈ 400 from centre).
- Per-node perpendicular footprint: three ~5–6 px blobs whose centres sit at
  v ≈ −18/+1/+21 at r=50, bowing through v ≈ −11/+8/+28 at r=170, then splaying
  to v ≈ −29/−9/+10 at r=370.
- The bundle template is the same for every node up to rotation; nodes bot,
  riot and master use the MIRRORED template (v sign flipped) — verified by
  pixel diff after flipping (strand-region diff 40k → 28k px).
- Each strand is ~1 px solid core with ~1 px AA on either side (rendering
  style = rasterized SVG, same as the outlines).

Control points are encoded in data-raw/compose-hex-logo.R (US + STRAND_TEMPLATE,
with STRAND_FLIP for the mirrored nodes) and drawn as distance-to-polyline
strokes with a linear AA falloff. The reproduction is design-preserving
(~97.4% pixel agreement; remaining diffs are 1–2 px AA edges and stroke widths:
strand box 22.4k px, inner outline 5.3k, discs 2.5k, outer outline 270).

## hexSticker facts (pipeline relevance)

- `hexSticker::sticker()` draws an opaque square subplot via `geom_image` on
  TOP of the hexagon; it does NOT clip to the hexagon → to reproduce an opaque
  dark-squares logo use `h_fill = "#121C18"` so corners match the dark canvas,
  or alpha-mask first. (The shipped logo is fully opaque, bg #121C18, with
  dark squares in the corners → consistent with h_fill #121C18.)
- Sticker space: hexagon R=1 centered (1,1); `s_x/s_y` = subplot center,
  `s_width`/`s_height` = subplot size; `h_size` = outline width; `h_color` =
  outline color (shipped logo uses a grey here, not the #87B13F default).
- `geom_hexagon()` vertices produce the SAME pointy-top orientation as
  compose-core `hex_vertices()`.

## Plan for `data-raw/compose-hex-logo.R` (implemented, verified)

- Self-contained pure-R raster composer (base + `png`), dash-named file,
  snake_case functions (repo convention). Sources `compose-core.R` when present
  (shared geometry), falls back to local `hex_vertices_local()`.
- Structure: opaque `#121C18` canvas → two closed-hexagon outline bands
  (distance-to-polyline, R=429 outer / R=379 inner) → six discs at measured
  centres → six strand bundles (radial polylines, 3 per node, shared template,
  mirror-flipped for bot/riot/master).
- Outputs: `man/figures/logo.png` AND `inst/brand/logos/tractoverse.png`
  (identical bytes), backing up originals first (repo convention).
- CLI: dry-run renders to temp + pixel-diffs vs shipped; `--write` backs up and
  overwrites; `--out=path` writes a candidate anywhere.
- Current diff vs shipped: 2.57 % total (strand 22.4k, inner 5.3k, disc 2.5k,
  outer 270 px). Residual is AA/stroke-width only, invisible at display size.
- favicons: `pkgdown::build_favicons(overwrite = TRUE)` rerun — output is
  byte-identical to the committed set (already current), so no git changes.

## Closed items (2026-11-30, resolved before writing the generator)

1. Central motif: include, reproduced as six signature-colour strand bundles
   (three thin streamlines per node), DO NOT drop.
2. Inner outline: confirmed a full closed hexagon at R≈379.
3. AA style: rasterized-SVG-like hard ~1–2 px AA borders, reproduced with a
   linear distance falloff (no supersampling needed).
4. Rendering: pure raster (deterministic, base + png), not hexSticker — the
   metapackage logo is a different design from the per-package hexes and shares
   only the pointy-top orientation.

## R session leftovers (r-194b534a)

Vars still live for the next turn: `im_`/`h` (logo PNG 1024×1024×4), `rgb`
(0–1 float), `disc` (6 centers, named by package), `grmask` (grey-family mask),
`isF`/`isT` (fiber/teal thresholds), `K`/`K2`/`KCODE` (palette + labels),
`flatrgb` (1024²×3), `comp`/`idx` (connected components of non-bg), `vo`/`vi`
(outer/inner hexagon vertices), plus probe results (row-450 flank table,
radius profiles, teal/blue bar extents). Leftovers from the ecosystem work are
also present (svg helpers `rsvg_png`, `ink_bbox`, `extract`).
