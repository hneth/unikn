## test-09-grepal.R | unikn
## ------------------------

# Tests for grepal() ------------------------------------------------------


test_that("grepal() returns valid colors whose names match the pattern", {

  g <- grepal("green", plot = FALSE)

  expect_type(g, "character")
  expect_gt(length(g), 0)
  expect_silent(grDevices::col2rgb(g))   # all matches are valid colors

})


test_that("grepal(ignore_case =) controls case sensitivity", {

  n_any  <- length(grepal("BLUE", ignore_case = TRUE,  plot = FALSE))
  n_case <- length(grepal("BLUE", ignore_case = FALSE, plot = FALSE))

  expect_gt(n_any, n_case)   # case-insensitive matches more

})


## eof. ------------------------------------------
