## test-11-sortcol.R | unikn
## -------------------------

# Tests for sortcol() -----------------------------------------------------


test_that("sortcol() returns a reordered vector of the same colors", {

  x <- c("white", "black", "gold", "steelblue")
  s <- sortcol(x)

  expect_type(s, "character")
  expect_setequal(s, x)             # same colors, possibly reordered
  expect_length(s, length(x))

})


test_that("sortcol() sorts by luminance (light to dark) by default", {

  s <- sortcol(c("white", "black", "grey50"))

  expect_equal(s, c("white", "grey50", "black"))

})


test_that("sortcol(decreasing = TRUE) reverses the order", {

  up <- sortcol(c("white", "black", "grey50"), decreasing = FALSE)
  dn <- sortcol(c("white", "black", "grey50"), decreasing = TRUE)

  expect_equal(dn, rev(up))

})


test_that("sortcol() preserves the names of a palette", {

  x <- c(a = "black", b = "white", c = "grey50")
  s <- sortcol(x)

  expect_equal(names(s), c("b", "c", "a"))   # names travel with their colors

})


test_that("sortcol() accepts all documented 'by' criteria", {

  x <- c("red", "green", "blue", "gold", "grey50")

  for (crit in c("lum", "rgb", "rbg", "grb", "gbr", "brg", "bgr",
                 "hue", "sat", "val", "name", "hex")) {
    expect_setequal(sortcol(x, by = crit), x)
  }

})


test_that("sortcol(by = 'rgb') sorts by the red channel first", {

  s <- sortcol(c("#FF0000", "#000000", "#800000"), by = "rgb")

  expect_equal(s, c("#FF0000", "#800000", "#000000"))   # red channel, descending by default

})


test_that("sortcol(by = 'alpha') sorts by transparency", {

  x <- ac(rep("black", 3), alpha = c(1.0, 0.0, 0.5))
  s <- sortcol(x, by = "alpha")

  expect_equal(col_alpha(s), sort(col_alpha(x), decreasing = TRUE))

})


test_that("sortcol(by = 'name'/'hex') defaults to ascending (A-Z)", {

  x <- c("red", "green", "blue")

  expect_equal(sortcol(x, by = "name"), c("blue", "green", "red"))          # A-Z by default
  expect_equal(col2hex(sortcol(x, by = "hex")), sort(col2hex(x)))           # HEX ascending

})


test_that("sortcol() handles trivial and invalid inputs", {

  expect_equal(sortcol("red"), "red")             # length 1: returned as-is
  expect_error(sortcol(c("red", "blue"), by = "xyz"))  # invalid criterion

})


test_that("sortcol(plot = TRUE) runs without error", {

  expect_no_error(sortcol(c("red", "green", "blue"), plot = TRUE))
  expect_no_error(sortcol(pal_unikn, by = "hue", plot = TRUE))

})


## eof. ------------------------------------------
