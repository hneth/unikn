## test-11-sortpal.R
## unikn | 2026 12 13
## ------------------


# Tests for sortpal() ----------


test_that("sortpal() returns a reordered vector of the same colors", {

  x <- c("white", "black", "gold", "steelblue")
  s <- sortpal(x)

  expect_type(s, "character")
  expect_setequal(s, x)             # same colors, possibly reordered
  expect_length(s, length(x))

})


test_that("sortpal() sorts by luminance (light to dark) by default", {

  s <- sortpal(c("white", "black", "grey50"))

  expect_equal(s, c("white", "grey50", "black"))

})


test_that("sortpal(decreasing = TRUE) reverses the order", {

  up <- sortpal(c("white", "black", "grey50"), decreasing = FALSE)
  dn <- sortpal(c("white", "black", "grey50"), decreasing = TRUE)

  expect_equal(dn, rev(up))

})


test_that("sortpal() preserves the names of a palette", {

  x <- c(a = "black", b = "white", c = "grey50")
  s <- sortpal(x)

  expect_equal(names(s), c("b", "c", "a"))   # names travel with their colors

})


test_that("sortpal() accepts all documented 'by' criteria", {

  x <- c("red", "green", "blue", "gold", "grey50")

  for (crit in c("lum", "rgb", "rbg", "grb", "gbr", "brg", "bgr",
                 "hue", "sat", "val", "hex")) {  # 'name' covered by its own tests below
    expect_setequal(sortpal(x, by = crit), x)
  }

})


test_that("sortpal(by = 'rgb') sorts by the red channel first", {

  s <- sortpal(c("#FF0000", "#000000", "#800000"), by = "rgb")

  expect_equal(s, c("#FF0000", "#800000", "#000000"))   # red channel, descending by default

})


test_that("sortpal(by = 'alpha') sorts by transparency", {

  x <- ac(rep("black", 3), alpha = c(1.00, .00, .50))
  s <- sortpal(x, by = "alpha")

  expect_equal(col_alpha(s), sort(col_alpha(x), decreasing = TRUE))

})


test_that("sortpal(by = 'name') uses a palette's names (ascending A-Z)", {

  p <- sortpal(pal_unikn_pref, by = "name")   # a data-frame palette

  expect_equal(names(p), sort(names(pal_unikn_pref)))   # sorted by color name (A-Z)

})


test_that("sortpal(by = 'hex') sorts by HEX code (ascending)", {

  x <- c("red", "green", "blue")

  expect_equal(col2hex(sortpal(x, by = "hex")), sort(col2hex(x)))

})


test_that("sortpal(by = 'name') warns when x has no names", {

  expect_warning(sortpal(c("#FF0000", "#00FF00"), by = "name"), "no names")

})


test_that("sortpal() handles trivial and invalid inputs", {

  expect_equal(sortpal("red"), "red")             # length 1: returned as-is
  expect_error(sortpal(c("red", "blue"), by = "xyz"))  # invalid criterion

})


test_that("sortpal(plot = TRUE) runs without error", {

  expect_no_error(sortpal(c("red", "green", "blue"), plot = TRUE))
  expect_no_error(sortpal(pal_unikn, by = "hue", plot = TRUE))

})


test_that("sortpal(index = TRUE) returns the sorting index", {

  x  <- usecol(pal_unikn)
  ix <- sortpal(pal_unikn, by = "lum", index = TRUE)

  expect_true(is.numeric(ix))
  expect_setequal(ix, seq_along(x))                          # a permutation of 1..n
  expect_equal(unname(x[ix]), unname(sortpal(pal_unikn, by = "lum")))  # reproduces the sort

  expect_equal(sortpal("red", index = TRUE), 1L)             # single color: index 1

})


## eof. ------------------------------------------
