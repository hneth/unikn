## test-18-plot_swatch.R
## unikn | 2026 12 31
## ------------------


# Basic tests for plot_swatch() ----------


test_that("plot_swatch() returns the resolved palette(s) invisibly", {

  expect_invisible(plot_swatch(pal_unikn))

  out <- plot_swatch(pal_unikn)  # a single palette: a vector (as in seecol())
  expect_type(out, "character")
  expect_length(out, length(pal_unikn))
  expect_equal(unname(out), unname(seecol(pal_unikn)), ignore_attr = TRUE)

})


test_that("plot_swatch() returns NA for NA input", {

  expect_true(is.na(plot_swatch(NA)))

})


test_that("plot_swatch() runs for all layouts", {

  expect_no_error(plot_swatch(pal_unikn, layout = "tile"))
  expect_no_error(plot_swatch(pal_unikn, layout = "line"))
  expect_no_error(plot_swatch(pal_unikn, layout = "pie"))
  expect_no_error(plot_swatch(pal_unikn, layout = "donut"))
  expect_no_error(plot_swatch(pal_unikn, layout = "auto"))

})


test_that("plot_swatch() runs for all shapes (incl. none and pch)", {

  expect_no_error(plot_swatch(pal_unikn, shape = "square"))
  expect_no_error(plot_swatch(pal_unikn, shape = "rect"))
  expect_no_error(plot_swatch(pal_unikn, shape = "circle"))
  expect_no_error(plot_swatch(pal_unikn, shape = "none"))
  expect_no_error(plot_swatch(pal_unikn, shape = NA))
  expect_no_error(plot_swatch(pal_unikn, shape = 22))  # a pch symbol

})


test_that("plot_swatch() sizes pch symbols 21-25 across layouts (gap = 0 fill)", {

  # Exercise the per-symbol pch sizing (pch_cex) at every draw site (grid/line/donut/multiples):
  for (s in 21:25) {

    expect_no_error(plot_swatch(usecol(pal_unikn, n = 9), shape = s, gap = 0, asp = 1))  # grid tiles
    expect_no_error(plot_swatch(pal_unikn, shape = s, layout = "line"))                  # line
    expect_no_error(plot_swatch(pal_unikn, shape = s, layout = "donut"))                 # concentric
    expect_no_error(plot_swatch(list(pal_seeblau, pal_pinky), shape = s))                # multiples

  }

})


test_that("plot_swatch() accepts a vector 'shape' (one per color) in tile/line", {

  p <- usecol(pal_unikn, n = 8)

  # Mixed keywords and pch, recycled, in both supported layouts:
  expect_no_error(plot_swatch(p, shape = c("circle", "square"), asp = 1))     # grid, recycled
  expect_no_error(plot_swatch(p, shape = c(21, 22, 23, 24)))                  # grid, pch vector
  expect_no_error(plot_swatch(p, shape = c("circle", 22), layout = "line"))   # line, mixed types
  expect_no_error(plot_swatch(p, shape = rep("circle", 8)))                   # full-length vector

  # A non-divisor length recycles with a warning (partial final cycle):
  expect_warning(plot_swatch(p, shape = c("circle", "square", "circle")), "recycled")

  # Not supported: multiple palettes, non-tile/line layouts, or an invalid shape keyword:
  expect_error(plot_swatch(list(pal_seeblau, pal_pinky), shape = c("circle", "square")), "single color palette")
  expect_error(plot_swatch(p, shape = c("circle", 22), layout = "pie"), "'tile' and 'line'")
  expect_error(plot_swatch(p, shape = c("circle", "bogus")))

})


test_that("plot_swatch() runs for shape x layout combinations", {

  for (lay in c("tile", "line", "pie", "donut")) {
    for (shp in list("square", "circle", "none", 21)) {
      expect_no_error(plot_swatch(pal_unikn, layout = lay, shape = shp))
    }
  }

})


# Labels ----------


test_that("plot_swatch() handles label options", {

  expect_no_error(plot_swatch(pal_unikn, labels = "nr"))
  expect_no_error(plot_swatch(pal_unikn, labels = "name"))
  expect_no_error(plot_swatch(pal_unikn, labels = "hex"))
  expect_no_error(plot_swatch(pal_unikn, labels = "rgb"))
  expect_no_error(plot_swatch(pal_unikn, labels = c("nr", "name", "hex", "rgb")))
  expect_no_error(plot_swatch(pal_unikn, labels = NA))    # none
  expect_no_error(plot_swatch(pal_unikn, labels = "no"))  # none
  expect_no_error(plot_swatch(c("red", "green"), labels = c("A", "B")))  # custom

})


test_that("plot_swatch() places labels across layouts and sizes", {

  # Labels in each layout (single- and multi-line):
  for (lay in c("tile", "line", "pie", "donut")) {
    expect_no_error(plot_swatch(pal_unikn, layout = lay, labels = "name"))
    expect_no_error(plot_swatch(pal_unikn, layout = lay, labels = c("nr", "name", "hex")))
  }

  # Line labels: horizontal for few colors, rotated (45) once bands get thin:
  expect_no_error(plot_swatch(usecol(pal_unikn, n =  7), layout = "line", labels = c("name", "hex")))
  expect_no_error(plot_swatch(usecol(pal_unikn, n = 40), layout = "line", labels = "hex"))

  # Packed-pie labels (index fits even for many colors; names only when they fit):
  expect_no_error(plot_swatch(usecol(pal_unikn, n = 40), layout = "pie", labels = "nr"))
  expect_no_error(plot_swatch(usecol(pal_unikn, n = 40), layout = "pie", labels = "name"))

})


# Label placement (label_pos) ----------


test_that("plot_swatch() handles label_pos options across layouts", {

  for (lp in c("auto", "center", "below", "outside")) {

    expect_no_error(plot_swatch(pal_unikn, shape = "circle", labels = "name", label_pos = lp))
    expect_no_error(plot_swatch(pal_unikn, layout = "donut", labels = "name", label_pos = lp))

  }

  # Placement is honored for line and pie layouts, too:
  expect_no_error(plot_swatch(pal_unikn, layout = "line", labels = c("name", "hex"), label_pos = "center"))
  expect_no_error(plot_swatch(pal_unikn, layout = "pie",  labels = "name", label_pos = "outside"))

})


test_that("plot_swatch() normalizes label_pos synonyms", {

  for (lp in c("under", "bottom", "down", "b")) {       # -> "below"
    expect_no_error(plot_swatch(pal_unikn, shape = "circle", labels = "name", label_pos = lp))
  }

  for (lp in c("out", "radial")) {                       # -> "outside"
    expect_no_error(plot_swatch(pal_unikn, layout = "donut", labels = "name", label_pos = lp))
  }

  for (lp in c("centre", "mid", "in", "on")) {           # -> "center"
    expect_no_error(plot_swatch(pal_unikn, shape = "circle", labels = "name", label_pos = lp))
  }

  expect_no_error(plot_swatch(pal_unikn, labels = "name", label_pos = "whatever"))  # unknown -> "auto"

})


test_that("plot_swatch() labels concentric rings (multiple palettes)", {

  pals <- list(pal_seeblau, pal_bordeaux, pal_petrol)

  expect_no_error(plot_swatch(pals, layout = "donut", shape = "none",   labels = "name"))  # on-ring (continuous)
  expect_no_error(plot_swatch(pals, layout = "donut", shape = "circle", labels = "nr"))    # on-mark (concentric)
  expect_no_error(plot_swatch(pals, layout = "pie",   shape = "none",   labels = "hex"))

})


test_that("plot_swatch() builds line-layout label variants", {

  expect_no_error(plot_swatch(pal_unikn, layout = "line", labels = NA))                  # none
  expect_no_error(plot_swatch(pal_unikn, layout = "line", labels = "rgb"))               # rgb lines
  expect_no_error(plot_swatch(c("red", "blue"), layout = "line", labels = c("A", "B")))  # custom

})


test_that("plot_swatch() places outside labels and omits tiny ones", {

  expect_no_error(plot_swatch(pal_unikn, layout = "donut", shape = "none", labels = "name", label_pos = "outside"))
  expect_no_error(plot_swatch(usecol(pal_unikn, n = 60), layout = "pie", shape = "circle", labels = "name"))  # tiny marks

})


# Shapes on pie / donut rings ----------


test_that("plot_swatch() honors shape on pie and donut rings", {

  for (lay in c("pie", "donut")) {
    for (shp in list("square", "rect", "circle", 23)) {

      expect_no_error(plot_swatch(pal_unikn, layout = lay, shape = shp))

    }
  }

  # Concentric marks honor shape, too:
  expect_no_error(plot_swatch(list(pal_seeblau, pal_petrol), layout = "donut", shape = "square"))

})


# Ordering ----------


test_that("plot_swatch() handles order options", {

  expect_no_error(plot_swatch(pal_unikn, order = "keep"))
  expect_no_error(plot_swatch(pal_unikn, order = "rev"))
  expect_no_error(plot_swatch(pal_unikn, order = "shuffle", seed = 101))
  expect_no_error(plot_swatch(pal_unikn, order = "lum"))   # a sortpal() key
  expect_no_error(plot_swatch(pal_unikn, order = "hue"))

})


test_that("plot_swatch(order = 'rev') reverses the colors", {

  base <- unname(plot_swatch(pal_unikn, order = "keep"))
  revd <- unname(plot_swatch(pal_unikn, order = "rev"))

  expect_equal(revd, rev(base), ignore_attr = TRUE)

})


test_that("plot_swatch() accepts a custom numeric order index", {

  out <- plot_swatch(c("red", "green", "blue"), order = c(3, 1, 2))

  expect_equal(unname(out), c("blue", "red", "green"), ignore_attr = TRUE)

})


test_that("plot_swatch() 'nr' labels use the original (pre-sort) index", {

  n <- length(pal_unikn)

  # order = "rev": the first swatch's nr is the last original index, and vice versa:
  rev_lab <- plot_swatch_labels(plot_swatch_order(pal_unikn, order = "rev"), "nr")
  expect_equal(rev_lab[[1]], as.character(n))
  expect_equal(rev_lab[[n]], "1")

  # order = "lum": nr tracks each color's original position (matching sortpal()'s index):
  lum_lab <- plot_swatch_labels(plot_swatch_order(pal_unikn, order = "lum"), "nr")
  expect_equal(as.integer(unlist(lum_lab)), sortpal(pal_unikn, by = "lum", index = TRUE))

  # order = "keep": nr is just 1..n (unchanged):
  keep_lab <- plot_swatch_labels(plot_swatch_order(pal_unikn, order = "keep"), "nr")
  expect_equal(as.integer(unlist(keep_lab)), seq_len(n))

  # The returned palette carries no internal 'ix0' attribute:
  expect_null(attr(plot_swatch(pal_unikn, order = "lum"), "ix0"))

})


# Multiple palettes ----------


test_that("plot_swatch() handles multiple palettes (comparison)", {

  pals <- list(pal_seeblau, pal_peach, pal_seegruen)

  expect_no_error(plot_swatch(pals))                     # auto (line)
  expect_no_error(plot_swatch(pals, layout = "tile"))    # small multiples
  expect_no_error(plot_swatch(pals, layout = "line"))
  expect_no_error(plot_swatch(pals, layout = "pie"))     # concentric rings
  expect_no_error(plot_swatch(pals, layout = "donut"))   # concentric rings

  out <- plot_swatch(pals)  # several palettes: a list
  expect_type(out, "list")
  expect_length(out, 3)

})


# Edge cases ----------


test_that("plot_swatch() runs for single and few colors", {

  expect_no_error(plot_swatch("red"))
  expect_no_error(plot_swatch(c("red", "blue")))
  expect_no_error(plot_swatch(pal_unikn, n = 5))
  expect_no_error(plot_swatch(pal_unikn, n = 1))

})


test_that("plot_swatch() accepts title/sub/note and style args", {

  expect_no_error(plot_swatch(pal_unikn, main = "Title", sub = "Subtitle", mar_note = "Note"))
  expect_no_error(plot_swatch(pal_unikn, col_bg = "grey90", col_brd = "black", lwd_brd = 2))
  expect_no_error(plot_swatch(pal_unikn, asp = 1))
  expect_no_error(plot_swatch(pal_unikn, gap = 0.2))
  expect_no_error(plot_swatch(pal_unikn, ncol = 4))

})


test_that("plot_swatch() guards shapes whose fill color matches the background color", {

  # A shape whose fill color equals col_bg gets a subtle border (so it stays visible);
  # exercise the guard across shapes and layouts (pal_unikn contains 'white'):
  expect_no_error(plot_swatch(pal_unikn, col_bg = "white"))                        # white tile on white bg
  expect_no_error(plot_swatch(pal_unikn, col_bg = "white", shape = "circle"))      # circle variant
  expect_no_error(plot_swatch(c(Seeblau, Pinky), col_bg = Seeblau, shape = 21))    # filled pch, named match
  expect_no_error(plot_swatch(pal_unikn, col_bg = "white", layout = "line"))       # line layout

})


test_that("plot_swatch() respects mark_bg_match (the background-match border toggle)", {

  # mark_bg_match = FALSE leaves a bg-matching mark borderless (across shapes/layouts):
  expect_no_error(plot_swatch(pal_unikn, col_bg = "white", mark_bg_match = FALSE))
  expect_no_error(plot_swatch(pal_unikn, col_bg = "white", shape = "circle", mark_bg_match = FALSE))
  expect_no_error(plot_swatch(c(Seeblau, Pinky), col_bg = Seeblau, shape = 21, mark_bg_match = FALSE))
  expect_no_error(plot_swatch(pal_unikn, col_bg = "white", layout = "line", mark_bg_match = FALSE))

  # The toggle changes the rendered output (a border appears only when TRUE):
  f_on  <- tempfile(fileext = ".png")
  f_off <- tempfile(fileext = ".png")
  on.exit(unlink(c(f_on, f_off)), add = TRUE)

  png(f_on,  width = 120, height = 120);  plot_swatch("white", col_bg = "white", mark_bg_match = TRUE);  dev.off()
  png(f_off, width = 120, height = 120);  plot_swatch("white", col_bg = "white", mark_bg_match = FALSE); dev.off()

  expect_false(identical(readBin(f_on, "raw", file.info(f_on)$size),      # ON has a visible border
                         readBin(f_off, "raw", file.info(f_off)$size)))    # OFF is borderless (all white)

  # An explicit col_brd still wins (toggle only governs the fallback):
  expect_no_error(suppressMessages(plot_swatch(pal_unikn, col_bg = "white", col_brd = "red", mark_bg_match = FALSE)))

})


test_that("plot_swatch(asp = 1) draws regular (square-cell) tiles", {

  # Perfect-square counts tile as exact n x n lattices (square cells):
  for (k in c(16, 25, 36, 49)) {

    cols <- grDevices::colors()[seq_len(k)]

    expect_no_error(plot_swatch(cols, asp = 1))
    expect_no_error(plot_swatch(cols, asp = 1, shape = "circle"))
    expect_no_error(plot_swatch(cols, asp = 1, shape = "none"))

  }

})


test_that("plot_swatch() shows a title only when 'main' is provided", {

  expect_no_error(plot_swatch(pal_unikn))                     # no title by default
  expect_no_error(plot_swatch(pal_unikn, main = NULL))        # explicit NULL: no title
  expect_no_error(plot_swatch(pal_unikn, main = "My title"))  # explicit title

})


test_that("plot_swatch() accepts layout aliases and border defaults", {

  expect_no_error(plot_swatch(pal_unikn, layout = "ring"))    # alias of "donut"
  expect_message(plot_swatch(pal_unikn, col_brd = "black"), "lwd_brd = 1")  # border color, default line width

})


# Small-n info case ----------


test_that("plot_swatch() labels = 'all' expands to nr/name/hex/rgb", {

  ll <- plot_swatch_labels(c("red", "blue"), "all")

  expect_length(ll, 2)
  expect_length(ll[[1]], 4)  # nr + name + hex + rgb (4 lines)

  expect_no_error(plot_swatch(pal_unikn, labels = "all"))  # at any n
  expect_no_error(plot_swatch(pal_unikn, layout = "line", labels = "all"))

})


test_that("plot_swatch() shows full labels for a few colors (info case)", {

  expect_no_error(plot_swatch("gold"))               # a single color (valid R color)
  expect_no_error(plot_swatch(c("green3", "red3")))  # two colors
  expect_no_error(plot_swatch(pal_seeblau[1:3]))     # three colors
  expect_no_error(plot_swatch(c(Seeblau, Pinky, "deepskyblue", "deeppink")))  # four colors (k = 4 threshold)

  # Explicit labels / label_pos still override the info default:
  expect_no_error(plot_swatch(pal_seeblau[1:3], labels = "name"))
  expect_no_error(plot_swatch(pal_seeblau[1:3], labels = NA))
  expect_no_error(plot_swatch(pal_seeblau[1:3], label_pos = "center"))

})


# seecol() dispatch ----------


test_that("seecol(swatch = ...) dispatches to plot_swatch()", {

  expect_no_error(seecol(pal_unikn, swatch = TRUE))
  expect_no_error(seecol(pal_unikn, swatch = list(layout = "pie", shape = "none")))
  expect_no_error(seecol(list(pal_seeblau, pal_peach), swatch = TRUE))

  out <- seecol(pal_unikn, swatch = TRUE)
  expect_type(out, "character")

})


# Reference grids ----------

test_that("plot_swatch(grid = TRUE) runs for all layouts and grid positions", {

  pals <- list(pal_seeblau, pal_peach, pal_petrol)

  for (gp in c("center", "boundary")) {

    expect_no_error(plot_swatch(pal_unikn_pref, grid = TRUE, grid_position = gp))                 # tile
    expect_no_error(plot_swatch(pal_unikn_pref, asp = 1, grid = TRUE, grid_position = gp))        # tile (square)
    expect_no_error(plot_swatch(pals, layout = "tile", grid = TRUE, grid_position = gp))          # tile (bands)
    expect_no_error(plot_swatch(pals, grid = TRUE, grid_position = gp))                           # line (ticks)
    expect_no_error(plot_swatch(usecol(pal_seeblau, n = 25), layout = "line", grid = TRUE, grid_position = gp))  # every 5th
    expect_no_error(plot_swatch(pal_unikn, layout = "donut", grid = TRUE, grid_position = gp))    # rings
    expect_no_error(plot_swatch(pal_unikn, layout = "pie", grid = TRUE, grid_position = gp))      # packed rings
    expect_no_error(plot_swatch(pals, layout = "donut", shape = "circle", grid = TRUE, grid_position = gp))
    expect_no_error(plot_swatch(pal_unikn, layout = "pie", shape = "none", grid = TRUE, grid_position = gp))  # (no grid)

  }

  expect_no_error(plot_swatch(pal_unikn, grid = TRUE, grid_position = "b", col_grid = "red"))  # abbreviation + color

})


test_that("seecol(swatch = TRUE) passes grid on only if set explicitly", {

  expect_no_error(seecol(pal_unikn, swatch = TRUE))               # (no grid)
  expect_no_error(seecol(pal_unikn, swatch = TRUE, grid = TRUE))  # grid
  expect_no_error(seecol(pal_unikn, swatch = list(layout = "donut"), grid = TRUE))

})


test_that("plot_swatch() accepts 'tiles' for the tile layout, but no longer 'grid'", {

  expect_no_error(plot_swatch(pal_unikn, layout = "tiles"))
  expect_error(plot_swatch(pal_unikn, layout = "grid"))  # ('grid' denotes the reference grid)

})


# Targeted tests (for otherwise missed branches) ----------

test_that("plot_swatch() resolves keywords, palette names, and named lists", {

  x <- plot_swatch("grad")                                         # a keyword (several palettes)
  expect_type(x, "list")
  expect_gt(length(x), 1)

  y <- plot_swatch(list(pal_seeblau, pal_pinky), pal_names = c("blue", "pink"))
  expect_equal(names(y), c("blue", "pink"))

  z <- plot_swatch(list(warm = c("red", "gold"), c("blue", "green")))  # a named list (with an empty name)
  expect_equal(names(z)[1], "warm")

  w <- plot_swatch(pal_seeblau, pal_names = "mine")                 # a single palette
  expect_equal(names(w), names(pal_seeblau))  # (a vector with color names)

})


test_that("plot_swatch() handles order = NA and unknown order keywords", {

  expect_no_error(plot_swatch(pal_seeblau, order = NA))
  expect_no_error(suppressMessages(plot_swatch(pal_seeblau, order = "no_such_order")))  # (keeps order)

})


test_that("plot_swatch() accepts layout = 'circle' (as donut) and ncol/nrow for tiles", {

  expect_no_error(plot_swatch(pal_unikn, layout = "circle"))

  expect_no_error(plot_swatch(pal_unikn, asp = 1, ncol = 3))   # square tiles: given columns
  expect_no_error(plot_swatch(pal_unikn, asp = 1, nrow = 2))   # square tiles: given rows
  expect_no_error(plot_swatch(pal_unikn, ncol = 6))            # filled tiles: given columns
  expect_no_error(plot_swatch(pal_unikn, nrow = 2))            # filled tiles: given rows
  expect_no_error(plot_swatch(list(pal_seeblau, pal_pinky), layout = "tile", ncol = 2))  # bands
  expect_no_error(plot_swatch(c("red", "gold", "blue"), asp = 1))  # square tiles: few colors (info case)

})


test_that("plot_swatch() labels lines with numeric labels and unnamed colors", {

  pals <- list(c("red", "gold", "blue"), c("green", "purple", "orange"))  # (unnamed colors)

  expect_no_error(plot_swatch(pals, layout = "line", labels = 1:3))       # numeric (custom) labels
  expect_no_error(plot_swatch(pals, layout = "line", labels = "name"))    # names (fall back to HEX)

})


test_that("plot_swatch() uses the current col.sub for its margin note", {

  op <- par(col.sub = "red")
  on.exit(par(op))

  expect_no_error(plot_swatch(pal_seeblau, mar_note = "A note"))

})


test_that("plot_swatch() accepts a vector col_brd / lwd_brd (one border per color)", {

  p6 <- usecol(pal_unikn, n = 6)  # (vector lengths 2/3 divide evenly: no recycle warning)

  expect_no_error(plot_swatch(p6, layout = "tile", col_brd = c("black", "red", NA)))  # per-color colors (NA = borderless)
  expect_no_error(plot_swatch(p6, layout = "line", col_brd = c("black", "red", NA)))

  expect_no_error(suppressMessages(plot_swatch(p6, layout = "tile", lwd_brd = c(1, 3, 6))))  # widths only => grey border
  expect_no_error(suppressMessages(plot_swatch(p6, layout = "line", lwd_brd = c(1, 3, 6))))

  expect_no_error(suppressMessages(plot_swatch(p6, layout = "tile", col_brd = c("black", "white"), lwd_brd = c(2, 4))))  # both

})


test_that("plot_swatch() warns on a vector col_brd / lwd_brd that does not evenly divide the colors", {

  expect_warning(plot_swatch(pal_unikn, layout = "tile", col_brd = c("black", "red")), "does not evenly divide")  # 11 %% 2 != 0
  expect_warning(suppressMessages(plot_swatch(pal_unikn, layout = "line", lwd_brd = c(1, 2, 3))), "does not evenly divide")

})


test_that("plot_swatch() rejects a vector col_brd / lwd_brd outside single-palette tile/line", {

  expect_error(plot_swatch(pal_unikn, layout = "pie", col_brd = c("black", "red")))          # not tile/line
  expect_error(plot_swatch(pal_unikn, layout = "donut", col_brd = c("black", "red")))
  expect_error(plot_swatch(list(pal_seeblau, pal_pinky), col_brd = c("black", "red")))        # multiple palettes
  expect_error(suppressMessages(plot_swatch(list(pal_seeblau, pal_pinky), lwd_brd = c(1, 2))))

})


test_that("plot_swatch() accepts a scalar size factor in all layouts", {

  for (lay in c("tile", "line", "pie", "donut")) {

    expect_no_error(plot_swatch(pal_unikn, layout = lay, shape = "circle", size = .60))  # shrink
    expect_no_error(plot_swatch(pal_unikn, layout = lay, shape = "circle", size = 1.3))   # grow

  }

  expect_no_error(plot_swatch(pal_unikn, layout = "tile", shape = 21, size = .50))  # pch
  expect_no_error(plot_swatch(pal_unikn, layout = "tile", shape = "none", size = .70))  # continuous tiles shrink

  # size = 1 renders identically to omitting it (no change by default):
  f_omit <- tempfile(fileext = ".png");  f_one <- tempfile(fileext = ".png")
  on.exit(unlink(c(f_omit, f_one)), add = TRUE)

  png(f_omit, 200, 120);  plot_swatch(pal_unikn, layout = "tile", shape = "circle");            dev.off()
  png(f_one,  200, 120);  plot_swatch(pal_unikn, layout = "tile", shape = "circle", size = 1);  dev.off()

  expect_identical(readBin(f_omit, "raw", file.info(f_omit)$size),
                   readBin(f_one,  "raw", file.info(f_one)$size))

})


test_that("plot_swatch() accepts a vector size (one factor per color) in tile/line", {

  p6 <- usecol(pal_unikn, n = 6)  # (vector lengths 2/3 divide evenly: no recycle warning)

  expect_no_error(plot_swatch(p6, layout = "tile", shape = "circle", size = c(.40, .70, 1)))
  expect_no_error(plot_swatch(p6, layout = "line", size = c(.50, 1)))

  expect_warning(plot_swatch(pal_unikn, layout = "tile", shape = "circle", size = c(.50, 1)),  # 11 %% 2 != 0
                 "does not evenly divide")

})


test_that("plot_swatch() rejects an invalid or out-of-scope size", {

  expect_error(plot_swatch(pal_unikn, size = -1))     # negative
  expect_error(plot_swatch(pal_unikn, size = NA))
  expect_error(plot_swatch(pal_unikn, size = "big"))  # non-numeric

  expect_error(plot_swatch(pal_unikn, layout = "pie", size = c(.5, 1)))           # vector outside tile/line
  expect_error(plot_swatch(list(pal_seeblau, pal_pinky), size = c(.5, 1)))         # vector + multiple palettes

})


test_that("plot_swatch() hides a mark when its size is 0 (skip-draw)", {

  sv <- rep(1, length(pal_unikn)); sv[c(2, 5)] <- 0  # hide a few colors

  expect_no_error(plot_swatch(pal_unikn, layout = "tile", shape = "circle", size = sv, grid = TRUE))
  expect_no_error(plot_swatch(pal_unikn, layout = "tile", shape = 21, size = sv))  # pch: truly gone (past the cex floor)
  expect_no_error(plot_swatch(pal_unikn, layout = "line", size = sv, grid = TRUE))

  # A scalar 0 hides all marks, in every layout (position/grid unchanged):
  for (lay in c("tile", "line", "pie", "donut")) {

    expect_no_error(plot_swatch(pal_unikn, layout = lay, shape = "circle", size = 0))

  }

  # Hiding changes the render (fewer marks than the all-visible case):
  f_hide <- tempfile(fileext = ".png");  f_show <- tempfile(fileext = ".png")
  on.exit(unlink(c(f_hide, f_show)), add = TRUE)

  png(f_hide, 200, 120);  plot_swatch(pal_unikn, layout = "tile", shape = "circle", size = sv);  dev.off()
  png(f_show, 200, 120);  plot_swatch(pal_unikn, layout = "tile", shape = "circle");             dev.off()

  expect_false(identical(readBin(f_hide, "raw", file.info(f_hide)$size),
                         readBin(f_show, "raw", file.info(f_show)$size)))

})



test_that("plot_swatch() supports a 'layer' (drawing order) by keyword or rank", {

  pdf(NULL)
  on.exit(dev.off(), add = TRUE)

  p <- pal_unikn_pref

  # Keywords (in all layouts, single and multiple palettes):
  for (ly in c("tile", "line", "donut", "pie")) {
    for (kw in c("keep", "rev", "size")) {
      expect_no_error(plot_swatch(p, layout = ly, size = 1.5, labels = "nr", layer = kw))
    }
  }
  expect_no_error(plot_swatch(list(pal_seeblau, pal_pinky), layer = "rev"))
  expect_no_error(plot_swatch(p, layer = "reverse"))    # synonym
  expect_no_error(plot_swatch(p, layer = NA))           # NA => "keep"

  # Numeric ranks (per color of the original palette, also with re-ordered colors):
  expect_no_error(plot_swatch(p, size = 1.5, layer = 9:1))
  expect_no_error(plot_swatch(p, size = 1.5, layer = 9:1, order = "hue", labels = "nr"))
  expect_no_error(plot_swatch(p, layout = "donut", shape = "circle", size = 1.5, layer = c(1, 9, 2, 8, 3, 7, 4, 6, 5)))
  expect_warning(plot_swatch(p, layer = 1:4), "does not evenly divide")

  # Invalid inputs:
  expect_error(plot_swatch(p, layer = "random"))
  expect_error(plot_swatch(p, layer = c(1, NA)), "finite")
  expect_error(plot_swatch(list(pal_seeblau, pal_pinky), layer = 1:5), "single color palette")
  expect_error(plot_swatch(p, layer = TRUE), "keyword")

})



test_that("plot_swatch() rotates square/rect shapes by 'angle' (with a message for other shapes)", {

  pdf(NULL)
  on.exit(dev.off(), add = TRUE)

  p <- pal_unikn_pref  # 9 colors

  # Scalar and vector angles (in all layouts):
  for (ly in c("tile", "line", "donut", "pie")) {
    expect_silent(plot_swatch(p, layout = ly, angle = 45))
    expect_silent(plot_swatch(p, layout = ly, shape = "rect", angle = seq(0, 80, by = 10), layer = "rev"))
    expect_silent(plot_swatch(list(pal_seeblau, pal_pinky), layout = ly, angle = -30))
    expect_message(plot_swatch(p, layout = ly, shape = "circle", angle = 45), "only rotates")
    expect_message(plot_swatch(p, layout = ly, shape = 22, angle = 45), "only rotates")
    expect_message(plot_swatch(p, layout = ly, shape = "none", angle = 45), "only rotates")
  }

  # No message without a rotation (or if only square/rect shapes of a shape vector are rotated):
  expect_silent(plot_swatch(p, shape = "circle", angle = 0))
  expect_silent(plot_swatch(p, shape = "circle", angle = 360))
  expect_silent(plot_swatch(p, angle = NA))
  expect_silent(plot_swatch(p, shape = c("square", "circle", "rect"), angle = c(45, 0, 45)))
  expect_message(plot_swatch(p, shape = c("square", "circle", "rect"), angle = 45), "only rotates")

  # Invalid inputs:
  expect_warning(plot_swatch(p, angle = c(0, 45)), "does not evenly divide")
  expect_error(plot_swatch(p, angle = "45"), "finite number")
  expect_error(plot_swatch(p, angle = c(45, NA)), "finite number")
  expect_error(plot_swatch(list(pal_seeblau, pal_pinky), angle = 1:5), "single color palette")

})


test_that("plot_swatch() keeps the side lengths and right angles of rotated squares", {

  # Record the polygons drawn (on a device and plot with unequal x- and y-scales):
  pdf(NULL, width = 9, height = 4)
  on.exit(dev.off(), add = TRUE)

  xy <- list()
  local_mocked_bindings(polygon = function(x, y, ...) { 
    xy[[length(xy) + 1]] <<- cbind(x = grconvertX(x, "user", "inches"), y = grconvertY(y, "user", "inches")) 
  })

  plot_swatch(pal_unikn_pref, layout = "tile", angle = 30)
  expect_length(xy, 9)

  m  <- xy[[1]]
  e1 <- m[2, ] - m[1, ]  # bottom edge
  e2 <- m[3, ] - m[2, ]  # right edge
  expect_equal(sum(e1 * e2), 0, tolerance = 1e-6)                             # right angle
  expect_equal(unname(atan2(e1[2], e1[1])) * 180 / pi, 30, tolerance = 1e-6)  # 30 degrees (counterclockwise)

})



test_that("plot_swatch() compares marks to the current background (if col_bg is NULL)", {

  pdf(NULL)
  on.exit(dev.off(), add = TRUE)

  # Record the border color of each mark (borderless marks use their fill color):
  brd <- NULL
  local_mocked_bindings(rect = function(..., border = NULL) { brd <<- c(brd, border) })

  get_brd <- function(...) { 
    brd <<- NULL
    plot_swatch(c("white", "black"), layout = "tile", col_grid = "red", ...)
    unname(brd)
  }

  par(bg = "transparent")  # treated as white:
  expect_equal(get_brd(), c("red", "black"))

  par(bg = "white")
  expect_equal(get_brd(), c("red", "black"))

  par(bg = "black")        # current background:
  expect_equal(get_brd(), c("white", "red"))
  expect_equal(get_brd(mark_bg_match = FALSE), c("white", "black"))

  expect_equal(get_brd(col_bg = "white"), c("red", "black"))  # col_bg takes precedence

})



test_that("plot_swatch() adjusts positions by 'adj_x' and 'adj_y' (scalar or vector)", {

  pdf(NULL)
  on.exit(dev.off(), add = TRUE)

  p <- pal_unikn_pref  # 9 colors

  # All layouts and shapes (scalar and recycled vectors):
  for (ly in c("tile", "line", "donut", "pie")) {
    for (sh in list("square", "circle", 22)) {
      expect_silent(plot_swatch(p, layout = ly, shape = sh, labels = "nr", adj_x = .2, adj_y = c(-.1, 0, .1)))
    }
    expect_silent(plot_swatch(list(pal_seeblau, pal_pinky), layout = ly, adj_x = .2, adj_y = -.2))
    expect_message(plot_swatch(p, layout = ly, shape = "none", adj_x = .2), "ignored")
  }
  expect_silent(plot_swatch(p, adj_x = NA, adj_y = NULL))

  # Invalid inputs:
  expect_warning(plot_swatch(p, adj_x = c(0, .5)), "'adj_x'.*does not evenly divide")
  expect_error(plot_swatch(p, adj_x = ".5"), "'adj_x'.*finite number")
  expect_error(plot_swatch(p, adj_y = c(.5, NA)), "'adj_y'.*finite number")
  expect_error(plot_swatch(list(pal_seeblau, pal_pinky), adj_y = 1:5), "single color palette")

})


test_that("plot_swatch() shifts marks by cell units and draws them into the margins", {

  pdf(NULL)
  on.exit(dev.off(), add = TRUE)

  # Record the center and clipping of each mark:
  ctr <- NULL
  local_mocked_bindings(rect = function(xleft, ybottom, xright, ytop, ..., xpd = NA) {
    ctr <<- rbind(ctr, c(x = (xleft + xright) / 2, y = (ybottom + ytop) / 2, xpd = xpd))
  })

  get_ctr <- function(...) {
    ctr <<- NULL
    plot_swatch(pal_unikn_pref, ...)
    ctr
  }

  # Tiles (3 x 3 cells):
  c_0 <- get_ctr(ncol = 3, asp = 1)
  c_1 <- get_ctr(ncol = 3, asp = 1, adj_x = c(0, .5, 1), adj_y = -.5)
  cw  <- c_0[2, "x"] - c_0[1, "x"]  # cell width
  ch  <- c_0[1, "y"] - c_0[4, "y"]  # cell height

  expect_equal(c_1[, "x"] - c_0[, "x"], rep(c(0, .5, 1), 3) * unname(cw))
  expect_equal(c_1[, "y"] - c_0[, "y"], rep(-.5, 9) * unname(ch))

  expect_true(all(c_0[, "xpd"] == 0))  # default: clipped to plot region
  expect_true(all(c_1[, "xpd"] == 1))  # shifted: drawn into margins

  # Line (x-unit: 1 color position):
  l_0 <- get_ctr(layout = "line")
  l_1 <- get_ctr(layout = "line", adj_x = .25)
  expect_equal(l_1[, "x"] - l_0[, "x"], rep(.25, 9))
  expect_equal(l_1[, "y"], l_0[, "y"])

})


test_that("plot_swatch() accepts the names of palettes", {

  pdf(NULL)
  on.exit(dev.off(), add = TRUE)

  p_1 <- plot_swatch(pal_seeblau)
  p_2 <- plot_swatch(list(pal_seeblau, pal_peach))

  # A single name (with or without "pal_", or as a variable):
  v <- "seeblau"
  expect_equal(plot_swatch("seeblau"), p_1)
  expect_equal(plot_swatch("pal_seeblau"), p_1)
  expect_equal(plot_swatch(v), p_1)
  expect_equal(plot_swatch("seeblau", n = 3), plot_swatch(pal_seeblau, n = 3))
  expect_equal(seecol("seeblau", swatch = TRUE), p_1)

  # Vectors yield 1 palette, lists yield several palettes:
  expect_length(plot_swatch(c("seeblau", "red")), 6)
  expect_length(plot_swatch(c("seeblau", "peach")), 10)
  expect_equal(plot_swatch(list("seeblau", "peach")), p_2)
  expect_equal(plot_swatch(list("seeblau", pal_peach)), p_2)

  # Unknown names are still reported (with their positions):
  expect_error(plot_swatch("seeblua"), "1 invalid color: \"seeblua\"")
  expect_error(plot_swatch(c("red", "foo")), "at position 2")
  expect_error(plot_swatch(c("red", NA)), "1 missing value")

})


test_that("plot_swatch() sets the line width of grid lines (lwd_grid)", {

  pdf(NULL)
  on.exit(dev.off(), add = TRUE)

  # Record the line widths of grid lines (drawn in col_grid):
  lwds <- NULL
  rec  <- function(..., col = NA, lwd = NA) { if (identical(col, "red")) { lwds <<- c(lwds, lwd) } }
  local_mocked_bindings(segments = rec, lines = rec)

  get_lwd <- function(..., fun = plot_swatch) {
    lwds <<- NULL
    fun(pal_unikn_pref, ...)
    unique(lwds)
  }

  # Default and custom values (by layout):
  expect_equal(get_lwd(grid = TRUE, col_grid = "red"), .60)

  for (lay in c("tile", "line", "pie", "donut")) {
    expect_equal(get_lwd(grid = TRUE, col_grid = "red", layout = lay, shape = "circle", lwd_grid = 2), 2)
  }

  expect_null(get_lwd(grid = FALSE, col_grid = "red", lwd_grid = 2))  # no grid

  # Passed on by seecol():
  expect_equal(get_lwd(fun = seecol, grid = TRUE, swatch = list(col_grid = "red", lwd_grid = 2)), 2)

})


test_that("plot_swatch() rotates and flips layouts", {

  pdf(NULL, width = 7, height = 7)
  on.exit(dev.off(), add = TRUE)

  # Record the centers of marks (drawn as rectangles or polygons):
  ctr <- NULL
  add <- function(x, y) { ctr <<- rbind(ctr, c(x = mean(range(x)), y = mean(range(y)))) }
  local_mocked_bindings(rect = function(xleft, ybottom, xright, ytop, ...) { add(c(xleft, xright), c(ybottom, ytop)) },
                        polygon = function(x, y, ...) { add(x, y) })

  get_ctr <- function(...) { ctr <<- NULL; plot_swatch(...); ctr }
  p_6 <- pal_unikn_pref[1:6]

  # Tiles (2 rows x 3 columns, in the order of colors):
  tile <- function(...) { get_ctr(p_6, ncol = 3, asp = 1, ...) }

  expect_equal(tile()[, "x"], rep(c(.5, 1.5, 2.5), 2))
  expect_equal(tile()[, "y"], rep(c(1.5, .5), each = 3))

  expect_equal(tile(flip = TRUE)[, "x"], rep(c(.5, 1.5), each = 3))  # filled by column
  expect_equal(tile(flip = TRUE)[, "y"], rep(c(2.5, 1.5, .5), 2))
  expect_equal(tile(rotate = 90)[, "y"], rep(c(.5, 1.5, 2.5), 2))    # from bottom to top
  expect_equal(tile(rotate = -90)[, "x"], rep(c(1.5, .5), each = 3))
  expect_equal(tile(rotate = 180), tile()[6:1, ])
  expect_equal(tile(rotate = 270), tile(rotate = -90))
  expect_equal(tile(rotate = NA), tile())

  # Shifts refer to the plot as shown:
  expect_equal(tile(rotate = 90, adj_x = .2)[, "x"], tile(rotate = 90)[, "x"] + .2)

  # Lines (palettes as columns, with colors from top to bottom):
  l_2 <- get_ctr(list(pal_seeblau, pal_pinky), flip = TRUE)
  expect_equal(l_2[, "y"], rep(4.5:.5, 2))
  expect_lt(l_2[1, "x"], l_2[6, "x"])
  expect_equal(get_ctr(p_6, layout = "line", rotate = 90)[, "y"], 1:6 - .5)

  l_y <- function(...) { get_ctr(p_6, layout = "line", shape = "circle", flip = TRUE, ...)[, "y"] }
  expect_equal(l_y(adj_y = .5) - l_y(), rep(.5, 6), tolerance = .001)

  # Donut (any angle, or reversed direction):
  ang <- function(...) {
    xy <- get_ctr(p_6, layout = "donut", shape = "square", ...)
    atan2(xy[, "y"], xy[, "x"]) * 180 / pi
  }
  expect_equal((ang(rotate = 25) - ang()) %% 360, rep(25, 6))
  expect_equal(round(ang(flip = TRUE)) %% 360, round(ang()[6:1]) %% 360)

  # Names, labels, and grids (also via seecol()):
  expect_no_error(seecol("grad", swatch = list(flip = TRUE)))                       # rotated names (on top)
  expect_no_error(plot_swatch("grad", rotate = 90, sub = "Sub", mar_note = "Note")) # rotated names (on bottom)
  expect_no_error(plot_swatch(hcl.colors(40), layout = "line", flip = TRUE, labels = "all", grid = TRUE))
  expect_no_error(plot_swatch(list(pal_seeblau, pal_pinky), layout = "tile", rotate = 180, grid = TRUE))

  # Invalid values:
  expect_error(tile(rotate = 45), "multiple of 90")
  expect_error(tile(rotate = "a"), "finite number")
  expect_error(tile(rotate = c(0, 90)), "finite number")

})


test_that("plot_swatch() leaves room for palette names in tile layouts", {

  pdf(NULL, width = 7, height = 7)
  on.exit(dev.off(), add = TRUE)

  # Record the left and right edges of palette names (in inches, relative to the figure):
  x_nm <- NULL
  local_mocked_bindings(text = function(x, y, labels, ..., adj = .5, cex = 1) {
    if (any(grepl("^pal_", labels))) {
      wd   <- strwidth(labels, units = "inches", cex = cex)
      x_in <- grconvertX(x, from = "user", to = "inches") - adj[1] * wd
      x_nm <<- rbind(x_nm, c(x_in, x_in + wd))
    }
  })

  for (rot in c(0, 90, 180, 270)) {
    x_nm <- NULL
    plot_swatch(list(pal_karpfenblau, pal_seegruen), layout = "tile", rotate = rot)
    expect_equal(nrow(x_nm), 2)
    expect_true(all(x_nm > 0 & x_nm < 7))
  }

})


## eof. ------------------------------------------
