## test-03-util_plot.R | unikn
## ---------------------------

# Tests for the plotting utilities of util_plot.R -------------------------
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


## eof. ------------------------------------------
