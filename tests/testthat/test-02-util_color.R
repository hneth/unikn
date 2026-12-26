## test-02-util_color.R
## unikn | 2026 12 26
## ------------------


# Tests for the color utilities of util_color.R ----------
# (rgb2hex, col2hex, is_hex_col, is_col, is_col_pal, col_alpha,
#  col_luminance, col_distance, col_distinct)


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


# C. Alpha, luminance, and color distance ----------

test_that("col_alpha() extracts the alpha value of a color", {

  expect_equal(col_alpha(ac("red", 0.5)), 128)   # 0.5 * 255 (rounded)

})


test_that("col_luminance() computes luminance on the 0-255 and relative scales", {

  expect_equal(col_luminance("black"), 0)
  expect_equal(col_luminance("white"), 255)
  expect_equal(col_luminance("white", relative = TRUE), 1)
  expect_length(col_luminance(c("red", "green", "blue")), 3)   # vectorized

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


# Targeted tests (for otherwise missed branches) ----------

test_that("col2hex(use_alpha = TRUE) keeps or sets alpha values", {

  expect_equal(col2hex("red", use_alpha = TRUE), "#FF0000FF")             # alpha of col
  expect_equal(col2hex("#FF000080", use_alpha = TRUE), "#FF000080")
  expect_equal(col2hex("red", alpha = .5, use_alpha = TRUE), "#FF00007F") # alpha provided (127/255)

})


test_that("is_col_pal() returns FALSE for objects that are neither vectors nor lists", {

  expect_false(is_col_pal(matrix("red")))

})


test_that("col_distance() recycles the shorter color vector", {

  d <- col_distance("red", c("red", "blue"))   # extend col_1
  expect_equal(ncol(as.matrix(d)), 2)
  expect_equal(unname(as.matrix(d)[, 1]), c(0, 0, 0))

})


test_that("col_distinct() rejects non-colors and can consider alpha values", {

  expect_error(col_distinct(c("red", "no_such_color")), "non-colors")

  x <- c("red", "#FF000080", "red")
  expect_length(col_distinct(x), 1)                    # same HEX (ignoring alpha)
  expect_length(col_distinct(x, use_alpha = TRUE), 2)  # alpha distinguishes

})


# Note: parse_pal() reads its input from the calling function's 'pal' argument,
#       so it is tested via usecol() and seecol() (as used in the package):

test_that("parse_pal() resolves palette names (with and without 'pal_') and colors", {

  expect_equal(usecol("seeblau"), usecol(pal_seeblau))
  expect_length(usecol(c("seeblau", "red")), length(pal_seeblau) + 1)
  expect_length(seecol(c("pal_seeblau", "red")), length(pal_seeblau) + 1)

})


test_that("parse_pal() applies functions inside palette strings", {

  x <- usecol(c("rev(seeblau)", "pinky"))
  expect_equal(x[1:5], rev(usecol(pal_seeblau)), ignore_attr = TRUE)

})


test_that("parse_pal() reports inputs that do not exist", {

  expect_error(seecol(c("nonsense", "red")), "Input \"nonsense\" does not exist")
  expect_error(seecol(c("nonsense_1", "nonsense_2")), "Inputs .* do not exist")

})


test_that("parse_pal() reports missing and invalid colors (with their positions)", {

  # Missing values (as returned by hcl.colors() for some diverging palettes):
  msg_1 <- "1 missing value \\(NA\\) at position 2"
  expect_error(usecol(c("red", NA, "blue")), msg_1)
  expect_error(seecol(c("red", NA, "blue")), msg_1)
  expect_error(plot_swatch(c("red", NA, "blue")), msg_1)
  expect_error(plot_swatch(c(NA, "red", NA)), "2 missing values \\(NA\\) at positions 1, 3")

  # Invalid colors:
  expect_error(plot_swatch(c("red", "foo")), "1 invalid color: \"foo\" \\(at position 2\\)")
  expect_error(plot_swatch(c("foo", "bar")), "2 invalid colors: \"foo\" .* \"bar\"")

  # Utility function:
  expect_null(msg_non_col(c("red", "#FFFFFF")))
  expect_null(msg_non_col(c("red", "foo"), na_only = TRUE))
  expect_null(msg_non_col(mean))
  expect_match(msg_non_col(rep(NA, 9)), "9 missing values .* 1, 2, 3, 4, 5, \\.\\.\\.$")

})


test_that("parse_pal() works when called from the global environment", {

  x <- eval(as.call(list(parse_pal, "seeblau")), envir = globalenv())
  expect_equal(unname(unlist(x)), unname(unlist(pal_seeblau)))

})


test_that("is_col_match() compares colors by RGBA (ignoring format and names)", {

  # TRUE for the same color in different notations or with names:
  expect_true(is_col_match("white", "#FFFFFF"))
  expect_true(is_col_match("white", c(Seeblau = "white")))        # names ignored
  expect_true(is_col_match(Seeblau, "#59C7EB"))                   # named unikn color vs. HEX

  # FALSE for different colors, differing alpha, or invalid input:
  expect_false(is_col_match("white", "black"))
  expect_false(is_col_match("#FFFFFF80", "#FFFFFFFF"))           # same RGB, different alpha
  expect_false(is_col_match("white", "bumblebee"))               # invalid color: no error, FALSE

})


## eof. ------------------------------------------
