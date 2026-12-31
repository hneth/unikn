## test-03-util_plot.R
## unikn | 2026 12 31
## ------------------


# Tests for the plotting utilities of util_plot.R ----------
# (plot_axes, plot_exists, plot_col, plot_grid, plot_mar, layout_y)


# A. plot_axes() ----------

test_that("plot_axes() returns FALSE only for col_par = NA", {

  expect_false(plot_axes(NA))
  expect_true(plot_axes("grey"))
  expect_true(plot_axes(NULL))

})



# B. plot_exists() ----------

test_that("plot_exists() detects an open graphics device", {

  expect_true(plot_exists())   # the test setup opens a device

})


# C. Side-effect helpers run without error ----------

test_that("plot_col() / plot_grid() / plot_mar() run without error", {

  expect_no_error(plot_col(c("red", "blue", "gold")))
  expect_no_error(plot_grid())
  expect_no_error(plot_mar())

})


# D. layout_y() ----------

test_that("layout_y() returns one position per height", {

  expect_message(y <- layout_y(y_top = 1, y_bot = 0, height_seq = c(1, 1, 1), layout_type = "even"),
                 "Minimum y of layout")

  expect_length(y, 3)
  expect_type(y, "double")

})


# resolve_brd() ----------

test_that("resolve_brd() resolves the interplay of col_brd and lwd_brd (with messages)", {

  expect_equal(resolve_brd(), list(col_brd = NULL, lwd_brd = NULL))
  expect_equal(resolve_brd("black", 2), list(col_brd = "black", lwd_brd = 2))

  expect_message(x <- resolve_brd(col_brd = "black"), "lwd_brd = 1")
  expect_equal(x$lwd_brd, 1)

  expect_message(x <- resolve_brd(lwd_brd = 2), "col_brd = 'white'")
  expect_equal(x$col_brd, "white")

  expect_message(x <- resolve_brd(lwd_brd = 2, col_default = NULL), "automatic")
  expect_null(x$col_brd)

  expect_message(x <- resolve_brd(lwd_brd = 0), "lwd_brd <= 0")
  expect_null(x$lwd_brd)
  expect_message(resolve_brd(lwd_brd = "x"), "Invalid lwd_brd")
  expect_message(resolve_brd(lwd_brd = NA), "Invalid lwd_brd")

})


test_that("seecol(), plot_swatch(), and plot_cube() handle col_brd and lwd_brd consistently", {

  for (f in list(seecol, plot_swatch, plot_cube)) {
    expect_message(f(pal_seeblau, col_brd = "black"), "lwd_brd = 1")
    expect_message(f(pal_seeblau, lwd_brd = 0), "lwd_brd <= 0")
    expect_no_message(f(pal_seeblau, col_brd = "black", lwd_brd = 2))
  }

  expect_message(seecol(pal_seeblau, lwd_brd = 2), "col_brd = 'white'")
  expect_message(plot_swatch(pal_seeblau, lwd_brd = 2), "col_brd = 'grey50'")
  expect_message(plot_cube(pal_seeblau, lwd_brd = 2), "automatic")

  # The cube and swatch views of seecol() behave as plot_cube() and plot_swatch():
  expect_message(seecol(pal_seeblau, cube = TRUE, lwd_brd = 2), "automatic")
  expect_message(seecol(pal_seeblau, swatch = TRUE, lwd_brd = 2), "col_brd = 'grey50'")

})


# Targeted tests (for otherwise missed branches) ----------

test_that("plot_col() spaces shapes by distance (for even numbers of colors)", {

  expect_no_error(plot_col(c("red", "gold", "blue", "green"), distance = .20))         # even
  expect_no_error(plot_col(c("red", "gold", "blue"), distance = .20, shape = "circle"))  # odd

})


test_that("plot_exists(), plot_col(), and plot_grid() handle a missing graphics device", {

  grDevices::graphics.off()                       # close all devices (incl. the one of setup.R)
  on.exit(grDevices::pdf(tempfile()), add = TRUE)  # re-open a device for later tests

  expect_false(plot_exists())
  expect_error(plot_col(c("red", "blue"), plot.new = FALSE), "No graphic device")
  expect_message(plot_grid(), "No existing plot")

  grDevices::pdf(NULL)  # (a device again)
  plot.new()
  expect_true(plot_exists())
  grDevices::dev.off()

})


test_that("plot_grid() handles plots whose axes start at 0", {

  plot(0:1, 0:1, type = "n", xaxs = "i", yaxs = "i")  # usr = c(0, 1, 0, 1)
  expect_no_error(plot_grid())

})


test_that("layout_y() handles flush, numeric, and unknown layout types", {

  h <- rep(.10, 4)

  expect_length(layout_y(1, 0, h, layout_type = "flush"), 4)        # flush (distance 0)
  expect_length(layout_y(1, 0, h, layout_type = .05), 4)            # 1 numeric distance (recycled)
  expect_length(layout_y(1, 0, h, layout_type = c(.05, .10)), 4)    # several distances (recycled)
  expect_warning(y <- layout_y(1, 0, h, layout_type = "wavy"), "Unknown layout_type")
  expect_length(y, 4)

})



test_that("plot_panels_set() and plot_panels_reset() combine several plot_swatch() calls", {

  pdf(NULL)
  on.exit(dev.off(), add = TRUE)

  op0 <- par(c("mfrow", "oma"))

  plot_panels_set(1, 2, main = "Main title", sub = "Subtitle")
  expect_equal(par("mfrow"), c(1, 2))
  expect_true(par("oma")[1] > 0 && par("oma")[3] > 0)  # room for sub (bottom) and main (top)

  plot_swatch(pal_unikn_pref)
  expect_equal(par("mfg")[1:2], c(1, 1))
  plot_swatch(pal_seeblau)
  expect_equal(par("mfg")[1:2], c(1, 2))   # 2nd panel (on the same page)

  plot_panels_reset()
  expect_equal(par(c("mfrow", "oma")), op0)  # original settings restored

  expect_message(plot_panels_reset(), "No panels set")  # nothing (left) to reset

})


test_that("plot_panels_set() sets a background color that plot_panels_reset() restores", {

  pdf(NULL)
  on.exit(dev.off(), add = TRUE)

  par(bg = "white")

  plot_panels_set(1, 2, col_bg = Seeblau)  # a named color
  expect_equal(par("bg"), unname(unlist(Seeblau)))

  plot_swatch(pal_unikn_pref)
  plot_swatch(pal_unikn_pref, layout = "donut")
  expect_equal(par("bg"), unname(unlist(Seeblau)))  # kept across panels
  expect_equal(par("mfg")[1:2], c(1, 2))

  plot_panels_reset()
  expect_equal(par("bg"), "white")

  plot_panels_set(1, 2)  # default: keep current background
  expect_equal(par("bg"), "white")
  plot_panels_reset()

})


test_that("plot_panels_set() works for a single (1x1) panel by default", {

  pdf(NULL)
  on.exit(dev.off(), add = TRUE)

  plot_panels_set()  # no args: default is a single panel
  expect_equal(par("mfrow"), c(1, 1))

  plot_swatch(pal_unikn_pref)
  expect_equal(par("mfg")[1:2], c(1, 1))

  plot_panels_reset()

})


test_that("plot_panels_set() adds extra outer lines via 'oma_add'", {

  pdf(NULL)
  on.exit(dev.off(), add = TRUE)

  # (a) A scalar 'oma_add' adds to all four sides (here: no titles, so base oma is 0):
  plot_panels_set(1, 1, oma_add = 2)
  expect_equal(par("oma"), c(2, 2, 2, 2))
  suppressMessages(plot_panels_reset())  # no plot drawn here: silence the "without a plot" message

  # (b) A vector 'oma_add' adds per side, as c(bottom, left, top, right):
  plot_panels_set(1, 1, oma_add = c(1, 2, 3, 4))
  expect_equal(par("oma"), c(1, 2, 3, 4))
  suppressMessages(plot_panels_reset())  # no plot drawn here: silence the "without a plot" message

  # (c) 'oma_add' adds on top of the auto-computed room for main and sub:
  plot_panels_set(1, 1, main = "M", sub = "S")
  oma_base <- par("oma")
  plot_swatch(pal_seeblau)  # draw a panel (so the title-drawing reset has a page)
  plot_panels_reset()

  plot_panels_set(1, 1, main = "M", sub = "S", oma_add = c(1, 1, 1, 1))
  expect_equal(par("oma"), oma_base + 1)
  plot_swatch(pal_seeblau)
  plot_panels_reset()

})


test_that("plot_panels_set() adds title padding via 'pad' (on title sides only)", {

  pdf(NULL)
  on.exit(dev.off(), add = TRUE)

  # Record the title-side outer margins without extra padding:
  plot_panels_set(1, 1, main = "M", sub = "S", pad = 0)
  oma_0 <- par("oma")
  plot_swatch(pal_seeblau)  # draw a panel (so the title-drawing reset has a page)
  plot_panels_reset()

  # 'pad' grows the top (main) and bottom (sub) outer margins by 'pad' lines:
  plot_panels_set(1, 1, main = "M", sub = "S", pad = 1.50)
  oma_p <- par("oma")
  expect_equal(oma_p[1], oma_0[1] + 1.50)  # bottom (sub)
  expect_equal(oma_p[3], oma_0[3] + 1.50)  # top (main)
  expect_equal(oma_p[c(2, 4)], oma_0[c(2, 4)])  # left/right unchanged (no titles there)

  # plot_panels_reset() reads the stored 'pad' without error:
  plot_swatch(pal_unikn_pref)
  expect_silent(plot_panels_reset())

})


test_that("plot_panels_reset() honors a user-adjustable sub-title justification 'adj_sub'", {

  pdf(NULL)
  on.exit(dev.off(), add = TRUE)

  plot_panels_set(1, 1, main = "Main title", sub = "Subtitle")
  plot_swatch(pal_unikn_pref)
  expect_silent(plot_panels_reset(adj_main = 0, adj_sub = 0))  # both left-justified

})


test_that("plot_panels_reset() honors user-adjustable title fonts (face and family)", {

  pdf(NULL)
  on.exit(dev.off(), add = TRUE)

  plot_panels_set(1, 1, main = "Main title", sub = "Subtitle")
  plot_swatch(pal_unikn_pref)

  # Face (bold main, italic sub) and generic families (portable), incl. "" = device default:
  expect_silent(plot_panels_reset(font_main = 2, font_sub = 3,
                                  family_main = "serif", family_sub = ""))

})


test_that("plot_panels_reset() restores previous options (with a message) when called without a plot", {

  pdf(NULL)
  on.exit(dev.off(), add = TRUE)

  par(mfrow = c(1, 1), oma = c(0, 0, 0, 0))
  op0 <- par(c("mfrow", "oma"))

  plot_panels_set(2, 2, main = "Main title", sub = "Subtitle")  # changes mfrow + oma
  expect_equal(par("mfrow"), c(2, 2))

  # Reset without drawing any plot: graceful restore + message (no error, no titles):
  expect_message(plot_panels_reset(), "Called without a plot")
  expect_equal(par(c("mfrow", "oma")), op0)  # previous options restored

  # Stored state was cleared, so a 2nd reset reports "No panels set":
  expect_message(plot_panels_reset(), "No panels set")

})


test_that("plot_panels_frame() draws frame(s) on the current panel set", {

  pdf(NULL)
  on.exit(dev.off(), add = TRUE)

  plot_panels_set(2, 2, main = "Main title", sub = "Subtitle")
  plot_swatch(pal_seeblau, layout = "tile")
  plot_swatch(pal_seeblau, layout = "line")
  plot_swatch(pal_seeblau, layout = "donut", shape = NA)
  plot_swatch(pal_seeblau, layout = "pie",   shape = NA)

  # Single and combined 'which' selections all draw without error:
  expect_silent(plot_panels_frame())                              # default: "outer"
  expect_silent(plot_panels_frame(which = "inner"))
  expect_silent(plot_panels_frame(which = "each"))
  expect_silent(plot_panels_frame(which = "margin"))              # offset frame (default: from = "inner")
  expect_silent(plot_panels_frame(which = "margin", from = "inner", line = c(2, 2, 2, 2)))  # per-side offset
  expect_silent(plot_panels_frame(which = "margin", from = "outer", line = 1))  # anchored at the device edge
  expect_error(plot_panels_frame(which = "margin", from = "nope"))              # invalid 'from' rejected
  expect_silent(plot_panels_frame(which = c("outer", "inner", "margin", "each"),
                                  col = Seeblau, lwd = 1, lty = 2))

  mfg_before <- par("mfg")
  plot_panels_frame(which = c("margin", "each"))  # 'margin' must not disturb the panel pointer
  expect_equal(par("mfg"), mfg_before)  # current panel restored after the 'each' loop

  # Non-numeric 'line' for a "margin" frame is rejected:
  expect_error(plot_panels_frame(which = "margin", line = "x"))

  plot_panels_reset()

})


test_that("plot_panels_frame() validates 'which' and handles being called without a plot", {

  pdf(NULL)
  on.exit(dev.off(), add = TRUE)

  # Invalid 'which' is rejected (match.arg runs before anything is drawn):
  expect_error(plot_panels_frame(which = "nope"))

  # Called without a plot (fresh device, nothing drawn): a message (not an error), returning NULL:
  plot_panels_set(2, 2)
  expect_message(plot_panels_frame(), "without a plot")
  expect_null(suppressMessages(plot_panels_frame()))
  suppressMessages(plot_panels_reset())  # no plot drawn here: silence the "without a plot" message

})


test_that("map_xy() flips and rotates coordinates", {

  xy <- function(...) { unlist(map_xy(...), use.names = FALSE) }

  # Top left corner of the unit square:
  expect_equal(xy(0, 1), c(0, 1))
  expect_equal(xy(0, 1, rotate =  90), c(0, 0))
  expect_equal(xy(0, 1, rotate = 180), c(1, 0))
  expect_equal(xy(0, 1, rotate = -90), c(1, 1))
  expect_equal(xy(0, 1, flip = TRUE),  c(0, 1))

  # Top right corner (moves to bottom left when flipped):
  expect_equal(xy(1, 1, flip = TRUE), c(0, 0))
  expect_equal(xy(1, 1, flip = TRUE, rotate = 90), c(1, 0))  # flip first, then rotate

  # Boxes with other limits (are swapped, if axes are swapped):
  expect_equal(xy(1, 2, rotate = 90,  xlim = c(0, 4), ylim = c(0, 2)), c(0, 1))
  expect_equal(xy(1, 2, rotate = 180, xlim = c(0, 4), ylim = c(0, 2)), c(3, 0))

  expect_true(swap_xy(rotate = -90))
  expect_true(swap_xy(flip = TRUE))
  expect_false(swap_xy(rotate = 90, flip = TRUE))
  expect_error(map_xy(0, 1, rotate = 45), "multiple of 90")

})


## eof. ------------------------------------------
