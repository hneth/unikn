## plot_swatch.R | unikn
## spds | uni.kn | 2026 12 31
## --------------------------

## Plot R colors or color palettes as a traditional color swatch.

## Goal: Show one or more color palettes as swatches,
##       in a variety of arrangements (layouts) and shapes,
##       with optional per-color labels (nr/name/hex/rgb).

## This provides a swatch sibling of seecol() and plot_cube():
## - seecol()    views/compares palettes as rows of boxes;
## - plot_cube() views colors as points/paths in 3D RGB space;
## - plot_swatch() views colors as a swatch (shapes in a tile/line/pie/donut layout).

## Uses only base graphics (no additional package dependencies).

## Utility functions: ----------

# Utility 1: Resolve palette input (as in seecol) ------

# plot_swatch_pals(): Resolve 'pal' (keyword/list/single) into a NAMED list of color vectors 
#                     (each a resolved palette), mirroring seecol().

plot_swatch_pals <- function(pal, n = "all", alpha = NA, pal_names = NA){
  
  keys <- c("all",
            "all_unikn", "unikn_all",
            "basic", "unikn_basic", "basic_unikn",
            "pair", "all_pair", "pair_all",
            "pref", "pref_all", "all_pref",
            "grad", "grad_all", "all_grad",
            "add")
  
  by_key <- tryCatch(all(pal %in% keys), error = function(e) FALSE, silent = TRUE)
  
  # Allow for names of palettes (e.g., "seeblau"):
  # Note: Re-assign pal ONLY if names were replaced, as usecol() evaluates the expression of 'pal' 
  #       (and an unchanged, but re-assigned pal would yield different error messages).
  if (!by_key) {
    
    pal_cols <- resolve_pal_names(pal)
    
    if (!identical(pal_cols, pal)) { pal <- pal_cols }
    
  }
  
  compare <- tryCatch(is.list(pal) & any(lapply(pal, length) > 1),
                      error = function(e) FALSE, silent = TRUE)
  
  if (by_key) {
    
    pal_tmp <- get_pal_key(pal = pal, n = n, alpha = alpha)  # a named list
    
  } else if (compare) {
    
    pal_tmp <- lapply(X = pal, usecol, n = n, alpha = alpha, use_names = TRUE)
    
    # Names of palettes:
    if ((!any(is.na(pal_names))) && (length(pal_names) == length(pal_tmp))) {
      
      names(pal_tmp) <- pal_names
      
    } else {
      
      nms <- vapply(pal_tmp, function(p) {cm <- comment(p); if (is.null(cm)) "" else cm}, character(1))
      el  <- names(pal)
      
      if (!is.null(el)) { nms[(nms == "" | nms == "custom") & el != ""] <- el[(nms == "" | nms == "custom") & el != ""] }
      nms[nms == "" | nms == "custom"] <- paste0("pal_", which(nms == "" | nms == "custom"))
      
      names(pal_tmp) <- nms
      
    }
    
  } else {  # a single palette:
    
    p1 <- usecol(pal = pal, n = n, alpha = alpha, use_names = TRUE)
    
    nm <- comment(p1)
    
    if (is.null(nm) || nm == "custom" || nm == "") { nm <- "custom palette" }
    if ((!any(is.na(pal_names))) && (length(pal_names) >= 1)) { nm <- pal_names[[1]] }
    
    pal_tmp <- list(p1)
    
    names(pal_tmp) <- nm
    
  }
  
  pal_tmp
  
} # plot_swatch_pals().


# Utility 2: Order a palette's colors ------

# plot_swatch_order(): Re-order a color vector 'x' by 'order' ("keep"/"rev"/"shuffle", 
#                      a custom numeric index, or a sortpal() 'by' key).

plot_swatch_order <- function(x, order = "keep", seed = NULL){
  
  n <- length(x)
  
  # Attach the original index (position in the unsorted x), reordered by 'perm',
  # so that labels (e.g., "nr") can report a color's place in the input palette:
  set_ix <- function(v, perm) { attr(v, "ix0") <- perm; v }
  
  if (is.null(order) || (length(order) == 1 && (is.na(order)))) { return(set_ix(x, seq_len(n))) }
  
  if (is.numeric(order)) {  # a custom index:
    
    ix <- as.integer(order)
    ix <- ix[ix >= 1 & ix <= n]
    
    return(set_ix(x[ix], ix))
    
  }
  
  ord <- tolower(as.character(order[1]))
  
  if (ord %in% c("keep", "none", "original")) { return(set_ix(x, seq_len(n))) }
  if (ord %in% c("rev", "reverse"))           { return(set_ix(rev(x), rev(seq_len(n)))) }
  if (ord %in% c("shuffle", "random")) {
    
    if (!is.null(seed)) { set.seed(seed) }
    
    perm <- sample.int(n)
    
    return(set_ix(x[perm], perm))
    
  }
  
  # Else: treat 'order' as a sortpal() 'by' keyword:
  sort_keys <- c("lum", "rgb", "rbg", "grb", "gbr", "brg", "bgr",
                 "hue", "sat", "val", "alpha", "name", "hex")
  
  if (ord %in% sort_keys) {
    
    perm <- sortpal(x, by = ord, decreasing = TRUE, plot = FALSE, index = TRUE)
    
    return(set_ix(x[perm], perm))
    
  }
  
  set_ix(x, seq_len(n))  # fallback: keep order
  
} # plot_swatch_order().


# Utility 3: Build per-color label strings ------

# plot_swatch_labels(): Given a color vector 'x' and the requested 'labels'
# (subset of "nr"/"name"/"hex"/"rgb", or a custom character vector),
# return a list of character vectors (one vector of label lines per color).

plot_swatch_labels <- function(x, labels){
  
  n <- length(x)
  
  # Original indices (position in the unsorted palette), for the "nr" label:
  ix0 <- attr(x, "ix0")
  if (is.null(ix0) || length(ix0) != n) { ix0 <- seq_len(n) }
  
  # Expand the "all" shortcut to the full label set:
  if (is.character(labels) && any(tolower(labels) == "all")) { labels <- c("nr", "name", "hex", "rgb") }
  
  # No labels:
  if (is.null(labels) || (length(labels) == 1 && (isFALSE(labels) || is.na(labels) ||
                                                  tolower(as.character(labels)) %in% c("no", "none", "")))) {
    
    return(vector("list", n))  # list of NULLs
    
  }
  
  # A custom vector of labels (one per color):
  keys <- c("nr", "name", "names", "hex", "rgb")
  
  if (!all(tolower(labels) %in% keys)) {
    
    lab <- rep(as.character(labels), length.out = n)
    
    return(lapply(lab, function(s) s))
    
  }
  
  labels <- tolower(labels)
  
  nms <- names(x)
  
  if (is.null(nms)) { nms <- rep("", n) }
  
  rgbm <- grDevices::col2rgb(x)
  
  hx   <- toupper(grDevices::rgb(rgbm[1, ], rgbm[2, ], rgbm[3, ], maxColorValue = 255))
  
  out <- vector("list", n)
  
  for (i in seq_len(n)) {
    
    lines <- character(0)
    
    if ("nr"   %in% labels)                       { lines <- c(lines, paste0(ix0[i])) }
    if (any(c("name", "names") %in% labels))      { lines <- c(lines, ifelse(nms[i] == "" || is.na(nms[i]), hx[i], nms[i])) }
    if ("hex"  %in% labels)                       { lines <- c(lines, hx[i]) }
    if ("rgb"  %in% labels)                       { lines <- c(lines, paste0(rgbm[1, i], " ", rgbm[2, i], " ", rgbm[3, i])) }
    
    out[[i]] <- lines
    
  }
  
  out
  
} # plot_swatch_labels().


# plot_swatch_cols(): Extract a palette's color vector, preserving its 'ix0'
#                     attribute (original indices), which unlist() would drop.

plot_swatch_cols <- function(p){
  
  v <- unlist(p, use.names = TRUE)
  
  attr(v, "ix0") <- attr(p, "ix0")
  
  v
  
} # plot_swatch_cols().


# Utility 4: Unit circle / arc helpers (for pie/donut layouts) ------

# plot_swatch_arc(): Return x/y of an arc from angle a0 to a1 (radians) at radius r.

plot_swatch_arc <- function(a0, a1, r, cx = 0, cy = 0, k = 64){
  
  a <- seq(a0, a1, length.out = max(2L, k))
  
  list(x = cx + r * cos(a), y = cy + r * sin(a))
  
} # plot_swatch_arc().



## Main function: ----------

# plot_swatch: Documentation ------

#' Plot colors as a swatch (in various layouts and shapes)
#'
#' \code{plot_swatch} shows one or more color palettes as a
#' traditional color swatch: each color is drawn as a shape
#' (square, rectangle, circle, or \code{pch} symbol) and the
#' colors are arranged in a \code{layout} (as tiles, a line,
#' donut, or pie).
#'
#' \code{plot_swatch} provides the \strong{swatch view} of colors,
#' showing \emph{how} colors look together.
#' It complements the \strong{standard view} of \code{\link{seecol}}
#' (showing \emph{what} each color is: its name, HEX and RGB values, and position)
#' and the \strong{cube view} of \code{\link{plot_cube}}
#' (showing \emph{where} colors lie relative to each other in 3D RGB space).
#' Like both, it accepts either a single palette or a list of palettes
#' (for comparison), and it can be reached via \code{seecol(pal, swatch = TRUE)}.
#'
#' Two arguments control the display and are fully orthogonal:
#' \code{shape} sets how each color is \emph{marked}, and
#' \code{layout} sets \emph{where} colors are placed.
#' Setting \code{shape = "none"} draws colors as continuous
#' regions (seamless cells, or solid pie/donut sectors) rather
#' than as discrete marks.
#'
#' The default (\code{layout = "tile"}, \code{shape = "square"})
#' fills the plotting area with a lattice of color squares
#' separated by thin gaps (a dense field of color patches).
#'
#' @param pal A color palette (as a vector of colors), a list of
#' palettes (for comparison), or a palette keyword (e.g.,
#' \code{"unikn_all"}), as in \code{\link{seecol}}.
#' The names of \strong{unikn} palettes can also be provided as characters
#' (e.g., \code{"seeblau"} or \code{"pal_seeblau"}).
#' Default: \code{pal = "unikn_all"}.
#'
#' @param n Number of colors to use (per palette).
#' Default: \code{n = "all"} (i.e., use all colors).
#'
#' @param alpha Opacity (in \code{[0, 1]}).
#' Default: \code{alpha = NA} (i.e., no transparency).
#'
#' @param layout Arrangement of colors, with options: 
#' \code{"line"} (one row per palette),
#' \code{"tile"} (a 2D lattice of tiles filling the plotting area),
#' \code{"donut"} (a ring, with a central hole), or
#' \code{"pie"} (a disc, reaching the center).
#' Default: \code{layout = "auto"} (i.e., \code{"tile"} for a single
#' palette, \code{"line"} for multiple palettes).
#'
#' @param shape How each color is marked/shaped, with options: 
#' \code{"square"} (default), \code{"rect"}, \code{"circle"}, 
#' or a fillable \code{pch} symbol (21:25) --- drawn as discrete
#' marks; or \code{"none"} (i.e., \code{NA}) for continuous
#' regions (seamless cells, or solid pie/donut sectors).
#' A \emph{vector} of such shape values (one per color, recycled to the length of
#' \code{pal}) assigns a different shape to each color (e.g., mixing circles and
#' squares in one array/swatch). This way of mixing shapes is supported 
#' for a single color palette in the \code{"tile"} and \code{"line"} layouts 
#' (but not for \code{"none"} per color).
#' Default: \code{shape = "square"}.
#'
#' @param labels Which per-color labels to show: Any of
#' \code{"nr"} (the color's index in the original, unsorted palette ---
#' so it tracks each color when \code{order} re-arranges them),
#' \code{"name"}, \code{"hex"},
#' \code{"rgb"} (as a combination), \code{"all"} (a shortcut for
#' \code{"nr"}, \code{"name"}, \code{"hex"}, and \code{"rgb"}), a custom
#' character vector, or \code{NA}/\code{"no"} (for none). Placement adapts to the layout:
#' centered inside the marks of a \code{"tile"} layout, or on the sectors/marks
#' of a \code{"pie"}/\code{"donut"} ring (with a contrasting text color);
#' below each band in a \code{"line"} layout (rotated 45 degrees when
#' bands become too thin).
#' Default: \code{labels = NULL} (i.e., context-aware:
#' no labels in a \code{"tile"} layout; names in a \code{"line"}, \code{"donut"},
#' or continuous \code{"pie"}; color indices in a packed \code{"pie"}).
#' As a special case, a \code{"tile"} layout of only a few colors (up to 4)
#' shows each color large with its full labels (nr/name/hex/rgb) below.
#'
#' @param label_pos Where to place labels (relative to each color mark):
#' \code{"center"} (inside the mark, with contrasting text),
#' \code{"below"} (in a strip beneath the mark), or \code{"outside"}
#' (radially outside, for \code{"pie"}/\code{"donut"} rings).
#' Positions that do not apply to a layout fall back to its default.
#' Default: \code{label_pos = "auto"} (i.e., per layout: centered in a
#' \code{"tile"} layout, below each band in a \code{"line"}, on the ring for
#' \code{"pie"}/\code{"donut"}).
#'
#' @param order Color order: \code{"keep"} (default),
#' \code{"rev"}, \code{"shuffle"}, a custom numeric index,
#' or any \code{\link{sortpal}} criterion
#' (e.g., \code{"lum"}, \code{"hue"}, \code{"hex"}).
#' Default: \code{order = "keep"}.
#'
#' @param gap Space between color marks (as a fraction of a cell
#' or segment, in \code{[0, 1]}).
#' Default: \code{gap = NULL} (i.e., a thin gap for discrete shapes,
#' no gap for \code{shape = "none"}).
#'
#' @param size Shape size, as a factor that multiplies each mark's default size
#' (which fits its cell/segment, net of \code{gap}): 
#' \code{size = 1} is the default size, values below 1 shrink, and values above 1 grow (possibly
#' overlapping). A value of \code{0} hides the corresponding mark (and its label) entirely,
#' leaving its position (and any reference \code{grid}) unchanged.
#' A scalar value uniformly re-sizes all marks (in any \code{layout});
#' a vector value individually re-sizes each color/shape (recycled to the number of colors/shapes),
#' but is only supported for a single color palette in the \code{"tile"} and
#' \code{"line"} layouts (as for \code{shape}).
#' Note that \code{pch} symbols keep a small minimum size (so they stay visible),
#' and continuous sectors (\code{shape = "none"} for \code{"pie"}/\code{"donut"})
#' are unaffected.
#' Default: \code{size = 1}.
#'
#' @param adj_x,adj_y Horizontal and vertical adjustment (nudging) of the
#' positions of color marks/shapes and their labels, in units of cells
#' (positive values shift marks to the right and up, respectively).
#' One unit corresponds to the width/height of a tile (for \code{layout = "tile"}),
#' the width of a color position and the height of a band (for \code{"line"}),
#' or the default size of a mark (for \code{"pie"} and \code{"donut"}).
#' A scalar value shifts all marks by the same amount;
#' a vector value individually shifts each color/shape (in the order of their
#' positions, recycled to the number of colors/shapes),
#' but is only supported for a single color palette.
#' Labels are shifted with their marks (except that labels below the marks of a
#' \code{"line"} layout remain on a common baseline, i.e., only follow \code{adj_x}).
#' Shifted marks can extend into the plot margins, but any reference \code{grid} is not shifted.
#' Continuous shapes (i.e., \code{shape = "none"}) are not shifted (with a message).
#' Default: \code{adj_x = 0} and \code{adj_y = 0} (i.e., no adjustment).
#'
#' @param angle Rotation angle of \code{"square"} and \code{"rect"} shapes
#' (in degrees, counterclockwise, around the center of each mark/shape).
#' A scalar value rotates all marks by the same angle (in any \code{layout});
#' a vector value individually rotates each color/shape (in the order of their
#' positions, recycled to the number of colors/shapes),
#' but is only supported for a single color palette.
#' Rotating a mark preserves its side lengths, so that rotated marks may overlap
#' (use \code{size} or \code{gap} to adjust this, and \code{layer} to change the
#' drawing order). Labels are not rotated. 
#' Other shapes (i.e., \code{"circle"}, \code{pch} symbols, and \code{"none"})
#' are \emph{not} rotated (with a message).
#' Default: \code{angle = 0} (i.e., no rotation).
#'
#' @param layer Drawing order of the color marks, which determines which marks
#' lie on top where marks overlap (e.g., for \code{size > 1}). 
#' Options are a keyword (\code{"keep"}: in the order of their positions;
#' \code{"rev"}: in reversed order; \code{"size"}: larger marks first, so that 
#' smaller marks remain visible on top), or a numeric rank value per color 
#' (of the original, unsorted palette, recycled to its length): 
#' Marks with lower ranks are drawn first (at the bottom), marks with higher ranks 
#' are drawn last (on top), and ties keep their position order.
#' Unlike \code{order} (which re-arranges the positions of colors), 
#' \code{layer} only changes the drawing order (i.e., the positions stay the same).
#' Labels are always drawn on top of all marks.
#' A vector of ranks is only supported for a single color palette.
#' Default: \code{layer = "keep"}.
#'
#' @param ncol,nrow Number of columns/rows (for \code{layout = "tile"}).
#' Default: \code{NULL} (i.e., derived to fill the plotting area).
#'
#' @param asp Aspect ratio of the plot. 
#' Default: \code{asp = NULL} (i.e., fill the plotting area for 
#' tiles/lines; \code{asp = 1} is enforced for \code{"pie"}/\code{"donut"} 
#' and can be set to \code{1} for square tiles).
#'
#' @param rotate Rotation angle of the entire layout (in degrees, counterclockwise).
#' In \code{"tile"} and \code{"line"} layouts, \code{rotate} must be a multiple of \code{90} 
#' (e.g., \code{90}, \code{-90}, or \code{180}), whereas \code{"pie"} and \code{"donut"}
#' layouts can be rotated by any value.
#' Only the positions of colors are rotated: Shapes, labels, and names stay upright,
#' and \code{adj_x}, \code{adj_y}, and \code{angle} refer to the plot as shown.
#' By contrast, \code{ncol} and \code{nrow} describe a \code{"tile"} layout
#' before it is flipped or rotated.
#' Default: \code{rotate = 0} (i.e., no rotation).
#'
#' @param flip Flip the entire layout (before any rotation)?
#' In \code{"tile"} and \code{"line"} layouts, \code{flip = TRUE} swaps rows and columns
#' (i.e., tiles are filled by column, and palettes are shown as vertical bands, from left to right).
#' In \code{"pie"} and \code{"donut"} layouts, \code{flip = TRUE} reverses the direction
#' of colors (i.e., counterclockwise).
#' Default: \code{flip = FALSE}.
#'
#' @param col_bg Color of plot background. 
#' Default: \code{col_bg = NULL} (i.e., the current background color, \code{par("bg")}).
#'
#' @param col_brd Color of shape borders (i.e., of the color marks).
#' When \code{col_brd = NULL} (the default), shapes are borderless, except that any
#' shape whose fill color matches the background color \code{col_bg}
#' gains a subtle \code{col_grid} border, so that it remains visible 
#' (unless \code{mark_bg_match = FALSE}). 
#' A vector \code{col_brd} assigns one border color per color (recycled to the
#' number of colors, with \code{NA} elements leaving a mark borderless).
#' A vector input is only supported for a single color palette in the \code{"tile"}
#' and \code{"line"} layouts.
#' Default: \code{col_brd = NULL}.
#'
#' @param lwd_brd Line width of shape borders (i.e., of the color marks).
#' Setting only \code{col_brd} uses \code{lwd_brd = 1};
#' setting only \code{lwd_brd} uses \code{col_brd = "grey50"};
#' an invalid \code{lwd_brd} (not a positive number) is ignored
#' (each with a message, as in \code{\link{seecol}}, \code{\link{plot_swatch}}, and \code{\link{plot_cube}}).
#' A vector \code{lwd_brd} assigns one border width per color (recycled), under
#' the same conditions as a vector input to \code{col_brd}.
#' Default: \code{lwd_brd = NULL}.
#'
#' @param mark_bg_match Border a color mark/shape whose fill color matches the
#' background color \code{col_bg} with a subtle \code{col_grid} border, so that
#' it remains visible? When \code{mark_bg_match = FALSE}, such a mark is left
#' borderless (and thus blends into the background).
#' Only affects marks without an explicit \code{col_brd} (which would take precedence).
#' Default: \code{mark_bg_match = TRUE}.
#'
#' @param grid Show a reference grid (drawn behind the color shapes/marks)?
#' The grid fits each \code{layout}: Grid lines for a \code{"tile"} layout,
#' short tick marks below each band of a \code{"line"}, and
#' rings for \code{"pie"}/\code{"donut"} layouts with marks
#' (but no grid for continuous sectors, i.e., \code{shape = "none"}).
#' Default: \code{grid = FALSE}.
#'
#' @param grid_position Position of grid lines (if \code{grid = TRUE}):
#' \code{"center"} (through the centers of the color marks, as in \code{\link{seecol}})
#' or \code{"boundary"} (along the boundaries between marks).
#' Default: \code{grid_position = "center"}.
#'
#' @param col_grid Color of grid lines.
#' Default: \code{col_grid = grey(.50, .50)}.
#'
#' @param lwd_grid Line width of grid lines.
#' Default: \code{lwd_grid = .60}.
#'
#' @param main Main plot title. 
#' Default: \code{main = NA} (i.e., no title; 
#' set a character string to show one).
#'
#' @param sub Plot subtitle (on bottom). 
#' Default: \code{sub = NULL}.
#'
#' @param mar_note Optional margin note (on bottom right).
#' Default: \code{mar_note = NA} (i.e., no margin note).
#'
#' @param pal_names Names of color palettes (as a character vector).
#' Default: \code{pal_names = NA}.
#'
#' @param seed Optional random seed (for \code{order = "shuffle"}).
#' Default: \code{seed = NULL}.
#'
#' @param ... Additional arguments passed to \code{plot.default}.
#'
#' @return The plotted colors (in their plotted order), invisibly:
#' A (named) vector of colors for a single palette, or
#' a named list of such vectors for several palettes (as in \code{\link{seecol}}).
#'
#' @examples
#' # Basics:
#' plot_swatch(pal_unikn_pref)                 # default: Tiles of squares (filling the canvas)
#' plot_swatch(pal_unikn_pref, labels = "name", asp = 1)                 # labeled square tiles
#' plot_swatch(pal_unikn_pref, labels = "nr", shape = "circle", asp = 1) # labeled circles
#'
#' # Note two pragmatic defaults: 
#' # 1: A color matching the background color col_bg gains a border:
#' plot_swatch(pal_unikn, main = "Automatic shape borders")  
#' # 2: A small set of colors (< 5) are shown larger, with full labels:
#' plot_swatch(c(Seeblau, "deepskyblue", Pinky, "deeppink"),  # unikn vs. base R variants
#'             main = "A small set of (1 to 4) colors")  
#'
#' # Tile variants:
#' set.seed(42)  # (sampling vivid R colors from colors():
#' vivcol <- grep("gray|grey|black|white", colors(), value = TRUE, invert = TRUE)
#' plot_swatch(sample(vivcol, 16), asp = 1)                    # 4x4 tiles (squares)
#' plot_swatch(sample(vivcol, 25), asp = 1, shape = "none")    # 5x5 seamless field
#' plot_swatch(sample(vivcol, 36), asp = 1, shape = "circle")  # 6x6 tiles of circles
#' plot_swatch(sample(vivcol, 49), asp = 1, shape = "square")  # 7x7 tiles of squares
#'
#' # Pie and donut layouts:
#' plot_swatch(sample(vivcol, 10), layout = "pie", shape = NA)        # pie chart
#' plot_swatch(sample(vivcol, 10), layout = "pie", shape = "circle")  # ring of circles
#' plot_swatch(sample(vivcol, 10), layout = "donut", shape = NA)      # donut 
#' plot_swatch(sample(vivcol, 10), layout = "donut", shape = 23)      # donut of symbols
#' 
#' # Comparing palettes (as stacked lines / concentric rings):
#' plot_swatch(list(pal_seeblau, pal_pinky, pal_seegruen),  layout = "line")
#' plot_swatch(list(pal_seeblau, pal_bordeaux, pal_petrol), layout = "donut", shape = NA)
#'
#' # Ordering colors (with "nr" referring to index in original/unsorted palette):
#' plot_swatch(sample(vivcol, 25), order = "hue", layout = "line")         # sort by hue
#' plot_swatch(sample(vivcol, 36), order = "lum", labels = "nr", asp = 1)  # sort by luminance
#' 
#' # Drawing order (layer for overlapping marks/shapes):
#' plot_swatch(pal_unikn_pref, size = 2, labels = "nr", layer = "rev")  # reverse default order
#' plot_swatch(pal_unikn_pref, shape = "circle", size = c(1, 2, 1.5),
#'             labels = "nr", layer = "size")             # larger marks first (smaller on top)
#' plot_swatch(pal_unikn_pref, size = 1.6, labels = "nr", 
#'             layer = c(1, 8, 2, 3, 9, 7, 4, 6, 5))      # draw in order (by rank)
#' 
#' # Adjusting/nudging positions (adj_x/adj_y, in cell/shape units):
#' plot_swatch(pal_unikn_pref, ncol = 3, gap = .1, asp = 1, 
#'             adj_x = c(-.05, 0, .05), adj_y = c(-.05, 0, .05))  # recycled
#' plot_swatch(pal_unikn_pref, layout = "line", shape = "circle", adj_y = c(-.1, 0, .1))
#' 
#' # Rotating (angle for rect/square shapes):
#' plot_swatch(pal_unikn_pref, angle = 45, size = .8, asp = 1)         # constant value 
#' plot_swatch(pal_unikn_pref, angle = seq(0, 80, by = 10), asp = 1)   # an angle per color
#' plot_swatch(pal_unikn_pref, angle = c(0, -10, +10), asp = 1)        # recycling
#' 
#' # Orienting the entire layout (rotate and flip):
#' plot_swatch(pal_unikn_pref, layout = "line", rotate = -90)                # vertical (colors from top to bottom)
#' plot_swatch(list(pal_seeblau, pal_pinky, pal_seegruen), flip = TRUE)      # compare palettes as columns
#' plot_swatch(pal_unikn_pref, ncol = 3, labels = "nr", asp = 1, flip = TRUE)  # fill tiles by column
#' plot_swatch(pal_unikn_pref, layout = "pie", shape = NA, rotate = 45)      # rotate by any angle
#' 
#' # Reference grids (by layout):
#' plot_swatch(sample(vivcol, 16), asp = 1, grid = TRUE)                    # through mark centers
#' plot_swatch(sample(vivcol, 16), asp = 1, grid = TRUE, grid_position = "boundary")  # between marks
#' plot_swatch(list(pal_seeblau, pal_pinky, pal_petrol), grid = TRUE)       # ticks below bands
#' plot_swatch(list(pal_seeblau, pal_pinky, pal_petrol), layout = "pie",    # rings 
#'             shape = 23, grid = TRUE)      
#' 
#' @family color functions
#'
#' @seealso
#' \code{\link{seecol}} for the standard view (what each color is: names, HEX and RGB values);
#' \code{\link{plot_cube}} for the cube view (where colors lie in 3D RGB space);
#' \code{\link{usecol}} for using color palettes;
#' \code{\link{sortpal}} for sorting colors;
#' \code{\link{newpal}} for defining new color palettes.
#'
#' @importFrom graphics par plot rect polygon points text title mtext
#' @importFrom grDevices col2rgb rgb
#'
#' @export


# plot_swatch: Definition ------

plot_swatch <- function(pal = "unikn_all",    # palette(s) or keyword
                        n = "all",            # nr of colors
                        alpha = NA,           # opacity
                        layout = "auto",      # "tile"/"line"/"donut"/"pie" ("auto": tile for 1, line for many)
                        shape = "square",     # "square"/"rect"/"circle"/pch, or "none"/NA (continuous)
                        labels = NULL,        # NULL: context-aware; else subset of "nr"/"name"/"hex"/"rgb", custom vector, or NA
                        label_pos = "auto",   # "auto" (per layout)/"center"/"below"/"outside"
                        order = "keep",       # "keep"/"rev"/"shuffle"/index/sortpal key
                        gap = NULL,           # gap between marks (fraction of cell; NULL: auto)
                        size = 1,             # shape size factor (multiplier of default; scalar, or a vector per color)
                        adj_x = 0,            # horizontal shift of marks (in cells, > 0: right; scalar, or a vector per color)
                        adj_y = 0,            # vertical shift of marks (in cells, > 0: up; scalar, or a vector per color)
                        angle = 0,            # rotation of "square"/"rect" shapes (in degrees, counterclockwise; scalar, or a vector per color)
                        layer = "keep",       # drawing order of marks: "keep"/"rev"/"size", or a rank (per color)
                        ncol = NULL,          # nr of tile columns (NULL: auto)
                        nrow = NULL,          # nr of tile rows (NULL: auto)
                        asp = NULL,           # aspect ratio (NULL: fill; 1 enforced for pie/donut)
                        rotate = 0,           # rotation of the entire layout (in degrees, counterclockwise; tile/line: multiples of 90)
                        flip = FALSE,         # flip the layout (tile/line: swap rows and columns; pie/donut: reverse direction)?
                        col_bg = NULL,        # background color
                        col_brd = NULL,       # border color of marks
                        lwd_brd = NULL,       # border line width
                        mark_bg_match = TRUE, # border shapes whose fill color matches the background color col_bg?
                        grid = FALSE,         # show a reference grid (behind the marks)?
                        grid_position = "center",  # grid lines "center" (through marks) or "boundary" (between marks)
                        col_grid = grey(.50, .50), # color of grid lines
                        lwd_grid = .60,       # line width of grid lines
                        main = NA,            # main title
                        sub = NULL,           # subtitle (bottom)
                        mar_note = NA,        # margin note (bottom right)
                        pal_names = NA,       # palette names
                        seed = NULL,          # seed (for order = "shuffle")
                        ...                   # passed to plot.default()
){
  
  
  # 1. Preparations: ------
  
  if (all(is.na(pal))) { return(NA) }
  
  # Resolve palette(s) into a named list of color vectors:
  pal_tmp <- plot_swatch_pals(pal, n = n, alpha = alpha, pal_names = pal_names)
  
  # Apply color order (within each palette):
  pal_tmp <- lapply(pal_tmp, plot_swatch_order, order = order, seed = seed)
  
  n_pal <- length(pal_tmp)
  multi <- (n_pal > 1)
  
  # Resolve layout ("auto"): tile for a single palette, line for multiple:
  layout <- tolower(as.character(layout)[1])
  
  if (layout %in% c("auto", "default")) { layout <- if (multi) "line" else "tile" }
  if (layout %in% c("ring"))            { layout <- "donut" }
  if (layout %in% c("circle"))          { layout <- "donut" }
  
  if (layout %in% c("tiles")) { layout <- "tile" }  # (synonym)
  layout <- match.arg(layout, c("tile", "line", "donut", "pie"))
  
  # Grid options: Show a grid (behind the marks), with lines through mark "center"s or along "boundary"s:
  show_grid <- isTRUE(grid)
  grid_pos  <- if (substr(tolower(as.character(grid_position)[1]), 1, 1) == "b") "boundary" else "center"
  
  # Orientation: Rotate and/or flip the entire layout (by mapping positions, see map_xy(); texts and shapes stay upright):
  if (is.null(rotate) || (length(rotate) == 1 && is.na(rotate))) { rotate <- 0 }
  
  if (!is.numeric(rotate) || length(rotate) != 1 || !is.finite(rotate)) {
    
    stop("'rotate' must be a finite number (in degrees).", call. = FALSE)
    
  }
  
  if ((layout %in% c("tile", "line")) && (rotate %% 90 != 0)) {
    
    stop("'rotate' must be a multiple of 90 (degrees) in the 'tile' and 'line' layouts.", call. = FALSE)
    
  }
  
  flip <- isTRUE(flip)
  swap <- (layout %in% c("tile", "line")) && swap_xy(rotate, flip)  # are rows and columns swapped?
  
  # Direction (dx, dy) in which an offset of the original layout points after mapping:
  map_dir <- function(dx, dy) {
    
    p_0 <- map_xy(0, 0, rotate, flip);  p_1 <- map_xy(dx, dy, rotate, flip)
    
    round(c(p_1$x - p_0$x, p_1$y - p_0$y))
    
  }
  
  # Text justification (adj) for a label placed in direction d of its object: 
  adj_dir <- function(d) { .50 - d / 2 }
  
  # Small-n "info" case: 
  # A few colors in a tile layout are shown large, with their full labels (name/hex/rgb) below each swatch (in a single row):
  k1         <- if (!multi) length(unlist(pal_tmp[[1]], use.names = FALSE)) else NA_integer_
  info_small <- (layout == "tile") && !multi && !is.na(k1) && (k1 <= 4L)
  
  # Resolve shape ("none"/NA => continuous):
  shape_none <- FALSE
  shape_vec  <- NULL  # per-color resolved shapes (non-NULL => a vector 'shape', one per color)
  
  # Resolve a single shape value to a keyword ("square"/"rect"/"circle") or a numeric pch:
  resolve_shape1 <- function(s){
    
    num <- suppressWarnings(as.numeric(s))
    
    if (!is.na(num)) { return(as.numeric(num)) }  # a numeric pch symbol
    
    match.arg(tolower(as.character(s)), c("square", "rect", "circle"))  # a keyword (errors if invalid)
    
  }
  
  if (length(shape) > 1) {  # a vector of shapes (one per color): only for a single palette in tile/line
    
    if (multi) { stop("A vector of 'shape' values is only supported for a single color palette.", call. = FALSE) }
    if (!(layout %in% c("tile", "line"))) { stop("A vector of 'shape' values is only supported in the 'tile' and 'line' layouts.", call. = FALSE) }
    
    n_c <- length(unlist(pal_tmp[[1]], use.names = FALSE))
    
    if (length(shape) != 1L && (n_c %% length(shape) != 0L)) { warning(paste0("A vector 'shape' of length ", length(shape), " does not evenly divide the ", n_c, " colors of 'pal' (recycled with a partial final cycle)."), call. = FALSE) }
    
    shape_vec  <- lapply(rep_len(shape, n_c), resolve_shape1)  # resolved, one per color
    shape      <- shape_vec[[1]]                               # scalar fallback (first color's shape)
    shape_none <- FALSE
    
  } else if (length(shape) == 1 && (is.na(shape) || (is.character(shape) &&
                                                     tolower(shape) %in% c("none", "fill", "no")))) {
    
    shape_none <- TRUE
    
    shape <- "none"
    
  } else if (is.character(shape)) {
    
    shape <- match.arg(tolower(shape), c("square", "rect", "circle"))
    
  }  # else: a numeric pch (used as-is)
  
  is_pch <- if (!is.null(shape_vec)) any(vapply(shape_vec, is.numeric, logical(1))) else is.numeric(shape)
  
  
  # Any round marks (circle/pch), in a scalar or vector shape? (Used for the default 'gap'):
  
  shape_is_round <- if (!is.null(shape_vec)) {
    
    any(vapply(shape_vec, function(s) is.numeric(s) || identical(s, "circle"), logical(1)))
    
  } else {
    
    is_pch || identical(shape, "circle")
    
  }
  
  # Default gap (a gutter for discrete marks; none for continuous):
  # Base (square/rectangle tiles): gap = 0.3695 - 0.1212 * log10(n), clamped to [0.20, 0.333]
  # (rises for small n: n = 2 -> 0.333, n = 10 -> ~0.25,
  # reaching the 0.20 floor by n ~ 25). Round marks (circle/pch) use a fixed gap (0.15),
  # so that they read as distinct dots; the 'line' layout is seamless (gap = 0) by default.
  
  if (is.null(gap)) {
    
    if (shape_none || layout == "line") {
      
      gap <- 0                                           # continuous fill / seamless line
      
    } else if (shape_is_round) {
      
      gap <- .15                                         # round marks: fixed gap (so circles read as distinct dots)
      
    } else if (info_small) {
      
      gap <- .05                                         # few colors (info case): tight gutter -> larger swatches
      
    } else {
      
      n_col <- max(vapply(pal_tmp, length, integer(1)))
      base  <- max(0.20, min(0.333, 0.3695 - 0.1212 * log10(n_col)))  # square/rectangle tiles
      
      gap <- base                                        # square/rectangle tiles
      
    }
    
  }
  
  gap <- max(0, min(gap, 0.90))
  
  # Context-aware default labels:
  if (is.null(labels)) {
    
    labels <- switch(layout,
                     # tile: none (dense), but full labels for a few colors (info case):
                     "tile"  = if (info_small) c("nr", "name", "hex", "rgb") else NA,
                     "line"  = "name",
                     "donut" = "name",    # names placed outside the ring
                     # pie: names outside for continuous wedges, but index ("nr")
                     # inside the marks of a packed pie (names rarely fit there):
                     "pie"   = if (shape_none) "name" else "nr")
    
  }
  
  # Expand the "all" label shortcut to the full set:
  if (is.character(labels) && any(tolower(labels) == "all")) { labels <- c("nr", "name", "hex", "rgb") }
  
  # Whether labels resolve to "none" (used to keep basic plots clean):
  labels_none <- (length(labels) == 1) &&
    (isFALSE(labels) || all(is.na(labels)) ||
       (is.character(labels) && tolower(labels) %in% c("no", "none", "")))
  
  # Resolve label position ("auto" keeps each layout's default placement):
  label_pos <- tolower(as.character(label_pos)[1])
  
  if (label_pos %in% c("below", "under", "bottom", "down", "b")) {
    
    label_pos <- "below"
    
  } else if (label_pos %in% c("outside", "out", "radial")) {
    
    label_pos <- "outside"
    
  } else if (label_pos %in% c("center", "centre", "mid", "in", "on")) {
    
    label_pos <- "center"
    
  } else {
    
    label_pos <- "auto"
    
  }
  
  # Small-n info tiles read best with labels below each (large) swatch:
  if (info_small && label_pos == "auto") { label_pos <- "below" }
  
  # Title: Only shown when explicitly provided (via 'main'); no automatic default.
  
  # Border defaults: Resolve the interplay of col_brd and lwd_brd (as in seecol() and plot_cube()):
  brd_vec <- NULL  # per-color border colors (non-NULL => a vector col_brd/lwd_brd, one per color)
  lwd_vec <- NULL  # per-color border widths
  
  if ((length(col_brd) > 1) || (length(lwd_brd) > 1)) {  # vector border(s): single palette, tile/line only
    
    if (multi) { stop("A vector 'col_brd'/'lwd_brd' is only supported for a single color palette.", call. = FALSE) }
    if (!(layout %in% c("tile", "line"))) { stop("A vector 'col_brd'/'lwd_brd' is only supported in the 'tile' and 'line' layouts.", call. = FALSE) }
    
    n_c <- length(unlist(pal_tmp[[1]], use.names = FALSE))
    
    recyc <- function(v, nm){  # recycle a vector input to n_c colors (warn on a partial final cycle):
      
      if (is.null(v)) { return(NULL) }
      
      if (length(v) != 1L && (n_c %% length(v) != 0L)) { warning(paste0("A vector '", nm, "' of length ", length(v), " does not evenly divide the ", n_c, " colors of 'pal' (recycled with a partial final cycle)."), call. = FALSE) }
      
      rep_len(v, n_c)
      
    }
    
    cb <- recyc(col_brd, "col_brd")
    lb <- recyc(lwd_brd, "lwd_brd")
    
    # Resolve the col_brd <-> lwd_brd interplay once (as resolve_brd() does for scalars):
    if (!is.null(cb) && is.null(lb)) { lb <- rep(1, n_c) }           # col_brd without lwd_brd: width 1
    if (is.null(cb) && !is.null(lb)) { cb <- rep("grey50", n_c) }    # lwd_brd without col_brd: grey border
    
    if (!is.null(lb)) {  # invalid widths (<= 0, NA, non-numeric) fall back to 1:
      
      lb  <- suppressWarnings(as.numeric(lb))
      lb[is.na(lb) | (lb <= 0)] <- 1
      
    }
    
    brd_vec <- if (is.null(cb)) rep(NA_character_, n_c) else cb  # NA element => borderless (bc() fallback applies)
    lwd_vec <- if (is.null(lb)) rep(1, n_c) else lb
    
    brd <- NA  # scalar fallbacks (unused once brd_vec/lwd_vec drive the tile/line draws):
    lwd <- 1
    
  } else {  # scalar col_brd / lwd_brd (as before):
    
    brd_set <- resolve_brd(col_brd = col_brd, lwd_brd = lwd_brd, col_default = "grey50")
    col_brd <- brd_set$col_brd
    lwd_brd <- brd_set$lwd_brd
    
    brd <- if (is.null(col_brd)) NA else col_brd
    lwd <- if (is.null(lwd_brd)) 1 else lwd_brd
    
  }
  
  mark_bg_match <- isTRUE(mark_bg_match)  # normalize to a single logical (NA/other => FALSE)
  
  # Border color of a mark (fill 'fc', color index 'i'):
  # - an explicit 'col_brd' is always used (per-color when a vector was given);
  # - else the border matches the fill (closing anti-alias seams), EXCEPT when the fill
  #   equals the background: when 'mark_bg_match' is TRUE, a subtle grid-colored border
  #   then keeps the shape visible (else the mark is left borderless, blending in).
  # ('bg_fill' is resolved below, before any drawing, so it is available when 'bc' is called.)
  
  bc <- function(fc, i = NULL) {
    
    b <- if (!is.null(brd_vec) && !is.null(i)) brd_vec[[i]] else brd
    
    if (!is.na(b)) { return(b) }
    
    if (mark_bg_match && is_col_match(fc, bg_fill)) { return(col_grid) }
    
    fc
    
  }
  
  # Border width of a mark (color index 'i'): per-color when a vector 'lwd_brd' was given.
  lw <- function(i = NULL) { if (!is.null(lwd_vec) && !is.null(i)) lwd_vec[[i]] else lwd }
  
  
  # Shape size factor: a multiplier of each mark's default size (1 = default; < 1 shrinks,
  # > 1 grows, possibly overlapping; 0 hides the mark). A scalar applies to all layouts; a vector
  # (one per color, recycled) is only supported for a single palette in the "tile"/"line" layouts.
  
  size_vec <- NULL  # per-color size factors (non-NULL => a vector 'size')
  size_s   <- 1     # scalar size factor (fallback, and the value used in all layouts)
  
  if (!is.numeric(size) || any(!is.finite(size)) || any(size < 0)) {
    
    stop("'size' must be (a vector of) non-negative number(s) (0 hides the mark).", call. = FALSE)
    
  }
  
  if (length(size) > 1) {  # vector 'size': single palette, tile/line only
    
    if (multi) { 
      
      stop("A vector 'size' is only supported for a single color palette.", call. = FALSE) 
      
    }
    
    if (!(layout %in% c("tile", "line"))) { 
      
      stop("A vector 'size' is only supported in the 'tile' and 'line' layouts.", call. = FALSE) 
      
    }
    
    n_cs <- length(unlist(pal_tmp[[1]], use.names = FALSE))
    
    if (n_cs %% length(size) != 0L) { 
      
      warning(paste0("A vector 'size' of length ", length(size), " does not evenly divide the ", n_cs, " colors of 'pal' (recycled with a partial final cycle)."), call. = FALSE) 
      
    }
    
    size_vec <- rep_len(size, n_cs)
    size_s   <- size_vec[[1]]  # scalar fallback (first color's factor)
    
  } else {
    
    size_s <- size
    
  }
  
  # Size factor of a mark (color index 'i'): per-color when a vector 'size' was given.
  sz <- function(i = NULL) { if (!is.null(size_vec) && !is.null(i)) size_vec[[i]] else size_s }
  
  # Adjusting (nudging) the positions of marks and their labels (in cell units): A scalar applies to 
  # all marks, a vector (one per color, recycled) is only supported for a single palette. 
  
  get_adj <- function(v, nm) {
    
    if (is.null(v) || (length(v) == 1 && is.na(v))) { return(0) }
    
    if (!is.numeric(v) || length(v) == 0 || any(!is.finite(v))) {
      
      stop(paste0("'", nm, "' must be (a vector of) finite number(s) (in cell units)."), call. = FALSE)
      
    }
    
    if (length(v) == 1) { return(v) }
    
    if (multi) { stop(paste0("A vector '", nm, "' is only supported for a single color palette."), call. = FALSE) }
    
    n_cl <- length(unlist(pal_tmp[[1]], use.names = FALSE))
    
    if (n_cl %% length(v) != 0L) {
      
      warning(paste0("A vector '", nm, "' of length ", length(v), " does not evenly divide the ", n_cl, " colors of 'pal' (recycled with a partial final cycle)."), call. = FALSE)
      
    }
    
    rep_len(v, n_cl)
    
  } # get_adj().
  
  adj_x <- get_adj(adj_x, "adj_x")
  adj_y <- get_adj(adj_y, "adj_y")
  
  if (shape_none && any(c(adj_x, adj_y) != 0)) {  # continuous shapes are not shifted:
    
    message("plot_swatch: 'adj_x' and 'adj_y' are ignored for continuous shapes (shape = \"none\").")
    adj_x <- 0
    adj_y <- 0
    
  }
  
  # Shift of a mark (color index 'i', in cell units):
  ax <- function(i) { if (length(adj_x) > 1) adj_x[[i]] else adj_x }
  ay <- function(i) { if (length(adj_y) > 1) adj_y[[i]] else adj_y }
  
  # Rotation angle of "square"/"rect" shapes (in degrees, counterclockwise): A scalar applies to 
  # all marks, a vector (one per color, recycled) is only supported for a single palette. 
  if (is.null(angle) || (length(angle) == 1 && is.na(angle))) { angle <- 0 }
  
  if (!is.numeric(angle) || length(angle) == 0 || any(!is.finite(angle))) {
    
    stop("'angle' must be (a vector of) finite number(s) (in degrees).", call. = FALSE)
    
  }
  
  ang_vec <- angle
  
  if (length(angle) > 1) {  # vector 'angle': single palette only
    
    if (multi) { stop("A vector 'angle' is only supported for a single color palette.", call. = FALSE) }
    
    n_ca <- length(unlist(pal_tmp[[1]], use.names = FALSE))
    
    if (n_ca %% length(angle) != 0L) {
      
      warning(paste0("A vector 'angle' of length ", length(angle), " does not evenly divide the ", n_ca, " colors of 'pal' (recycled with a partial final cycle)."), call. = FALSE)
      
    }
    
    ang_vec <- rep_len(angle, n_ca)
    
  }
  
  # Message, if an angle is set for any shape that is not rotated: 
  can_rotate <- if (!is.null(shape_vec)) {
    
    vapply(shape_vec, function(s) is.character(s) && s %in% c("square", "rect"), logical(1))
    
  } else {
    
    !shape_none && is.character(shape) && shape %in% c("square", "rect")
    
  }
  
  if (any((ang_vec %% 360 != 0) & !can_rotate)) {
    
    message("plot_swatch: 'angle' only rotates \"square\" and \"rect\" shapes (and is ignored for other shapes).")
    
  }
  
  # Clipping of a mark (color index 'i'): Shifted or rotated marks may extend into the margins 
  # (all others use the current setting, i.e., are clipped to the plot region by default):
  is_rotated <- (ang_vec %% 360 != 0) & can_rotate
  
  mark_xpd <- function(i) {
    
    if (ax(i) != 0 || ay(i) != 0 || is_rotated[[min(i, length(is_rotated))]]) TRUE else par("xpd")
    
  }
  
  
  # Draw a rectangle with center (xc, yc) and half-width/-height (hw, hh), rotated by the angle of color index 'i':
  
  draw_rect <- function(xc, yc, hw, hh, i, ...) {
    
    ang_i <- if (length(ang_vec) > 1) ang_vec[[i]] else ang_vec
    
    if (shape_none || (ang_i %% 360 == 0)) {  # no rotation:
      
      rect(xc - hw, yc - hh, xc + hw, yc + hh, ...)
      
    } else {  # rotate the 4 corners in inches (to avoid distortions by the plot's aspect ratio): 
      
      pin <- par("pin"); usr <- par("usr")
      sx  <- pin[1] / (usr[2] - usr[1])
      sy  <- pin[2] / (usr[4] - usr[3])
      
      rad <- ang_i * pi / 180
      dx  <- c(-hw, hw, hw, -hw) * sx
      dy  <- c(-hh, -hh, hh, hh) * sy
      
      polygon(xc + (dx * cos(rad) - dy * sin(rad)) / sx,
              yc + (dx * sin(rad) + dy * cos(rad)) / sy, ...)
      
    }
    
  } # draw_rect().
  
  # Drawing order ('layer'): Which marks are drawn first (at the bottom) or last (on top), 
  # where marks overlap (e.g., for size > 1). Labels are always drawn after all marks.
  # - a keyword: "keep" (in position order), "rev" (reversed), or "size" (larger marks first);
  # - a numeric rank per color (of the original palette, recycled): lower ranks are drawn first,
  #   higher ranks on top (ties keep the position order). Only for a single color palette.
  layer_kw  <- "keep"
  layer_num <- NULL
  
  if (is.null(layer) || (length(layer) == 1 && is.na(layer))) {
    
    layer_kw <- "keep"
    
  } else if (is.character(layer)) {
    
    layer_kw <- tolower(layer[1])
    
    if (layer_kw %in% c("default", "none", "position")) { layer_kw <- "keep" }
    if (layer_kw %in% c("reverse", "reversed"))         { layer_kw <- "rev" }
    
    layer_kw <- match.arg(layer_kw, c("keep", "rev", "size"))
    
  } else if (is.numeric(layer)) {
    
    if (any(!is.finite(layer))) { stop("A numeric 'layer' must contain finite (rank) values.", call. = FALSE) }
    if (multi && length(layer) > 1) { stop("A vector of 'layer' ranks is only supported for a single color palette.", call. = FALSE) }
    
    n_cl <- length(unlist(pal_tmp[[1]], use.names = FALSE))
    
    if (length(layer) != 1L && (n_cl %% length(layer) != 0L)) { 
      
      warning(paste0("A vector 'layer' of length ", length(layer), " does not evenly divide the ", n_cl, " colors of 'pal' (recycled with a partial final cycle)."), call. = FALSE) 
      
    }
    
    layer_num <- rep_len(layer, n_cl)
    
  } else {
    
    stop("'layer' must be a keyword (\"keep\", \"rev\", \"size\") or a numeric rank (per color).", call. = FALSE)
    
  }
  
  # Drawing sequence of the k positions of a color vector 'cols' (as ordered by 'order'):
  layer_seq <- function(cols){
    
    k   <- length(cols)
    pos <- seq_len(k)
    
    if (!is.null(layer_num)) {  # ranks refer to the colors of the original palette (tracked by 'ix0'):
      
      ix0 <- attr(cols, "ix0")
      
      if (is.null(ix0) || length(ix0) != k) { ix0 <- pos }
      
      rk <- rep_len(layer_num, max(c(ix0, length(layer_num))))[ix0]
      
      return(order(rk, pos))
      
    }
    
    switch(layer_kw,
           "keep" = pos,
           "rev"  = rev(pos),
           "size" = order(-vapply(pos, function(i) sz(i), numeric(1)), pos))  # larger marks first (smaller ones on top)
    
  }
  
  # Hand tuned marker (pch) sizing: cex so that a symbol's bounding box fills a cell of 'target_in' inches.
  # 'k_pch' is the bounding-box extent per unit (cex * char-height), empirically calibrated and
  # device-independent, so that symbols 21-25 fill their cell (closing the gap at gap = 0), rather
  # than appearing smaller than the "square"/"circle" shapes. Other pch values use the circle value.
  k_pch    <- c("21" = .38, "22" = .34, "23" = .47, "24" = .51, "25" = .51)
  pch_fill <- .975  # was .96: Occupy slightly under the full cell, so point-contact symbols just touch (vs. overlap)
  pch_cex  <- function(target_in, sh = shape){
    
    key <- as.character(sh)
    kk  <- if (is.numeric(sh) && (key %in% names(k_pch))) k_pch[[key]] else .38
    
    # Square (22) touches edge-to-edge, so it keeps full fill (tiles gap-free); the point-contact
    # symbols (21/23/24/25) are nudged in by 'pch_fill' so that they just touch rather than overlap:
    ff <- if (is.numeric(sh) && key == "22") 1 else pch_fill
    
    ff * target_in / (kk * graphics::par("cin")[2])
    
  }
  
  
  # 2. Canvas / par: ------
  
  # Save only the par settings we change (so the function composes with par(mfrow), etc.):
  op <- par(c("mar", "bg"))
  on.exit(par(op))
  
  has_sub  <- !is.null(sub)  && !all(is.na(sub))  && any(nchar(sub) > 0)
  has_main <- !is.null(main) && !is.na(main)      && nchar(main) > 0
  has_note <- !is.null(mar_note) && !all(is.na(mar_note)) && any(nchar(mar_note) > 0)
  
  mar_b <- if (has_sub || has_note) 4 else if (layout == "line" && !labels_none) 2 else 1
  mar_t <- if (has_main) 2.5 else 1
  
  # Room at left for palette names (only when they will be shown):
  mar_l <- if ((layout == "line" && (multi || !labels_none)) || (layout == "tile" && multi)) 6 else 1
  mar_r <- 1
  
  # Palette names move with the layout (from the left to the right, top, or bottom):
  dir_nm <- if (layout %in% c("tile", "line")) map_dir(-1, 0) else c(-1, 0)
  add_b  <- 0      # extra lines at the bottom (above any sub or mar_note)
  rot_nm <- FALSE  # rotate names on top/bottom?
  
  if (dir_nm[1] > 0) {  # names at right:
    
    mar_r <- mar_l
    mar_l <- 1
    
  } else if (dir_nm[2] != 0) {  # names on top or bottom of vertical bands:
    
    mar_l <- 1
    
    if (multi || (layout == "line" && !labels_none)) {
      
      # Rotate names (by 45 degrees), if they are much wider than a band (using estimated widths, in inches):
      nm_in  <- max(nchar(names(pal_tmp))) * .50 * .90 * par("cin")[1]
      rot_nm <- nm_in > 1.4 * (par("fin")[1] / n_pal)
      add_nm <- if (rot_nm) .65 * nm_in / par("csi") else .50
      
      if (dir_nm[2] > 0) { mar_t <- mar_t + add_nm } else { add_b <- add_nm;  mar_b <- mar_b + add_b }
      
      if (rot_nm) { if (dir_nm[2] > 0) { mar_r <- 1 + .80 * add_nm } else { mar_l <- 1 + .80 * add_nm } }
      
    }
    
  }
  
  par(mar = c(mar_b, mar_l, mar_t, mar_r))
  
  # Drop any name (unikn colors are named, e.g. c(Seeblau = "#59C7EB"); par() misreads a named 'bg'):
  if (!is.null(col_bg)) { col_bg <- unname(col_bg) }
  
  if (!is.null(col_bg)) { par(bg = col_bg) }
  
  # Background color that marks are compared to (see 'mark_bg_match'): 
  # If col_bg is NULL, use the current background (e.g., set by plot_panels_set() or par(bg)), 
  # but treat a fully transparent background (e.g., the default of pdf()) as "white":
  bg_fill <- if (is.null(col_bg)) par("bg") else col_bg
  if (is.null(col_bg) && grDevices::col2rgb(bg_fill, alpha = TRUE)["alpha", 1] == 0) { bg_fill <- "white" }
  
  # Aspect: enforce asp = 1 for pie/donut; else honor 'asp' (NULL: fill):
  use_asp <- if (layout %in% c("pie", "donut")) 1 else asp
  
  
  # 3. Draw: ------
  
  
  # -- Helper: draw the name of a palette (next to its band, at x/y): ----
  
  draw_pal_name <- function(x, y, name) {
    
    cex_nm <- .90
    
    if (!swap) {  # names at left or right:
      
      text(x, y, name, xpd = TRUE, adj = if (dir_nm[1] > 0) 0 else 1, cex = cex_nm)
      
    } else if (rot_nm) {  # rotated names (on top or bottom): 
      
      text(x, y, name, xpd = TRUE, srt = 45, adj = if (dir_nm[2] > 0) c(0, .50) else c(1, .50), cex = .75)
      
    } else {  # horizontal names (on top or bottom), shrunk to fit the width of a band:
      
      wd_nm  <- max(graphics::strwidth(names(pal_tmp), units = "inches", cex = cex_nm))
      wd_bnd <- .92 * par("pin")[1] / n_pal
      if (wd_nm > .95 * wd_bnd) { cex_nm <- max(.50, cex_nm * .95 * wd_bnd / wd_nm) }
      
      text(x, y, name, xpd = TRUE, adj = adj_dir(dir_nm), cex = cex_nm)
      
    }
    
  } # draw_pal_name().
  
  
  # -- Helper: draw a vector of colors as tiles (a lattice of cells) in box [x0,x1] x [y0,y1]: ----
  #    (nc x nr: columns x rows BEFORE any flipping/rotating)
  
  draw_tile_cells <- function(cols, x0, x1, y0, y1, nc, nr, lab_list = NULL, shapes = NULL){
    
    k    <- length(cols)
    nc_d <- if (swap) nr else nc  # columns and rows as drawn
    nr_d <- if (swap) nc else nr
    cw   <- (x1 - x0) / nc_d
    ch   <- (y1 - y0) / nr_d
    gx  <- gap * cw / 2
    gy  <- gap * ch / 2
    
    
    # User-unit -> inch scale (for round circles / pch sizing):
    
    pin <- par("pin"); usr <- par("usr")
    sx  <- pin[1] / (usr[2] - usr[1])
    sy  <- pin[2] / (usr[4] - usr[3])
    
    
    # Label strip beneath each mark (for label_pos = "below"); 0 otherwise:
    
    n_ll  <- if (!is.null(lab_list)) max(0L, vapply(lab_list, length, integer(1))) else 0L
    below <- (label_pos == "below") && (n_ll > 0)
    lab_h     <- 0
    lab_y_off <- 0  # offset (from cell bottom + gap) to the label block's vertical center
    
    if (below) {
      
      if (info_small) {  # strip sized to the label lines; extra whitespace goes above (not below) them:
        
        lh        <- graphics::strheight("Ag", cex = .70)
        bot_pad   <- .25 * lh                            # small margin below the labels
        lab_h     <- min((n_ll + 1.9) * lh, .62 * ch)    # the rest is whitespace above the labels
        lab_y_off <- bot_pad + n_ll * lh / 2             # anchor the block near the strip bottom
        
      } else {
        
        lab_h     <- min(.40, .12 * n_ll + .04) * ch
        lab_y_off <- lab_h / 2
        
      }
      
    }
    
    lseq <- layer_seq(cols)
    
    for (pass in 1:2) {  # pass 1: marks (in 'layer' order); pass 2: labels (on top of all marks)
      
      for (i in (if (pass == 1) lseq else seq_len(k))) {
        
        if (sz(i) == 0) { next }       # 'size' = 0 hides this mark (and its label)
        
        r  <- ceiling(i / nc)          # row (from top)
        c  <- i - (r - 1) * nc         # column (from left)
        
        if (flip || (rotate %% 360 != 0)) {  # row and column as drawn:
          
          p_i <- map_xy(c - .50, nr - r + .50, rotate, flip, xlim = c(0, nc), ylim = c(0, nr))
          c   <- round(p_i$x + .50)
          r   <- round(nr_d - p_i$y + .50)
          
        }
        
        xl <- x0 + (c - 1 + ax(i)) * cw       # left of this cell (shifted by 'adj_x')
        yt <- y1 - (r - 1 - ay(i)) * ch       # top of this cell (shifted by 'adj_y')
        cb <- yt - ch                  # bottom of this cell
        xc <- xl + cw / 2
        
        
        # Mark region (raised above the label strip when labels go below):
        
        m_xl  <- xl + gx
        m_xr  <- xl + cw - gx
        m_bot <- cb + gy + lab_h
        m_top <- yt - gy
        yc    <- (m_bot + m_top) / 2
        mw    <- m_xr - m_xl
        mh    <- m_top - m_bot
        
        sh_i <- if (!is.null(shapes)) shapes[[i]] else shape  # this color's shape (vector or scalar)
        
        if (pass != 1) {
          
          # (marks are only drawn in pass 1)
          
        } else if (shape_none || (is.character(sh_i) && sh_i %in% c("square", "rect"))) {
          
          hw <- (mw / 2) * sz(i); hh <- (mh / 2) * sz(i)  # 'size' shrinks/grows about the cell center
          draw_rect(xc, yc, hw, hh, i, col = cols[i], border = bc(cols[i], i), lwd = lw(i), xpd = mark_xpd(i))
          
        } else if (identical(sh_i, "circle")) {
          
          rr <- min(mw / 2, mh / 2) * sz(i)  # radius (in the smaller device direction)
          rx <- rr; ry <- rr
          
          if (sx > 0 && sy > 0) { # equalize to a round circle (in inches):
            
            rin <- min(rr * sx, rr * sy)
            rx  <- rin / sx; ry <- rin / sy
            
          }
          
          a  <- seq(0, 2 * pi, length.out = 64)
          
          polygon(xc + rx * cos(a), yc + ry * sin(a), col = cols[i], border = bc(cols[i], i), lwd = lw(i), xpd = mark_xpd(i))
          
        } else if (is.numeric(sh_i)) {
          
          cexp <- pch_cex(min(mw, mh) * min(sx, sy) * sz(i), sh_i)  # fill the mark region (scaled by 'size')
          
          points(xc, yc, pch = sh_i, bg = cols[i], col = bc(cols[i], i),
                 cex = max(.30, cexp), lwd = lw(i), xpd = mark_xpd(i))
          
        }
        
        
        # Labels: in the strip below the mark, or centered inside it (contrast color):
        
        if (pass == 2 && !is.null(lab_list) && !is.null(lab_list[[i]])) {
          
          if (below) {
            
            text(xc, cb + gy + lab_y_off, paste(lab_list[[i]], collapse = "\n"),
                 cex = .70, xpd = TRUE)
            
          } else {
            
            text(xc, yc, paste(lab_list[[i]], collapse = "\n"),
                 cex = .70, col = col_luminance_contrast(cols[i]), xpd = mark_xpd(i))
            
          }
          
        }
      }
    }  # (pass)
    
  } # draw_tile_cells().
  
  
  # -- Helpers: draw a reference grid (behind the marks) for each layout: ----
  
  
  # (a) Grid lines for a lattice of nc x nr cells in box [x0,x1] x [y0,y1]:
  
  draw_grid_lines <- function(x0, x1, y0, y1, nc, nr){
    
    if (!show_grid) { return(invisible()) }
    
    if (swap) { nc_0 <- nc;  nc <- nr;  nr <- nc_0 }  # columns and rows as drawn
    
    cw <- (x1 - x0) / nc;  ch <- (y1 - y0) / nr
    
    if (grid_pos == "center") {
      
      xs <- x0 + (seq_len(nc) - .50) * cw;  ys <- y0 + (seq_len(nr) - .50) * ch
      
    } else {
      
      xs <- x0 + (0:nc) * cw;  ys <- y0 + (0:nr) * ch
      
    }
    
    segments(xs, y0, xs, y1, col = col_grid, lwd = lwd_grid)
    segments(x0, ys, x1, ys, col = col_grid, lwd = lwd_grid)
    
  } # draw_grid_lines().
  
  
  # (b) Short tick marks below a band of k colors (at x = 0, ..., k), from y down to y - len
  #     (every color for up to 10 colors, else every 5th):
  
  draw_grid_ticks <- function(k, y, len){
    
    if (!show_grid) { return(invisible()) }
    
    step <- if (k <= 10) 1L else 5L
    
    if (grid_pos == "center") {
      
      ix <- seq_len(k);  ix <- ix[(ix %% step == 0) | (step == 1)];  xs <- ix - .50
      
    } else {
      
      xs <- 0:k;  xs <- xs[(xs %% step == 0) | (xs == k)]
      
    }
    
    p_0 <- to_xy(xs, y);  p_1 <- to_xy(xs, y - len)
    
    segments(p_0$x, p_0$y, p_1$x, p_1$y, col = col_grid, lwd = lwd_grid, xpd = TRUE)
    
  } # draw_grid_ticks().
  
  # (c) Rings (circles around the origin) of radii r:
  draw_grid_rings <- function(r){
    
    if (!show_grid) { return(invisible()) }
    
    a <- seq(0, 2 * pi, length.out = 241)
    
    for (ri in r[r > 0]) { lines(ri * cos(a), ri * sin(a), col = col_grid, lwd = lwd_grid) }
    
  } # draw_grid_rings().
  
  
  # -- Helper: pick a contrasting text color (black/white) for a fill: ----
  
  col_luminance_contrast <- function(col){
    
    cr <- grDevices::col2rgb(col)[, 1] / 255
    
    lum <- 0.2126 * cr[1] + 0.7152 * cr[2] + 0.0722 * cr[3]
    
    if (lum > 0.55) "black" else "white"
    
  }
  
  if (layout == "tile") {  # ---- TILE (single palette; or vertical bands for multiple) ----
    
    if (!multi) {
      
      cols <- plot_swatch_cols(pal_tmp[[1]])
      k    <- length(cols)
      
      if (!is.null(asp)) {  # fixed aspect (e.g., asp = 1): integer lattice -> square cells (centered)
        
        nc <- if (!is.null(ncol)) ncol else if (!is.null(nrow)) ceiling(k / nrow) else if (info_small) k else max(1L, ceiling(sqrt(k)))
        nc <- max(1L, min(nc, k))
        nr <- if (!is.null(nrow)) nrow else ceiling(k / nc)
        
        nc_d <- if (swap) nr else nc  # columns and rows as drawn
        nr_d <- if (swap) nc else nr
        
        plot(0, type = "n", xlim = c(0, nc_d), ylim = c(0, nr_d), asp = use_asp,
             xaxt = "n", yaxt = "n", xlab = "", ylab = "", bty = "n", main = "", ...)
        
        lab_list <- plot_swatch_labels(cols, labels)
        draw_grid_lines(0, nc_d, 0, nr_d, nc, nr)
        draw_tile_cells(cols, 0, nc_d, 0, nr_d, nc, nr, lab_list, shapes = shape_vec)
        
      } else {  # fill the plotting area (cells may be slightly rectangular):
        
        plot(0, type = "n", xlim = c(0, 1), ylim = c(0, 1), asp = use_asp,
             xaxt = "n", yaxt = "n", xlab = "", ylab = "", bty = "n", main = "", ...)
        
        # Aspect-aware columns (fill the plotting area), unless user set ncol/nrow:
        pin   <- par("pin")
        if (swap) { pin <- rev(pin) }  # (before flipping/rotating)
        a_dev <- if (pin[2] > 0) pin[1] / pin[2] else 1
        
        nc <- if (!is.null(ncol)) ncol else if (!is.null(nrow)) ceiling(k / nrow) else if (info_small) k else
          max(1L, round(sqrt(k * a_dev)))
        nc <- max(1L, min(nc, k))
        
        nr <- if (!is.null(nrow)) nrow else ceiling(k / nc)
        
        lab_list <- plot_swatch_labels(cols, labels)
        draw_grid_lines(0, 1, 0, 1, nc, nr)
        draw_tile_cells(cols, 0, 1, 0, 1, nc, nr, lab_list, shapes = shape_vec)
        
      }
      
    } else {  # multiple palettes: stacked vertical bands, each a mini-lattice of tiles:
      
      plot(0, type = "n", xlim = c(0, 1), ylim = c(0, 1), asp = use_asp,
           xaxt = "n", yaxt = "n", xlab = "", ylab = "", bty = "n", main = "", ...)
      
      bh <- 1 / n_pal
      pin   <- par("pin")
      if (swap) { pin <- rev(pin) }  # (before flipping/rotating)
      
      for (j in seq_len(n_pal)) {
        
        cols <- plot_swatch_cols(pal_tmp[[j]])
        
        k    <- length(cols)
        y1   <- 1 - (j - 1) * bh
        y0   <- 1 - j * bh
        
        a_band <- if ((pin[2] * bh) > 0) (pin[1]) / (pin[2] * bh) else 1
        
        nc <- if (!is.null(ncol)) ncol else max(1L, round(sqrt(k * a_band)))
        nc <- max(1L, min(nc, k))
        nr <- ceiling(k / nc)
        
        box <- lapply(map_xy(c(0, 1), c(y0 + .01, y1 - .01), rotate, flip), sort)  # band as drawn
        
        draw_grid_lines(box$x[1], box$x[2], box$y[1], box$y[2], nc, nr)
        draw_tile_cells(cols, box$x[1], box$x[2], box$y[1], box$y[2], nc, nr,
                        plot_swatch_labels(cols, labels))
        
        p_nm <- map_xy(-.02, (y0 + y1) / 2, rotate, flip)
        draw_pal_name(p_nm$x, p_nm$y, names(pal_tmp)[j])
        
      }
      
    }
    
  } else if (layout == "line") {  # ---- LINE (one row per palette) ----
    
    max_k <- max(vapply(pal_tmp, length, integer(1)))
    
    cex_lab <- 0.65
    
    # Assemble the label lines (nr/name/hex/rgb, in that order) shown BELOW each band.
    # All labels stay below the band (the y-dimension carries little information here).
    # If labels are too wide to fit a band horizontally, they rotate 45 degrees (as in
    # seecol), and the band row is raised to open up a taller label zone below it.
    
    build_lines <- function(cols){
      
      if (labels_none) { return(vector("list", length(cols))) }
      
      want <- if (is.character(labels)) tolower(labels) else labels
      kw   <- is.character(labels) && all(want %in% c("nr", "name", "names", "hex", "rgb"))
      k    <- length(cols)
      
      if (!kw) { return(plot_swatch_labels(cols, labels)) }  # custom labels (one per color)
      
      nms  <- names(cols); if (is.null(nms)) nms <- rep("", k)
      rgbm <- grDevices::col2rgb(cols)
      hxv  <- toupper(grDevices::rgb(rgbm[1, ], rgbm[2, ], rgbm[3, ], maxColorValue = 255))
      nmv  <- ifelse(nms == "" | is.na(nms), hxv, nms)
      ix0  <- attr(cols, "ix0"); if (is.null(ix0) || length(ix0) != k) { ix0 <- seq_len(k) }
      out  <- vector("list", k)
      
      for (i in seq_len(k)) {
        
        ln <- character(0)
        if ("nr" %in% want)                    { ln <- c(ln, as.character(ix0[i])) }
        if (any(c("name", "names") %in% want)) { ln <- c(ln, nmv[i]) }
        if ("hex" %in% want)                   { ln <- c(ln, hxv[i]) }
        if ("rgb" %in% want)                   { ln <- c(ln, paste0(rgbm[1, i], " ", rgbm[2, i], " ", rgbm[3, i])) }
        
        out[[i]] <- ln
        
      }
      
      out
      
    }
    
    lines_all <- lapply(pal_tmp, function(p) build_lines(unlist(p, use.names = TRUE)))
    
    n_lines  <- max(0L, vapply(lines_all, function(L) max(0L, vapply(L, length, integer(1))), integer(1)))
    all_str  <- unlist(lines_all)
    maxchars <- if (length(all_str)) max(nchar(all_str)) else 0L
    
    # Map positions (x: 0 to max_k, y: 0 to 1) to the current orientation: 
    to_xy <- function(x, y) { map_xy(x, y, rotate, flip, xlim = c(0, max_k), ylim = c(0, 1)) }
    
    plot(0, type = "n", xlim = if (swap) c(0, 1) else c(0, max_k), ylim = if (swap) c(0, max_k) else c(0, 1), asp = use_asp,
         xaxt = "n", yaxt = "n", xlab = "", ylab = "", bty = "n", main = "", ...)
    
    pin  <- par("pin"); cin <- par("cin")
    if (swap) { pin <- rev(pin) }  # (before flipping/rotating)
    in2x <- max_k / pin[1]        # x-units per inch
    in2y <- 1 / pin[2]            # y-units (fraction) per inch
    
    band_w_in <- pin[1] / max_k   # one color band's width, in inches
    ch_in <- cin[2] * cex_lab     # label character height, in inches
    lh_in <- ch_in * 1.30         # label line height
    
    # Widest label line (measured), in inches:
    maxw_in <- if (length(all_str)) max(graphics::strwidth(all_str, units = "inches", cex = cex_lab)) else 0
    
    # Rotate labels 45 degrees once the widest label no longer fits a band horizontally:
    # (but not for vertical bands, as their labels are placed beside the band):
    rot <- !swap && (n_lines > 0) && (maxw_in > band_w_in * .98)
    
    # Labels inside the band (label_pos = "center") need no label zone below:
    lab_center <- (label_pos == "center") && (n_lines > 0)
    
    # Height of the label zone (inches -> y-fraction), capped so bands stay visible:
    if (n_lines == 0 || lab_center) {
      
      lab_h <- 0
      
    } else if (swap) {  # labels beside vertical bands:
      
      if (n_lines * lh_in > band_w_in) {  # too many lines: show all label elements in 1 line
        
        lines_all <- lapply(lines_all, function(L) lapply(L, function(l) if (length(l) > 0) paste(l, collapse = ", ") else l))
        n_lines   <- 1L
        maxw_in   <- max(graphics::strwidth(unlist(lines_all), units = "inches", cex = cex_lab))
        
      }
      
      max_h <- .62 / n_pal
      fit   <- min(1, (max_h / in2y - .12) / maxw_in, band_w_in / (n_lines * ch_in * .90))
      
      if (fit < 1) {  # shrink labels to fit (to at least 50%):
        
        fit     <- max(fit, .50)
        cex_lab <- cex_lab * fit
        maxw_in <- maxw_in * fit
        
      }
      
      lab_h <- min((maxw_in + .12) * in2y, max_h)
      
    } else if (!rot) {
      
      lab_h <- min((n_lines * lh_in + .06) * in2y, .55 / n_pal)
      
    } else {
      
      lab_h <- min((maxw_in * .72 + (n_lines - 1) * lh_in + .06) * in2y, .62 / n_pal)
      
    } # if. 
    
    dir_lab <- map_dir(0, -1)  # direction of labels (originally below the band)
    
    for (j in seq_len(n_pal)) {
      
      cols    <- plot_swatch_cols(pal_tmp[[j]])
      k       <- length(cols)
      lines_j <- lines_all[[j]]
      gxx     <- gap / 2
      
      row_h     <- 1 / n_pal
      tick_len  <- if (show_grid) min(.06 * row_h, .03) else 0  # grid ticks below the band (labels move down)
      y_top     <- 1 - (j - 1) * row_h
      y_bot     <- 1 - j * row_h
      band_top  <- y_top - 0.02 * row_h
      band_bot  <- y_bot + lab_h + tick_len  # (room for the labels and grid ticks below the band)
      yc_band   <- (band_top + band_bot) / 2
      band_h    <- band_top - band_bot
      band_h_in <- band_h / in2y
      vg        <- (gap / 2) * band_h
      
      draw_grid_ticks(k, band_bot + vg, tick_len)
      
      lseq <- layer_seq(cols)
      
      for (pass in 1:2) {  # pass 1: marks (in 'layer' order); pass 2: labels (on top of all marks)
        
        for (i in (if (pass == 1) lseq else seq_len(k))) {
          
          if (sz(i) == 0) { next }  # 'size' = 0 hides this mark (and its label)
          
          p_i  <- to_xy(i - .50, yc_band)                     # center of this color position (as drawn)
          xc_i <- p_i$x + ax(i) * (if (swap) band_h else 1)   # shifted by 'adj_x'
          yc_i <- p_i$y + ay(i) * (if (swap) 1 else band_h)   # shifted by 'adj_y'
          
          sh_i <- if (!is.null(shape_vec)) shape_vec[[i]] else shape  # this color's shape (vector or scalar)
          
          if (pass != 1) {
            
            # (marks are only drawn in pass 1)
            
          } else if (shape_none || (is.character(sh_i) && sh_i %in% c("square", "rect"))) {
            
            rhw <- (0.5 - gxx) * sz(i)                                 # 'size' shrinks/grows about the band center
            rhh <- ((band_top - vg) - (band_bot + vg)) / 2 * sz(i)
            
            if (swap) { rhw_0 <- rhw;  rhw <- rhh;  rhh <- rhw_0 }  # (vertical band)
            
            draw_rect(xc_i, yc_i, rhw, rhh, i,
                      col = cols[i], border = bc(cols[i], i), lwd = lw(i), xpd = mark_xpd(i))
            
          } else if (identical(sh_i, "circle")) {
            
            r_in <- min(0.5 * band_w_in, .50 * band_h_in) * (1 - gap) * sz(i)
            rx <- r_in * (if (swap) in2y else in2x); ry <- r_in * (if (swap) in2x else in2y)
            a  <- seq(0, 2 * pi, length.out = 64)
            
            polygon(xc_i + rx * cos(a), yc_i + ry * sin(a), col = cols[i], border = bc(cols[i], i), lwd = lw(i), xpd = mark_xpd(i))
            
          } else if (is.numeric(sh_i)) {
            
            cexp <- pch_cex(min(band_w_in, band_h_in) * (1 - gap) * sz(i), sh_i)
            
            points(xc_i, yc_i, pch = sh_i, bg = cols[i],
                   col = bc(cols[i], i), cex = max(.30, cexp), lwd = lw(i), xpd = mark_xpd(i))
            
          }
          
          # Labels: inside the band (center, contrast) or below it (horizontal / 45-degree;
          # on a common baseline, i.e., only shifted by 'adj_x'), or beside a vertical band
          # (only shifted by 'adj_y'):
          if (pass == 2 && length(lines_j[[i]]) > 0) {
            
            lab <- paste(lines_j[[i]], collapse = "\n")
            
            p_l <- to_xy(i - .50, band_bot - .01 - tick_len)
            if (swap) { p_l$y <- p_l$y + ay(i) } else { p_l$x <- p_l$x + ax(i) }
            
            if (lab_center) {
              
              text(xc_i, yc_i, lab, adj = c(.50, .50), cex = cex_lab, col = col_luminance_contrast(cols[i]), xpd = mark_xpd(i))
              
            } else if (!rot) {
              
              text(p_l$x, p_l$y, lab, adj = adj_dir(dir_lab), cex = cex_lab, xpd = TRUE)
              
            } else {
              
              text(p_l$x, p_l$y, lab, srt = 45, adj = if (dir_lab[2] < 0) c(1, 1) else c(0, 0), cex = cex_lab, xpd = TRUE)
              
            }
            
          }
          
        }
        
      }  # (pass)
      
      # Palette name (at left): shown for comparisons, or when labels are requested:
      nm_j <- names(pal_tmp)[j]
      
      if ((multi || !labels_none) && !is.null(nm_j) && nm_j != "" && !(nm_j == "custom palette" && labels_none)) {
        
        p_nm <- to_xy(if (swap) -.08 * in2x else -.15, yc_band)
        draw_pal_name(p_nm$x, p_nm$y, nm_j)
        
      }
      
    }
    
  } else {  # ---- PIE / DONUT (concentric rings) ----
    
    R    <- 1
    hole <- if (layout == "donut") .35 else 0
    
    plot(0, type = "n", xlim = c(-R, R), ylim = c(-R, R), asp = 1,
         xaxt = "n", yaxt = "n", xlab = "", ylab = "", bty = "n", main = "", ...)
    
    # Angle: start at 12 o'clock, go clockwise => theta(t) = pi/2 - 2*pi*t
    # ('flip' reverses the direction, 'rotate' turns the start position counterclockwise):
    dir_t <- if (flip) -1 else 1
    ang   <- function(t) { pi / 2 - dir_t * 2 * pi * t + rotate * pi / 180 }
    
    if (shape_none) {  # ---- continuous sectors (pure pie / donut) ----
      
      # Radial bands: one ring per palette (outer -> inner):
      r_out <- R
      band  <- (R - hole) / n_pal
      
      for (j in seq_len(n_pal)) {
        
        cols <- plot_swatch_cols(pal_tmp[[j]])
        k    <- length(cols)
        r1   <- r_out - (j - 1) * band
        r0   <- r1 - band
        lab_list <- plot_swatch_labels(cols, labels)
        
        for (i in seq_len(k)) {
          
          a0 <- ang((i - 1) / k); a1 <- ang(i / k)
          gap_a <- gap * (a0 - a1)  # angular gap (a0 > a1 going clockwise)
          aa0 <- a0 - gap_a / 2; aa1 <- a1 + gap_a / 2
          out <- plot_swatch_arc(aa0, aa1, r1)
          
          if (r0 > 0) {
            
            inn <- plot_swatch_arc(aa1, aa0, r0)
            
            polygon(c(out$x, inn$x), c(out$y, inn$y), col = cols[i], border = bc(cols[i]), lwd = lwd)
            
          } else {
            
            polygon(c(0, out$x, 0), c(0, out$y, 0), col = cols[i], border = bc(cols[i]), lwd = lwd)
            
          }
          
          # Labels: on the ring (centered, contrast), or radially outside (single ring only):
          if (!is.null(lab_list[[i]])) {
            
            am <- (aa0 + aa1) / 2
            
            if (label_pos == "outside" && n_pal == 1) {
              
              rl <- r1 + .06
              text(rl * cos(am), rl * sin(am), paste(lab_list[[i]], collapse = "\n"),
                   cex = .65, xpd = TRUE, adj = if (cos(am) >= 0) 0 else 1)
              
            } else {
              
              rl <- (r0 + r1) / 2
              text(rl * cos(am), rl * sin(am), paste(lab_list[[i]], collapse = "\n"),
                   cex = .65, xpd = TRUE, col = col_luminance_contrast(cols[i]))
              
            }
            
          }
        }
      }
      
    } else {  # ---- discrete marks on ring(s) ----
      
      pin <- par("pin"); usr <- par("usr")
      sx  <- pin[1] / (usr[2] - usr[1]); sy <- pin[2] / (usr[4] - usr[3])
      
      draw_marks_on_ring <- function(cols, r, lab_list){
        
        k <- length(cols)
        
        # Marker radius: fit along ring circumference and within band:
        circ <- 2 * pi * r
        msz  <- min(circ / k, (R - hole) / max(1, n_pal)) * (1 - gap) / 2
        msz  <- max(msz, 0.01)
        msz_d <- msz * size_s  # drawn extent ('size' scales the mark, not the ring packing)
        a    <- seq(0, 2 * pi, length.out = 48)
        
        lseq <- layer_seq(cols)
        
        for (pass in 1:2) {  # pass 1: marks (in 'layer' order); pass 2: labels (on top of all marks)
          
          for (i in (if (pass == 1) lseq else seq_len(k))) {
            
            if (size_s == 0) { next }  # 'size' = 0 hides the marks (and their labels)
            
            t  <- (i - 0.5) / k
            dx <- ax(i) * 2 * msz; dy <- ay(i) * 2 * msz  # shift (by 'adj_x'/'adj_y', in default mark sizes)
            cx <- r * cos(ang(t)) + dx; cy <- r * sin(ang(t)) + dy
            
            if (pass != 1) {
              
              # (marks are only drawn in pass 1)
              
            } else if (is_pch) {
              
              cexp <- pch_cex(msz_d * 2 * min(sx, sy))
              
              points(cx, cy, pch = shape, bg = cols[i],
                     col = bc(cols[i]), cex = max(.30, cexp), lwd = lwd, xpd = mark_xpd(i))
              
            } else if (identical(shape, "square") || identical(shape, "rect")) {  # a square marker (rotated by 'angle'):
              
              draw_rect(cx, cy, msz_d, msz_d, i, col = cols[i], border = bc(cols[i]), lwd = lwd, xpd = mark_xpd(i))
              
            } else {  # a circle (default marker on a ring):
              
              polygon(cx + msz_d * cos(a), cy + msz_d * sin(a), col = cols[i], border = bc(cols[i]), lwd = lwd, xpd = mark_xpd(i))
              
            }
            
            # Labels: on the mark (centered, contrast), or radially outside (single ring only):
            if (pass == 2 && !is.null(lab_list[[i]])) {
              
              if (label_pos == "outside" && n_pal == 1) {
                
                rl <- r + msz_d + .05
                am <- ang(t)
                text(rl * cos(am) + dx, rl * sin(am) + dy, paste(lab_list[[i]], collapse = "\n"),
                     cex = .60, xpd = TRUE, adj = if (cos(am) >= 0) 0 else 1)
                
              } else {
                
                text(cx, cy, paste(lab_list[[i]], collapse = "\n"),
                     cex = .60, xpd = TRUE, col = col_luminance_contrast(cols[i]))
                
              }
              
            }
            
          } # for (i in (if (pass == 1)...
        }  # for (pass in). 
        
      } # draw_marks_on_ring().
      
      if (multi) {  # one ring per palette (concentric):
        
        band <- (R - hole) / n_pal
        
        draw_grid_rings(if (grid_pos == "center") R - (seq_len(n_pal) - .50) * band else R - (0:n_pal) * band)
        
        for (j in seq_len(n_pal)) {
          
          cols <- plot_swatch_cols(pal_tmp[[j]])
          r    <- R - (j - .50) * band
          
          draw_marks_on_ring(cols, r, plot_swatch_labels(cols, labels))
          
        }
        
      } else {  # single palette:
        
        cols <- plot_swatch_cols(pal_tmp[[1]])
        k    <- length(cols)
        
        if (layout == "donut") {  # a single ring:
          
          r <- (R + hole) / 2
          
          draw_grid_rings(if (grid_pos == "center") r else c(hole, R))
          
          draw_marks_on_ring(cols, r, plot_swatch_labels(cols, labels))
          
        } else {  # pie: pack into concentric rings (constant size, variable count):
          
          lab_list <- plot_swatch_labels(cols, labels)
          
          # Choose a constant marker size so that all colors fit the disc:
          # Approx: total area of marks ~ fills the disc of radius R.
          msz <- sqrt((R * R) / max(1, k)) * (1 - gap) / 1.60
          msz <- max(min(msz, R / 3), .02)
          msz_d <- msz * size_s  # drawn extent ('size' scales the mark, not the ring packing)
          a   <- seq(0, 2 * pi, length.out = 48)
          
          # Auto-fit a single label text size to the (constant) marker size; omit if too small:
          lab_cex <- NA
          
          if (!labels_none) {
            
            n_ll <- max(0L, vapply(lab_list, length, integer(1)))
            wmax <- 0
            
            for (i in seq_len(k)) {
              
              if (length(lab_list[[i]]) > 0) { wmax <- max(wmax, max(graphics::strwidth(lab_list[[i]], cex = 1))) }
            }
            
            if (wmax > 0 && n_ll > 0) {
              
              hmax    <- n_ll * graphics::strheight("Mg", cex = 1)
              cex_fit <- min((2 * msz_d * .80) / wmax, (2 * msz_d * .80) / hmax)
              lab_cex <- min(.70, cex_fit)
              
              if (lab_cex < .40) { lab_cex <- NA }  # too small -> omit
              
            }
          }
          
          if (show_grid) {  # ring radii of the packing loop (below):
            r_ctr <- numeric(0);  n_left <- k;  rr <- R - msz
            while (n_left > 0 && rr > 0) {
              r_ctr  <- c(r_ctr, rr)
              n_left <- n_left - min(max(1L, floor(2 * pi * rr / (2 * msz))), n_left)
              rr     <- rr - 2 * msz
            }
            draw_grid_rings(if (grid_pos == "center") r_ctr else unique(c(r_ctr + msz, r_ctr - msz)))
          }
          
          # Positions of the packed marks (on concentric rings, outer -> inner):
          pos_x <- rep(NA_real_, k)
          pos_y <- rep(NA_real_, k)
          
          idx <- 1
          r   <- R - msz
          
          while (idx <= k && r > 0) {
            
            circ     <- 2 * pi * r
            per_ring <- max(1L, floor(circ / (2 * msz)))
            take     <- min(per_ring, k - idx + 1)
            
            for (m in seq_len(take)) {
              
              t  <- (m - .50) / take
              pos_x[idx] <- r * cos(ang(t))
              pos_y[idx] <- r * sin(ang(t))
              idx <- idx + 1
              
            }
            
            r <- r - 2 * msz
            
          }
          
          drawn <- which(!is.na(pos_x))  # (the colors that fit into the disc)
          
          for (i in drawn) {  # shift marks (by 'adj_x'/'adj_y', in default mark sizes):
            
            pos_x[i] <- pos_x[i] + ax(i) * 2 * msz
            pos_y[i] <- pos_y[i] + ay(i) * 2 * msz
            
          }
          
          if (size_s > 0) {  # ('size' = 0 hides the marks and their labels)
            
            for (i in layer_seq(cols)[layer_seq(cols) %in% drawn]) {  # pass 1: marks (in 'layer' order)
              
              cx <- pos_x[i]; cy <- pos_y[i]; cl <- cols[i]
              
              if (is_pch) {
                
                cexp <- pch_cex(msz_d * 2 * min(sx, sy))
                points(cx, cy, pch = shape, bg = cl,
                       col = bc(cl), cex = max(.30, cexp), lwd = lwd, xpd = mark_xpd(i))
                
              } else if (identical(shape, "square") || identical(shape, "rect")) {  # a square marker (rotated by 'angle'):
                
                draw_rect(cx, cy, msz_d, msz_d, i, col = cl, border = bc(cl), lwd = lwd, xpd = mark_xpd(i))
                
              } else {  # a circle (default packed mark):
                
                polygon(cx + msz_d * cos(a), cy + msz_d * sin(a), col = cl, border = bc(cl), lwd = lwd, xpd = mark_xpd(i))
                
              }
              
            } # for.
            
            for (i in drawn) {  # pass 2: labels (on top of all marks)
              
              if (!is.na(lab_cex) && length(lab_list[[i]]) > 0) {
                
                text(pos_x[i], pos_y[i], paste(lab_list[[i]], collapse = "\n"),
                     cex = lab_cex, col = col_luminance_contrast(cols[i]), xpd = mark_xpd(i))
                
              }
              
            } # for.
            
          } # if (size_s > 0).
          
        }
      } # else (single palette).
      
    }
  }
  
  
  # 4. Titles and notes: ------
  
  if (has_main) { title(main = main, adj = 0, line = mar_t - 1.5, font.main = 1, cex.main = 1.2) }
  
  if (has_sub)  { title(sub = sub, adj = 0, line = 2.5 + add_b, font.sub = 1, cex.sub = 0.9) }
  
  if (has_note) {
    
    col_note <- if (par("col.sub") == "black") "grey50" else par("col.sub")
    
    mtext(mar_note, side = 1, line = 1 + add_b, adj = 1.0, cex = .90, col = col_note)
    
  }
  
  
  # 5. Output: Invisibly return the resolved palette(s) (without the internal 'ix0' attribute): ------
  
  out <- lapply(pal_tmp, function(p) { attr(p, "ix0") <- NULL; p })
  
  if (length(out) == 1) { out <- out[[1]] }  # a single palette: return a vector (as in seecol())
  
  invisible(out)
  
  
} # plot_swatch().


## Check: ------

# # Basics:
# plot_swatch(pal_unikn)
# plot_swatch(pal_seeblau, shape = "circle")
# plot_swatch(pal_unikn, shape = "none")            # seamless field
# plot_swatch(pal_unikn, layout = "line", labels = c("nr", "name"))
#
# # Pie / donut:
# plot_swatch(pal_unikn, layout = "pie")
# plot_swatch(pal_unikn, layout = "donut")
# plot_swatch(pal_seeblau, layout = "donut", shape = "circle")
# plot_swatch(pal_unikn, layout = "pie", shape = "circle")   # packed rings
#
# # Compare palettes:
# plot_swatch(list(pal_seeblau, pal_peach, pal_seegruen))              # -> lines
# plot_swatch(list(pal_seeblau, pal_peach, pal_seegruen), layout = "donut")  # concentric
#
# # Tile variants (random non-grey colors, Gerhard Richter / Josef Albers style):
# vivcol <- grep("gray|grey|black|white", colors(), value = TRUE, invert = TRUE)
# plot_swatch(sample(vivcol, 16), asp = 1)                    # 4x4 squares
# plot_swatch(sample(vivcol, 25), asp = 1, shape = "none")    # 5x5 seamless
# plot_swatch(sample(vivcol, 36), asp = 1, shape = "circle")  # 6x6 circles
# plot_swatch(sample(vivcol, 49), asp = 1)                    # 7x7 squares
#
# # Ordering:
# plot_swatch(pal_unikn, order = "lum")


## Done: ------

# - Return a vector of colors for a single palette, and a list for several palettes (as in seecol()). [2026-12-26]

# - Added 'adj_x' and 'adj_y' arguments for adjusting/nudging marks and their labels (in cell units): 
#   a scalar (all palettes), or a vector (one per color, recycled, for a single palette).
#   Shifted and rotated marks are no longer clipped to the plot region (but can extend into its margins). [2026-12-21]

# - Added an 'angle' argument for rotating "square"/"rect" shapes (in degrees, counterclockwise): 
#   a scalar (all layouts and palettes), or a vector (one per color, for a single palette);
#   other shapes are not rotated (with a message). [2026-12-18]

# - Added a 'layer' argument for the drawing order of marks (where they overlap): 
#   keywords "keep"/"rev"/"size", or a numeric rank per color (of the original palette);
#   labels are now drawn in a 2nd pass (on top of all marks).

# - Grid options (analog to those of seecol(), fitting each geometry): grid = TRUE draws grid lines
#   (layout "tile"), short tick marks below each band ("line"), or rings ("pie"/"donut" with marks;
#   none for shape = "none"); grid_position = "center" (default, as in seecol()) or "boundary";
#   col_grid sets their color. seecol(swatch = TRUE) passes 'grid' on only if set explicitly. [2026-12-14]

# - Scale pch symbols 21-25 to fill their cell (via the per-symbol 'k_pch'/'pch_cex()' sizing),
#   so that gap = 0 closes the gap between symbols (a true square 22 tiles; round/pointy shapes
#   fill their bounding box, with inherent corner gaps). Applied to all layouts. [2026-12-16]

# - Enable different shapes per color: 'shape' accepts a vector (one shape per color, recycled to
#   length(pal)), mixing keywords and pch symbols (e.g., c("circle", 22)); supported for a single
#   palette in the "tile" and "line" layouts (not "none" per color). [2026-12-16]

# - Enable per-shape border colors and widths: 'col_brd' and 'lwd_brd' accept a vector (one per color,
#   recycled to length(pal), with NA elements leaving a mark borderless);
#   the col_brd <-> lwd_brd interplay is resolved once; supported for a single palette in the "tile" and "line" layouts.
#   'col_grid' is left a scalar by design, as it colors a single reference grid (not one value per color). [2026-12-16]

# - Make the background-match border optional: 'mark_bg_match = TRUE' (default) borders a mark whose
#   fill matches 'col_bg' with a subtle 'col_grid' border (keeping it visible); FALSE leaves such a
#   mark borderless (blending in). Gated at the single 'bc()' chokepoint, so it covers all layouts. [2026-12-18]

# - Enable re-sizing of shapes: 'size' multiplies each mark's default size (1 = default, < 1 shrinks,
#   > 1 grows, 0 hides the mark and its label). A scalar applies to all layouts (in "pie"/"donut" it
#   scales the drawn mark only, not the ring packing); a vector (one per color, recycled) is supported
#   for a single palette in the "tile" and "line" layouts (as for 'shape'). pch marks keep their
#   minimum size; 0 skips the draw (bypassing that floor), leaving the position and grid unchanged. [2026-12-18]

# - Accept names of unikn palettes in 'pal' (e.g., "seeblau" or "pal_seeblau", also in vectors and lists),
#   via resolve_pal_names(). This also enables seecol("seeblau", swatch = TRUE). [2026-12-26]

# - Expose the line width of grid lines as 'lwd_grid' argument (default: .60, as before). [2026-12-27]

# - Enable changing the orientation of the entire layout: 'rotate' (by multiples of 90 degrees for "tile"/"line", 
#   by any angle for "pie"/"donut") and 'flip' (swap rows and columns, or reverse the direction of "pie"/"donut"). 
#   Positions are mapped before drawing (by map_xy(), see util_plot.R); texts and shapes stay upright. [2026-12-31]

# - Fix cut-off palette names in "tile" layouts with multiple palettes (by a wider left margin). [2026-12-31]


## ToDo: ------



# ToDo next: ----

# - none


# ToDo in future: ------

# - Consider a 'scale_x' option (as in seecol) to normalize line widths.


## eof. ------------------------------------------
