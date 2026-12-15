## test-16-plot_box_calls.R
## unikn | 2026 12 15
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


# Argument checks ----------

test_that("xbox() and slide() accept a single dim value (as a square)", {

  expect_no_error(xbox(dim = 2))
  expect_no_error(slide(dim = 2))

})


test_that("xbox() replaces an invalid use_x by TRUE (with a message)", {

  expect_message(xbox(use_x = "yes"), "use_x must be TRUE or FALSE")
  expect_message(xbox(use_x = NA), "use_x must be TRUE or FALSE")

})


## eof. ------------------------------------------
