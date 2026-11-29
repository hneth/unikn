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


## eof. ------------------------------------------
