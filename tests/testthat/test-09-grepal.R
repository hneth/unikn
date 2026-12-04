## test-09-grepal.R | unikn
## ------------------------

# Tests for grepal() ------------------------------------------------------


test_that("grepal() returns valid colors whose names match the pattern", {

  expect_message(g <- grepal("green", plot = FALSE), "Searching the")

  expect_type(g, "character")
  expect_gt(length(g), 0)
  expect_silent(grDevices::col2rgb(g))   # all matches are valid colors

})


test_that("grepal(ignore_case =) controls case sensitivity", {

  expect_message(n_any  <- length(grepal("BLUE", ignore_case = TRUE,  plot = FALSE)), "Searching the")
  expect_message(n_case <- length(grepal("BLUE", ignore_case = FALSE, plot = FALSE)), "Searching the")

  expect_gt(n_any, n_case)   # case-insensitive matches more

})


test_that("grepal() searches the names of a named palette", {

  expect_message(x <- grepal("pinky", x = pal_unikn_pref, plot = FALSE), "names")
  expect_equal(names(x), "Pinky")  # (case is ignored by default)

})


test_that("grepal(plot = TRUE) shows matching colors (or none)", {

  expect_no_error(suppressMessages(grepal("olive", plot = TRUE)))
  expect_no_error(suppressMessages(grepal("^orchid$", plot = TRUE)))  # 1 color
  expect_true(all(is.na(suppressMessages(grepal("no_such_name", plot = TRUE)))))

})


## eof. ------------------------------------------
