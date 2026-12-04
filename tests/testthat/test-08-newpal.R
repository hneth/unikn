## test-08-newpal.R | unikn
## ------------------------

# Tests for newpal() ------------------------------------------------------


test_that("newpal() returns a named vector of the given colors", {

  np <- newpal(col = c("red", "blue"), names = c("a", "b"))

  expect_type(np, "character")
  expect_length(np, 2)
  expect_equal(names(np), c("a", "b"))

})


test_that("newpal() uses the colors themselves as default names", {

  expect_equal(names(newpal(c("red", "blue"))), c("red", "blue"))

})


test_that("newpal(as_df = TRUE) returns a data frame", {

  expect_true(is.data.frame(newpal(c("red", "blue"), as_df = TRUE)))

})


test_that("newpal() renames names via pattern / replacement", {

  np <- newpal(c("red", "blue"), names = c("col_a", "col_b"),
               pattern = "col_", replacement = "")

  expect_equal(names(np), c("a", "b"))

})


test_that("newpal() rejects missing and invalid colors", {

  expect_error(newpal(c("red", NA)), "without NA")
  expect_error(newpal(c("red", "no_such_color")), "ONLY")

})


test_that("newpal() falls back to default names for mismatched names", {

  expect_message(x <- newpal(c("red", "blue"), names = c("a", "b", "c")), "Using default names")
  expect_equal(names(x), c("red", "blue"))

})


test_that("newpal() keeps existing names, or removes them when names are NA", {

  expect_equal(names(newpal(c(a = "red", b = "blue"))), c("a", "b"))
  expect_null(names(newpal(c("red", "blue"), names = c(NA, NA))))
  expect_s3_class(newpal(pal_seeblau, as_df = TRUE), "data.frame")
  expect_type(newpal(pal_seeblau), "character")

})


## eof. ------------------------------------------
