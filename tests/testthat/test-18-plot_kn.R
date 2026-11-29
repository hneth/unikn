## test-18-plot_kn.R | unikn
## -------------------------

# Basic tests for plot_kn() -----------------------------------------------


test_that("plot_kn() runs without error", {

  expect_no_error(plot_kn())
  
  expect_no_error(plot_kn(back = FALSE))

})


## eof. ------------------------------------------
