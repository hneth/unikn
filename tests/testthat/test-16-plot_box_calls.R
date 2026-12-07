## test-16-plot_box_calls.R
## unikn | 2026 12 07
## ------------------


# Basic tests for xbox() and slide() ----------


# A. xbox() ----------

test_that("xbox() runs without error", {

  expect_no_error(xbox("red"))
  expect_no_error(xbox(Seeblau))

})


# B. slide() ----------

test_that("slide() runs without error", {

  expect_no_error(slide())
  expect_no_error(slide(col = Seeblau))

})


## eof. ------------------------------------------
