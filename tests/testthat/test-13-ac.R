## test-12-ac.R | unikn
## --------------------

# Tests for ac() ----------------------------------------------------------


test_that("ac() adds an alpha channel (8-digit HEX)", {

  expect_equal(unname(ac("red", .50)), "#FF000080")
  
  expect_true(grepl("^#[0-9A-Fa-f]{8}$", ac("red")))  # default alpha = .50

})


test_that("ac() preserves length and applies per-color alpha values", {

  expect_length(ac(c("red", "blue"), .50), 2)
  
  expect_equal(unname(ac(c("red", "blue"), c(.20, .80))),
               c("#FF000033", "#0000FFCC"))

})


test_that("ac() recycles colors or alpha values to the longer length", {

  expect_length(ac("red", alpha = c(.2, .5, .8)), 3)         # extend col
  expect_length(ac(c("red", "blue", "gold"), alpha = c(.2, .8)), 3)  # extend alpha

})


test_that("ac() names colors by alpha, or keeps existing names", {

  x <- ac(c(a = "red", b = "blue"), alpha = c(.2, .8))
  expect_equal(names(x), c("a_0.2", "b_0.8"))

  y <- ac(c(a = "red", b = "blue"), alpha = c(.2, .8), use_names = FALSE)
  expect_equal(names(y), c("a", "b"))

})


## eof. ------------------------------------------
