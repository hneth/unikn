## test-03-util_plot.R
## unikn | 2026 12 15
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


## eof. ------------------------------------------
