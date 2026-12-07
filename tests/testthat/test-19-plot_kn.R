## test-19-plot_kn.R
## unikn | 2026 12 07
## ------------------


# Basic tests for plot_kn() ----------


test_that("plot_kn() runs without error", {

  expect_no_error(plot_kn())
  
  expect_no_error(plot_kn(back = FALSE))

})


test_that("plot_kn() runs with axes and without parts", {

  expect_no_error(plot_kn(axes = TRUE))
  expect_no_error(plot_kn(city = FALSE, univ = FALSE))

})


## eof. ------------------------------------------
