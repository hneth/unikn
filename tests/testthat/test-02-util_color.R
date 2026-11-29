## test-02-util_color.R | unikn
## ----------------------------

# Tests for the color utilities of util_color.R ---------------------------
# (rgb2hex, col2hex, is_hex_col, is_col, is_col_pal, get_alpha,
#  col_distance, col_distinct)


# A. Converting colors to HEX ----------

test_that("rgb2hex() and col2hex() produce correct HEX codes", {

  expect_equal(rgb2hex(255, 0, 0), "#FF0000")
  expect_equal(col2hex("red"),     "#FF0000")

})


# B. Recognizing colors ----------

test_that("is_hex_col() recognizes HEX color codes", {

  expect_true(is_hex_col("#FF0000"))
  expect_false(is_hex_col("red"))

})


test_that("is_col() recognizes valid colors", {

  expect_true(is_col("red"))
  expect_true(is_col("#FF0000"))
  expect_false(is_col("notacolor"))

})


test_that("is_col_pal() recognizes color palettes", {

  expect_true(is_col_pal(pal_unikn))
  expect_false(is_col_pal(42))

})


# C. Alpha and color distance ----------

test_that("get_alpha() extracts the alpha value of a color", {

  expect_equal(get_alpha(ac("red", 0.5)), 128)   # 0.5 * 255 (rounded)

})


test_that("col_distance() is 0 for identical colors and positive for opposites", {

  # col_distance() returns per-channel (R/G/B) distances:
  expect_true(all(col_distance("red",   "red")   == 0))
  expect_true(all(col_distance("black", "white")  > 0))

})


# D. Removing duplicate colors ----------

test_that("col_distinct() removes visual duplicate colors", {

  expect_length(col_distinct(c("red", "red", "blue")), 2)

})


## eof. ------------------------------------------
