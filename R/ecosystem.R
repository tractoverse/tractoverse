# The tractoverse ecosystem diagram.
#
# `tractoverse_ecosystem()` rebuilds the ecosystem flowchart as a static SVG
# string. Layout and colors mirror the canonical SVG shipped in
# `inst/brand/ecosystem.svg` (itself exported once from mermaid); the two
# render identically. See the test file for the byte-level checks tying the
# generated output back to the shipped geometry.
#
# Two deliberate deviations from raw mermaid output are baked in because they
# are required for pure-black label ink in macOS Quick Look/Preview:
#
# * every label `<text>` carries `style="fill:#000000 !important;color:#000000
#   !important"` (rvtk uses `#333333`), beating the stylesheet rule
#   `#diagram .label text{fill:#333;color:#333}`;
# * mermaid's per-class rules (`#diagram .fiber>*{…!important}`,
#   `.fiber span…`, `.fiber tspan…`) are omitted: macOS paints glyphs in the
#   box color when they are present, Chromium ignores them either way.

# Node centers mermaid computed for the canonical diagram. The box is
# 152 x 48; tractoverse is the hub on the left, the core family sits on a
# central column, fiber (the backbone) and rvtk (infrastructure) on the right.
ecosystem_layout <- function() {
  list(
    nodes = list(
      tractoverse = c(x = 88, y = 189.33333333333331),
      fiber = c(x = 532, y = 145),
      master = c(x = 320, y = 57),
      rtists = c(x = 320, y = 145),
      riot = c(x = 320, y = 321),
      toad = c(x = 320, y = 233),
      bot = c(x = 320, y = 409),
      rvtk = c(x = 532, y = 325.6666666666667)
    ),
    # Edge routes, as the polyline waypoints mermaid emitted (including the
    # 45-degree chamfer points at each corner). `edge_d()` turns these into
    # the path data.
    edges = list(
      tractoverse = list(
        fiber = rbind(
          c(164, 179.33333333333331),
          c(176.92893218813452, 179.33333333333331),
          c(184, 172.26226552146784),
          c(184, 19.071067811865476),
          c(191.07106781186548, 12),
          c(320, 12),
          c(428.9289321881345, 12),
          c(436, 19.071067811865476),
          c(436, 128.59559885480118),
          c(443.0710678118655, 135.66666666666666),
          c(452, 135.66666666666666)
        ),
        master = rbind(
          c(164, 183.33333333333331),
          c(196.92893218813452, 183.33333333333331),
          c(204, 176.26226552146784),
          c(204, 64.07106781186548),
          c(211.07106781186548, 57),
          c(240, 57)
        ),
        rtists = rbind(
          c(164, 187.33333333333331),
          c(216.92893218813452, 187.33333333333331),
          c(224, 180.26226552146784),
          c(224, 152.07106781186548),
          c(231.07106781186548, 145),
          c(240, 145)
        ),
        riot = rbind(
          c(164, 195.33333333333331),
          c(196.92893218813452, 195.33333333333331),
          c(204, 202.4044011451988),
          c(204, 313.9289321881345),
          c(211.07106781186548, 321),
          c(240, 321)
        ),
        toad = rbind(
          c(164, 191.33333333333331),
          c(216.92893218813452, 191.33333333333331),
          c(224, 198.4044011451988),
          c(224, 225.92893218813452),
          c(231.07106781186548, 233),
          c(240, 233)
        ),
        bot = rbind(
          c(164, 199.33333333333331),
          c(176.92893218813452, 199.33333333333331),
          c(184, 206.4044011451988),
          c(184, 401.9289321881345),
          c(191.07106781186548, 409),
          c(240, 409)
        )
      ),
      master = list(
        fiber = rbind(
          c(396, 57),
          c(408.9289321881345, 57),
          c(416, 64.07106781186548),
          c(416, 133.26226552146787),
          c(423.0710678118655, 140.33333333333334),
          c(452, 140.33333333333334)
        )
      ),
      rtists = list(fiber = rbind(c(396, 145), c(452, 145))),
      toad = list(
        fiber = rbind(
          c(396, 233),
          c(408.9289321881345, 233),
          c(416, 225.92893218813452),
          c(416, 156.73773447853213),
          c(423.0710678118655, 149.66666666666666),
          c(452, 149.66666666666666)
        )
      ),
      riot = list(
        fiber = rbind(
          c(396, 316.3333333333333),
          c(428.9289321881345, 316.3333333333333),
          c(436, 309.26226552146784),
          c(436, 161.4044011451988),
          c(443.0710678118655, 154.33333333333331),
          c(452, 154.33333333333331)
        ),
        rvtk = rbind(c(396, 325.6666666666667), c(452, 325.6666666666667))
      )
    )
  )
}

# Colors per node: the six core packages come from the brand palette; the
# tractoverse shell and the external rvtk use dedicated tokens.
ecosystem_specs <- function() {
  brand <- tractoverse_brand()
  core <- brand$palette
  specs <- lapply(core, function(hex) {
    c(fill = hex, stroke = hex, ink = "#000000")
  })
  specs$tractoverse <- c(
    fill = brand$shell[["silver"]],
    stroke = brand$shell[["grey"]],
    ink = "#000000"
  )
  specs$rvtk <- c(fill = "#ffffff", stroke = "#888888", ink = "#333333")
  specs
}

# Turn a waypoint matrix into the SVG `d` string. Mermaid chamfers every
# corner with a 45-degree cut, so a diagonal segment between two consecutive
# waypoints marks a corner: the previous turn becomes a quadratic curve whose
# control point is the corner vertex and whose end point is the chamfer end.
edge_d <- function(pts) {
  out <- sprintf("M%.17g,%.17g", pts[1, 1], pts[1, 2])
  for (i in 2:nrow(pts)) {
    prev <- pts[i - 1, ]
    cur <- pts[i, ]
    dx <- cur[1] - prev[1]
    dy <- cur[2] - prev[2]
    if (dx != 0 && dy != 0) {
      # Chamfered corner: the Q control point is the corner vertex, where the
      # entering and exiting legs would meet. If the leg entering the chamfer
      # is vertical (previous waypoint shares prev's x), the vertex is on
      # prev's column; otherwise the leg is horizontal and the vertex sits on
      # prev's row.
      if (i > 2 && pts[i - 2, 1] == prev[1]) {
        vx <- prev[1]
        vy <- cur[2]
      } else {
        vx <- cur[1]
        vy <- prev[2]
      }
      out <- paste0(
        out,
        sprintf("Q%.17g,%.17g %.17g,%.17g", vx, vy, cur[1], cur[2])
      )
    } else {
      out <- paste0(out, sprintf("L%.17g,%.17g", cur[1], cur[2]))
    }
  }
  out
}

# SVG attribute escaping for the package names (no special characters today,
# but labels are inserted into markup so the escaping lives with the node
# builder).
svg_escape <- function(x) {
  gsub(
    "&",
    "&amp;",
    gsub("<", "&lt;", gsub(">", "&gt;", x, fixed = TRUE), fixed = TRUE)
  )
}

# Embedded stylesheet. This is the full stylesheet mermaid emitted for the
# canonical diagram (node drop-shadows, marker fills, animation keyframes and
# all), with only the per-class rules omitted (file header). Keeping the whole
# sheet matters: the neo drop-shadow rules shift how nodes render, so a reduced
# sheet draws the boxes slightly differently.
ecosystem_stylesheet <- function() {
  '#diagram{font-family:"trebuchet ms",verdana,arial,sans-serif;font-size:16px;fill:#333;}@keyframes edge-animation-frame{from{stroke-dashoffset:0;}}@keyframes dash{to{stroke-dashoffset:0;}}#diagram .edge-animation-slow{stroke-dasharray:9,5!important;stroke-dashoffset:900;animation:dash 50s linear infinite;stroke-linecap:round;}#diagram .edge-animation-fast{stroke-dasharray:9,5!important;stroke-dashoffset:900;animation:dash 20s linear infinite;stroke-linecap:round;}#diagram .error-icon{fill:#552222;}#diagram .error-text{fill:#552222;stroke:#552222;}#diagram .edge-thickness-normal{stroke-width:1px;}#diagram .edge-thickness-thick{stroke-width:3.5px;}#diagram .edge-pattern-solid{stroke-dasharray:0;}#diagram .edge-thickness-invisible{stroke-width:0;fill:none;}#diagram .edge-pattern-dashed{stroke-dasharray:3;}#diagram .edge-pattern-dotted{stroke-dasharray:2;}#diagram .marker{fill:#333333;stroke:#333333;}#diagram .marker.cross{stroke:#333333;}#diagram svg{font-family:"trebuchet ms",verdana,arial,sans-serif;font-size:16px;}#diagram p{margin:0;}#diagram .label{font-family:"trebuchet ms",verdana,arial,sans-serif;color:#333;}#diagram .cluster-label text{fill:#333;}#diagram .cluster-label span{color:#333;}#diagram .cluster-label span p{background-color:transparent;}#diagram .label text,#diagram span{fill:#333;color:#333;}#diagram .node rect,#diagram .node circle,#diagram .node ellipse,#diagram .node polygon,#diagram .node path{fill:#ECECFF;stroke:#9370DB;stroke-width:1px;}#diagram .rough-node .label text,#diagram .node .label text,#diagram .image-shape .label,#diagram .icon-shape .label{text-anchor:middle;}#diagram .node .katex path{fill:#000;stroke:#000;stroke-width:1px;}#diagram .rough-node .label,#diagram .node .label,#diagram .image-shape .label,#diagram .icon-shape .label{text-align:center;}#diagram .node.clickable{cursor:pointer;}#diagram .root .anchor path{fill:#333333!important;stroke-width:0;stroke:#333333;}#diagram .arrowheadPath{fill:#333333;}#diagram .edgePaths .path{stroke:#333333;stroke-width:1px;}#diagram .flowchart-link{stroke:#333333;fill:none;}#diagram .edgeLabel{background-color:rgba(232,232,232, 0.8);text-align:center;}#diagram .edgeLabel p{background-color:rgba(232,232,232, 0.8);}#diagram .edgeLabel rect{opacity:0.5;background-color:rgba(232,232,232, 0.8);fill:rgba(232,232,232, 0.8);}#diagram .labelBkg{background-color:rgba(232, 232, 232, 0.5);}#diagram .cluster rect{fill:#ffffde;stroke:#aaaa33;stroke-width:1px;}#diagram .cluster text{fill:#333;}#diagram .cluster span{color:#333;}#diagram .node .collapsed-indicator{fill:#aaaa33;stroke:none;opacity:0.6;}#diagram .node .collapsed-separator{stroke:#aaaa33;stroke-width:0.75px;}#diagram div.mermaidTooltip{position:absolute;text-align:center;max-width:200px;padding:2px;font-family:"trebuchet ms",verdana,arial,sans-serif;font-size:12px;background:hsl(80, 100%, 96.2745098039%);border:1px solid #aaaa33;border-radius:2px;pointer-events:none;z-index:100;}#diagram .flowchartTitleText{text-anchor:middle;font-size:18px;fill:#333;}#diagram rect.text{fill:none;stroke-width:0;}#diagram .icon-shape,#diagram .image-shape{background-color:rgba(232,232,232, 0.8);text-align:center;}#diagram .icon-shape p,#diagram .image-shape p{background-color:rgba(232,232,232, 0.8);padding:2px;}#diagram .icon-shape .label rect,#diagram .image-shape .label rect{opacity:0.5;background-color:rgba(232,232,232, 0.8);fill:rgba(232,232,232, 0.8);}#diagram .label-icon{display:inline-block;height:1em;overflow:visible;vertical-align:-0.125em;}#diagram .node .label-icon path{fill:currentColor;stroke:revert;stroke-width:revert;}#diagram .node .neo-node{stroke:#9370DB;}#diagram [data-look="neo"].node rect,#diagram [data-look="neo"].cluster rect,#diagram [data-look="neo"].node polygon{stroke:#9370DB;filter:drop-shadow(1px 2px 2px rgba(185, 185, 185, 1));}#diagram [data-look="neo"].swimlane.cluster rect{filter:none;}#diagram [data-look="neo"].node path{stroke:#9370DB;stroke-width:1px;}#diagram [data-look="neo"].node .outer-path{filter:drop-shadow(1px 2px 2px rgba(185, 185, 185, 1));}#diagram [data-look="neo"].node .neo-line path{stroke:#9370DB;filter:none;}#diagram [data-look="neo"].node circle{stroke:#9370DB;filter:drop-shadow(1px 2px 2px rgba(185, 185, 185, 1));}#diagram [data-look="neo"].node circle .state-start{fill:#000000;}#diagram [data-look="neo"].icon-shape .icon{fill:#9370DB;filter:drop-shadow(1px 2px 2px rgba(185, 185, 185, 1));}#diagram [data-look="neo"].icon-shape .icon-neo path{stroke:#9370DB;filter:drop-shadow(1px 2px 2px rgba(185, 185, 185, 1));}#diagram :root{--mermaid-font-family:"trebuchet ms",verdana,arial,sans-serif;}'
}

# Arrowheads for the edges (the diagram is static; the full set of mermaid
# marker defs would be inert).
ecosystem_markers <- function() {
  paste0(
    '<marker id="diagram_flowchart-v2-pointEnd" class="marker flowchart-v2" ',
    'viewBox="0 0 10 10" refX="5" refY="5" markerUnits="userSpaceOnUse" ',
    'markerWidth="8" markerHeight="8" orient="auto">',
    '<path d="M 0 0 L 10 5 L 0 10 z" class="arrowMarkerPath" ',
    'style="stroke-width: 1; stroke-dasharray: 1, 0;"></path></marker>',
    '<marker id="diagram_flowchart-v2-pointEnd-margin" class="marker ',
    'flowchart-v2" viewBox="0 0 11.5 14" refX="11.5" refY="7" ',
    'markerUnits="userSpaceOnUse" markerWidth="10.5" markerHeight="14" ',
    'orient="auto">',
    '<path d="M 0 0 L 11.5 7 L 0 14 z" class="arrowMarkerPath" ',
    'style="stroke-width: 0; stroke-dasharray: 1, 0;"></path></marker>'
  )
}

# Website for each node, or NA for nodes with no tractoverse website (rvtk).
# The six core packages link to their own site; the meta-package node links
# back to the tractoverse site home. Links are wrapped around the whole node
# group so the entire card is clickable, not just the label.
ecosystem_hrefs <- function() {
  c(
    tractoverse = "https://tractoverse.github.io/tractoverse/",
    fiber = "https://tractoverse.github.io/fiber/",
    master = "https://tractoverse.github.io/master/",
    rtists = "https://tractoverse.github.io/rtists/",
    riot = "https://tractoverse.github.io/riot/",
    toad = "https://tractoverse.github.io/toad/",
    bot = "https://tractoverse.github.io/bot/",
    rvtk = NA_character_
  )
}

# One node group: the box, then the label centered on it. When the node has a
# website the whole group is wrapped in an <a>, so clicking anywhere in the
# card navigates to that package's site. `target="_blank"` keeps the current
# page open (consistent with the site navbar's package links); the link opens
# in a new tab when the diagram is embedded in a web page, and is inert where
# SVG <a> navigation is unsupported (e.g. inside an <img>).
ecosystem_node <- function(id, x, y, spec) {
  href <- ecosystem_hrefs()[[id]]
  paste0(
    if (!is.na(href)) {
      paste0(
        '<a href="',
        href,
        '" target="_blank" rel="noopener" aria-label="',
        svg_escape(id),
        ' website">'
      )
    },
    '<g class="node default ',
    id,
    '" id="diagram-flowchart-',
    id,
    '-0" ',
    'data-look="neo" transform="translate(',
    sprintf("%.17g", x),
    ', ',
    sprintf("%.17g", y),
    ')">',
    '<rect class="basic label-container" style="fill:',
    spec[["fill"]],
    ' !important;stroke:',
    spec[["stroke"]],
    ' !important" x="-76" y="-24" ',
    'width="152" height="48"></rect>',
    '<g class="label" style="',
    if (spec[["ink"]] == "#000000") {
      "color:#000 !important"
    } else {
      "color:#333 !important"
    },
    '" transform="translate(-60, -12)"><rect></rect>',
    '<text x="60" y="12" text-anchor="middle" dominant-baseline="central" ',
    'fill="#000000" style="fill:',
    spec[["ink"]],
    ' !important;color:',
    spec[["ink"]],
    ' !important">',
    svg_escape(id),
    '</text></g></g>',
    if (!is.na(href)) "</a>"
  )
}

#' The tractoverse ecosystem diagram
#'
#' Builds the tractoverse ecosystem flowchart as a static SVG string. The
#' diagram places the `tractoverse` meta-package on the left, the six core
#' packages on a central column, and the external `fiber` backbone and `rvtk`
#' infrastructure on the right, with the dependency edges among them.
#'
#' The output is a standalone SVG (no external assets) meant to be embedded in
#' web pages and documents. It matches, pixel for pixel, the `ecosystem.svg`
#' shipped with the package; see the package-level note for the two deliberate
#' ink fixes.
#'
#' @return A single string holding the SVG markup.
#' @export
#'
#' @examples
#' svg <- tractoverse_ecosystem()
#' cat(substr(svg, 1, 80), "...\n")
tractoverse_ecosystem <- function() {
  layout <- ecosystem_layout()
  specs <- ecosystem_specs()

  nodes <- vapply(
    names(layout$nodes),
    function(id) {
      n <- layout$nodes[[id]]
      ecosystem_node(id, n[["x"]], n[["y"]], specs[[id]])
    },
    character(1)
  )

  edges <- unlist(lapply(names(layout$edges), function(src) {
    vapply(
      names(layout$edges[[src]]),
      function(dst) {
        paste0(
          '<path d="',
          edge_d(layout$edges[[src]][[dst]]),
          '" id="diagram-L_',
          src,
          '_',
          dst,
          '_0" class="edge-thickness-normal ',
          'edge-pattern-solid edge-thickness-normal edge-pattern-solid ',
          'flowchart-link" style="stroke-dasharray: 0 0 1 4; stroke-dashoffset: 0;;" ',
          'data-edge="true" data-et="edge" data-id="L_',
          src,
          '_',
          dst,
          '_0" ',
          'data-points="" data-look="neo" marker-end="url(#diagram_flowchart-v2-pointEnd-margin)"></path>'
        )
      },
      character(1)
    )
  }))

  paste0(
    '<svg id="diagram" width="100%" xmlns="http://www.w3.org/2000/svg" ',
    'xmlns:xlink="http://www.w3.org/1999/xlink" class="flowchart" ',
    'style="max-width: 692px;" viewBox="-36 -36 692 517" ',
    'role="graphics-document document" aria-roledescription="flowchart-v2" ',
    'height="517" preserveAspectRatio="xMinYMin">',
    '<style>',
    ecosystem_stylesheet(),
    '</style>',
    '<g>',
    ecosystem_markers(),
    '<g class="root"><g class="clusters"></g>',
    '<g class="edges edgePaths">',
    paste(edges, collapse = ""),
    '</g><g class="edgeLabels"></g><g class="nodes">',
    paste(nodes, collapse = ""),
    '</g></g></g></svg>'
  )
}

#' Path to the tractoverse ecosystem diagram
#'
#' Returns the file path for the ecosystem flowchart. The diagram is shipped
#' with the package as a static SVG, so this function works with no
#' generation step.
#'
#' @param path Where to write a copy of the diagram. If `NULL` (default),
#'   returns the path of the file shipped in the installed package. If a path
#'   is given, the shipped diagram is copied there and the copy's path is
#'   returned (invisibly).
#'
#' @return An absolute file path.
#' @export
#'
#' @examples
#' tractoverse_ecosystem_file()
tractoverse_ecosystem_file <- function(path = NULL) {
  src <- system.file("brand", "ecosystem.svg", package = "tractoverse")
  if (!nzchar(src)) {
    # nocov start - unreachable: the diagram always ships with the installed package
    stop(
      "tractoverse is not installed with the ecosystem diagram; ",
      "reinstall the package.",
      call. = FALSE
    )
    # nocov end
  }
  if (is.null(path)) {
    return(src)
  }
  dir.create(dirname(path), showWarnings = FALSE, recursive = TRUE)
  file.copy(src, path, overwrite = TRUE)
  invisible(path)
}
