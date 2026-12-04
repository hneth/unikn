## test-10-simcol.R | unikn
## ------------------------

# Tests for simcol() ------------------------------------------------------


test_that("simcol() returns valid colors similar to a target", {

  s <- simcol("red", plot = FALSE)

  expect_type(s, "character")
  expect_gt(length(s), 0)
  expect_silent(grDevices::col2rgb(s))

})


test_that("simcol() finds at least as many colors at a larger tolerance", {

  expect_gte(length(simcol("red", tol = 60, plot = FALSE)),
             length(simcol("red", tol = 10, plot = FALSE)))

})


test_that("simcol() rejects invalid inputs", {

  expect_error(simcol(c("red", "blue")), "scalar")
  expect_error(simcol("no_such_color"), "no color")
  expect_error(simcol("red", col_candidates = c("red", "no_such_color")), "non-colors")
  expect_error(simcol("red", tol = "a"), "numeric")
  expect_error(simcol("red", tol = c(10, 20)), "length 1 or 3")
  expect_error(simcol("red", tol = 300), "range from 0 to 255")

})


test_that("simcol() accepts a scalar tol and plots with (un)named targets", {

  expect_type(simcol("red", tol = 30, plot = FALSE), "character")
  expect_no_error(simcol("red", tol = 30, plot = TRUE))
  expect_no_error(simcol(pal_seeblau["seeblau3"], plot = TRUE))   # named target
  expect_no_error(simcol(Seeblau, distinct = FALSE, plot = TRUE))

})


## eof. ------------------------------------------
