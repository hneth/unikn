## test-14-plot_box.R | unikn
## --------------------------

# Basic tests for plot_box() ----------------------------------------------


test_that("plot_box() runs without error", {

  expect_no_error(plot_box(Seeblau))
  expect_no_error(plot_box("red"))

})


## eof. ------------------------------------------
