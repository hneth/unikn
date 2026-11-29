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


## eof. ------------------------------------------
