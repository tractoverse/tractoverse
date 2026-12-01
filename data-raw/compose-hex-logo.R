# compose-hex-logo.R - regenerate the tractoverse META-package hex logo from scratch.
#
# This script draws the dark meta hexagon on a brand-black tile framed by a
# rounded-square border: an opaque #0d1117 canvas, two concentric grey
# hexagon outlines, six solid signature-colour discs at the hexagon vertices,
# and six signature-colour bundles of three thin wavy streamlines radiating
# from near the centre to each vertex disc. Since 2026-12 the canvas also
# carries a rounded-square border ring (brand `--border` #30363d, 1px at the
# 140px display height, i.e. ~7px at 1024px) matching the org landing page's
# `.hero .logo` frame, so the logo is self-contained on any background.
# It is the dashboard logo for the whole package family. compose-logo.R
# builds the per-package LIGHT-BG logos and must NOT be repurposed; this
# script is solely the meta-package sticker.
#
# All geometry and colours were MEASURED from the shipped artwork
# (inst/brand/logos/tractoverse.png == man/figures/logo.png, md5
# 1550312d9d0cef2a9cd147ba20d3de68); see data-raw/logo-analysis.md for the
# pixel forensics. The drawing is fully deterministic: base R + png.
#
# This reproduction is DESIGN-PRESERVING, not byte-identical: it matches the
# artwork's structure (canvas, outlines, discs, strand bundles) and palette,
# and agrees with it to ~97% of pixels; residual differences are 1-2 px
# anti-aliasing edges and stroke widths, which are not worth a costly
# parameter sweep.
#
# Usage (from the repo root):
#   Rscript data-raw/compose-hex-logo.R            # render to temp + compare vs shipped
#   Rscript data-raw/compose-hex-logo.R --write    # back up + overwrite both logo files
#   Rscript data-raw/compose-hex-logo.R --out out.png   # render to a specific path

# ---------------------------------------------------------------------------
# Measured constants (see data-raw/logo-analysis.md)
# ---------------------------------------------------------------------------
W <- 1024L
H <- 1024L
BG <- c(13, 17, 23)                       # #0d1117 brand-black tile (fully opaque)

# Rounded-square border ring (baked in since 2026-12): brand --border #30363d,
# 1px at the 140px display height => ~7px at 1024px; corner radius 8px at
# 140px => ~58px at 1024px. The ring matches the org landing page frame so the
# logo is self-contained anywhere.
TILE_INSET <- 4                           # black tile inside the ring (keeps the 7px band fully on-canvas)
BORDER_W <- 7                             # border ring thickness (px)
BORDER_COL <- c(48, 54, 61)               # #30363d brand border
CORNER_R <- 58                            # rounded-corner radius (px)

HEX_CX <- 512.5                            # hexagon centre
HEX_CY <- 512.5
HEX_R_OUT <- 429                           # outer outline circumradius
HEX_R_IN <- 379                            # inner outline circumradius

# Measured disc fills (the artwork's rendering palette, slightly off the brand hexes)
DISC_COLS <- list(
  fiber  = c( 74, 152, 229),               # #4A98E5
  master = c(253, 128,  51),               # #FD8033
  bot    = c( 54, 175,  63),               # #36AF3F
  toad   = c(254, 199,  23),               # #FEC717
  rtists = c(151, 100, 251),               # #9764FB
  riot   = c( 54, 186, 163)                # #36BAA3
)
DISC_R <- 28                               # solid disc radius (1 px AA at d=29..)

# Measured disc centres (image coords, y down), one per vertex, clockwise
# from the top: fiber, bot, toad, riot, rtists, master. The artwork is
# pointy-top: fiber at top, riot at bottom.
DISC_CENT <- list(
  fiber  = c(x = 512.4, y =  83.1),
  bot    = c(x = 882.4, y = 299.7),
  toad   = c(x = 882.5, y = 725.4),
  riot   = c(x = 512.4, y = 941.7),
  rtists = c(x = 141.7, y = 726.4),
  master = c(x = 141.7, y = 298.6)
)

OUTLINE_OUT_COL <- c(193, 201, 207)        # #C1C9CF core (flanked by 1 px AA)
OUTLINE_IN_COL  <- c( 64,  73,  72)        # #404948 dark inner
OUTLINE_OUT_W   <- 3.4                     # outer stroke width (px)
OUTLINE_IN_W    <- 1.6                     # inner stroke width (px)

# Strand bundles: for each vertex, THREE thin wavy streamlines running from
# near the centre (r ~ 40-50) to just short of the inner outline (r ~ 371).
# Spine control points are (u, v) in the node-centred frame: u along the ray
# centre -> node, v the perpendicular offset (px). Measured from the artwork
# at 20-px u steps, every node shares the same template up to rotation
# (see data-raw/logo-analysis.md).
US <- seq(50, 370, 20)
STRAND_TEMPLATE <- rbind(
  c(-18.1, -15.5, -13.4, -11.9, -11.0, -10.5, -10.5, -11.0, -11.7, -12.8,
    -14.2, -15.9, -18.1, -20.4, -23.1, -26.1, -28.7),
  c(  1.3,   3.8,   6.0,   7.4,   8.5,   8.5,   8.5,   8.5,   7.5,   6.5,
      5.1,   3.4,   1.3,  -1.1,  -3.7,  -6.8,  -9.4),
  c( 20.6,  23.3,  25.3,  26.8,  27.5,  28.4,  28.4,  27.5,  27.0,  25.9,
     24.4,  22.8,  20.7,  18.4,  15.6,  12.6,  10.0)
)
STRAND_W <- 0.95                      # per-strand core half width (px)
STRAND_AA <- 0.8                     # AA falloff width (px)
# Mirror the v-perpendicular for these nodes: their strand bundles curve the
# mirror way, so the shared template must be applied with flipped v.
STRAND_FLIP <- c(bot = TRUE, riot = TRUE, master = TRUE)

# ---------------------------------------------------------------------------
# Builders (snake_case; source compose-core.R for hex_vertices when present)
# ---------------------------------------------------------------------------
use_shared <- file.exists("data-raw/compose-core.R")
if (use_shared) source("data-raw/compose-core.R")

hex_vertices_local <- function(R, cx, cy) {
  # pointy-top hexagon in IMAGE coords (y down): fiber/riot on the vertical axis
  ang <- c(90, 30, -30, -90, -150, 150) * pi / 180
  cbind(cx + R * cos(ang), cy - R * sin(ang))
}

# pixel grid: index (x-1)*H + y, matching the column-major dim c(H, W)
grid_xy <- function(W, H) {
  list(x = rep(seq_len(W), each = H), y = rep(seq_len(H), times = W))
}

# distance from each pixel centre to the closed polyline with vertices vx, vy
polyline_dist <- function(px, py, vx, vy) {
  dmin <- rep(Inf, length(px))
  nv <- length(vx)
  for (i in seq_len(nv)) {
    j <- if (i == nv) 1L else i + 1L
    x0 <- vx[i]; y0 <- vy[i]; x1 <- vx[j]; y1 <- vy[j]
    dx <- x1 - x0; dy <- y1 - y0; l2 <- dx * dx + dy * dy
    t <- pmax(0, pmin(1, ((px - x0) * dx + (py - y0) * dy) / l2))
    d <- sqrt((px - (x0 + t * dx))^2 + (py - (y0 + t * dy))^2)
    dmin <- pmin(dmin, d)
  }
  dmin
}

# distance from each pixel to the core square S (the Minkowski summand of the
# rounded square): the rounded-square outline is exactly where this equals
# CORNER_R, and the ring band straddles that outline
rounded_square_dist <- function(px, py, cx = W / 2, cy = H / 2) {
  half <- (W / 2) - TILE_INSET - CORNER_R
  ax <- pmax(abs(px - cx) - half, 0)
  ay <- pmax(abs(py - cy) - half, 0)
  sqrt(ax^2 + ay^2)
}

# blend colour `col` (0..1) over an RGB flat matrix with coverage alpha
blend <- function(flat, alpha, col) {
  w <- which(alpha > 0)
  if (!length(w)) return(flat)
  a <- alpha[w]
  flat[w, 1] <- (1 - a) * flat[w, 1] + a * col[1]
  flat[w, 2] <- (1 - a) * flat[w, 2] + a * col[2]
  flat[w, 3] <- (1 - a) * flat[w, 3] + a * col[3]
  flat
}

# ---------------------------------------------------------------------------
# Compositor
# ---------------------------------------------------------------------------
compose_meta_logo <- function(W = 1024L, H = 1024L) {
  g <- grid_xy(W, H)
  flat <- matrix(rep(BG / 255, each = W * H), nrow = W * H, ncol = 3)

  # rounded-square border ring (brand --border), straddling the rounded square
  # TILE_INSET from the canvas edge
  drs <- rounded_square_dist(g$x, g$y)
  ring_alpha <- pmax(0, 1 - abs(drs - CORNER_R) / (BORDER_W / 2))
  flat <- blend(flat, ring_alpha, BORDER_COL / 255)

  # hexagon outlines: stroke band along each closed hexagon
  vo <- hex_vertices_local(HEX_R_OUT, HEX_CX, HEX_CY)
  vi <- hex_vertices_local(HEX_R_IN,  HEX_CX, HEX_CY)
  do <- polyline_dist(g$x, g$y, vo[, 1], vo[, 2])
  di <- polyline_dist(g$x, g$y, vi[, 1], vi[, 2])
  flat <- blend(flat, pmax(0, 1 - do / (OUTLINE_OUT_W / 2)), OUTLINE_OUT_COL / 255)
  flat <- blend(flat, pmax(0, 1 - di / (OUTLINE_IN_W / 2)), OUTLINE_IN_COL / 255)

  # discs at the measured centres
  for (nm in names(DISC_CENT)) {
    dk <- sqrt((g$x - DISC_CENT[[nm]]["x"])^2 + (g$y - DISC_CENT[[nm]]["y"])^2)
    ad <- pmax(0, pmin(1, (DISC_R + 0.8) - dk))
    flat <- blend(flat, ad, DISC_COLS[[nm]] / 255)
  }

  # strand bundles: three thin wavy streamlines per node, centre -> disc
  for (nm in names(DISC_CENT)) {
    ec <- c(DISC_CENT[[nm]]["x"] - HEX_CX, DISC_CENT[[nm]]["y"] - HEX_CY)
    ec <- ec / sqrt(sum(ec^2))
    pc <- c(-ec[2], ec[1])                    # perpendicular
    uu <- (g$x - HEX_CX) * ec[1] + (g$y - HEX_CY) * ec[2]
    vv <- (g$x - HEX_CX) * pc[1] + (g$y - HEX_CY) * pc[2]
    for (j in seq_len(nrow(STRAND_TEMPLATE))) {
      sgn <- if (isTRUE(unname(STRAND_FLIP[nm]))) -1 else 1
      spine <- cbind(US, sgn * STRAND_TEMPLATE[j, ])
      dmin <- rep(Inf, length(uu))
      for (s in seq_len(nrow(spine) - 1L)) {
        x0 <- spine[s, 1]; y0 <- spine[s, 2]
        x1 <- spine[s + 1, 1]; y1 <- spine[s + 1, 2]
        dx <- x1 - x0; dy <- y1 - y0; l2 <- dx * dx + dy * dy
        t <- pmax(0, pmin(1, ((uu - x0) * dx + (vv - y0) * dy) / l2))
        d <- sqrt((uu - (x0 + t * dx))^2 + (vv - (y0 + t * dy))^2)
        dmin <- pmin(dmin, d)
      }
      a <- pmax(0, pmin(1, (STRAND_W + STRAND_AA) - dmin))
      flat <- blend(flat, a, DISC_COLS[[nm]] / 255)
    }
  }

  array(c(flat, rep(1, W * H)), c(H, W, 4))
}

# ---------------------------------------------------------------------------
# Verification: pixel-diff the candidate against the shipped logo
# ---------------------------------------------------------------------------
diff_report <- function(cand, shipped, tol = 25) {
  stopifnot(identical(dim(cand), dim(shipped)))
  diffabs <- abs(cand - shipped) * 255
  bad <- apply(diffabs, c(1, 2), max) > tol
  m <- matrix(bad, nrow(cand), ncol(cand))
  nbad <- sum(m)
  pct <- nbad / (nrow(cand) * ncol(cand)) * 100
  gyr <- row(m); gxr <- col(m)
  # per-region: discs (r <= 36 around each vertex), hexagon outline bands,
  # strand annulus (centre but short of the inner outline)
  in_disc <- rep(FALSE, length(m))
  for (nm in names(DISC_CENT))
    in_disc <- in_disc | ((gxr - DISC_CENT[[nm]]["x"])^2 +
                              (gyr - DISC_CENT[[nm]]["y"])^2 <= 36^2)
  rr_grid <- sqrt((gxr - HEX_CX)^2 + (gyr - HEX_CY)^2)
  in_out <- abs(rr_grid - HEX_R_OUT) <= 10
  in_in  <- abs(rr_grid - HEX_R_IN) <= 10
  in_strand <- rr_grid > 30 & rr_grid < 395
  cat(sprintf("canvas diff px: %d (%.3f%%)\n", nbad, pct))
  cat(sprintf("  disc   reg : %d\n", sum(m[in_disc])))
  cat(sprintf("  outer  band: %d\n", sum(m[in_out])))
  cat(sprintf("  inner  band: %d\n", sum(m[in_in])))
  cat(sprintf("  strand box : %d\n", sum(m[in_strand])))
  invisible(list(nbad = nbad, pct = pct))
}

# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------
main <- function(argv = commandArgs(trailingOnly = TRUE)) {
  suppressMessages(library(png))
  write_ <- "--write" %in% argv
  outflag <- grep("^--out=", argv, value = TRUE)
  out <- if (length(outflag)) sub("^--out=", "", outflag[1]) else tempfile(fileext = ".png")

  cand <- compose_meta_logo()
  writePNG(cand, out)
  shipped_path <- "inst/brand/logos/tractoverse.png"
  if (file.exists(shipped_path)) {
    shipped <- readPNG(shipped_path)
    rep_ <- diff_report(cand, shipped)
  }
  if (write_) {
    for (p in c("man/figures/logo.png", "inst/brand/logos/tractoverse.png")) {
      if (file.exists(p)) {
        bk <- paste0(p, ".bak-", format(Sys.time(), "%Y%m%d-%H%M%S"))
        file.copy(p, bk)
        cat("backed up", p, "->", bk, "\n")
      }
      writePNG(cand, p)
      cat("wrote", p, "\n")
    }
  } else {
    cat("candidate:", out, "(pass --write to overwrite the shipped logos)\n")
  }
  invisible(cand)
}

if (sys.nframe() == 0) main()
