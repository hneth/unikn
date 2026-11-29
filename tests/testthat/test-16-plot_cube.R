## test-16-plot_cube.R | unikn
## ---------------------------

# Basic tests for plot_cube() ---------------------------------------------


test_that("plot_cube() returns a projection matrix (invisibly)", {

  m <- plot_cube(c("red", "green", "blue"))

  expect_true(is.matrix(m))
  expect_invisible(plot_cube(c("red", "green", "blue")))

})


test_that("plot_cube() runs for all geometry types", {

  expect_no_error(plot_cube(pal_unikn, type = "p"))
  expect_no_error(plot_cube(pal_unikn, type = "l"))
  expect_no_error(plot_cube(c("red", "green", "blue"), type = "plane"))
  expect_no_error(plot_cube(pal_unikn, type = "box"))

})


test_that("plot_cube() accepts grouped (list) input", {

  expect_no_error(plot_cube(list(Seeblau, c(Pinky, Seegruen), c("red", "green", "blue"))))

})


## eof. ------------------------------------------
