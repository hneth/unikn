## test-06-usecol.R | unikn
## ------------------------
## ---------------------------

# Tests for usecol() ------------------------------------------------------

# A. Basic usage and return type ----------

test_that("usecol() returns a flat character vector (not a list)", {

  x <- usecol(pal_unikn)

  expect_type(x, "character")
  expect_false(is.list(x))
  expect_length(x, length(pal_unikn))   # same number of colors as the input palette

})


test_that("usecol() returns unnamed colors by default, but named on request", {

  expect_null(names(usecol(pal_unikn)))                             # unnamed by default
  expect_false(is.null(names(usecol(pal_unikn, use_names = TRUE)))) # named on request

})


test_that("usecol() records the palette name in the comment attribute", {

  expect_equal(comment(usecol(pal_seeblau)),      "pal_seeblau")
  expect_equal(comment(usecol(c("red", "blue"))), "custom")

})


# B. Setting the number of colors (n) ----------

test_that("usecol(n =) reduces the number of colors", {

  expect_length(usecol(pal_unikn, n = 3), 3)
  expect_length(usecol(pal_unikn, n = 1), 1)

})


test_that("usecol(n =) extends a palette by interpolation", {

  expect_length(usecol(pal_seeblau, n = 10), 10)  # from 5 to 10 colors

})


test_that("usecol(n = 'all') returns every color of the palette", {

  expect_length(usecol(pal_unikn, n = "all"), length(pal_unikn))

})


# C. Transparency (alpha) ----------

test_that("usecol() uses opaque 6-digit HEX by default", {

  x <- usecol(pal_unikn)

  expect_true(all(grepl("^#[0-9A-Fa-f]{6}$", x)))  # #RRGGBB

})


test_that("usecol(alpha =) adds an alpha channel (8-digit HEX)", {

  x <- usecol(pal_unikn, alpha = 0.5)

  expect_true(all(grepl("^#[0-9A-Fa-f]{8}$", x)))  # #RRGGBBAA

})


# D. Combining palettes and colors ----------

test_that("usecol() concatenates several palettes (via c())", {

  x <- usecol(c(pal_seeblau, pal_pinky))

  expect_length(x, length(pal_seeblau) + length(pal_pinky))  # 5 + 5 = 10

})


test_that("usecol() accepts a custom vector of colors", {

  x <- usecol(c("red", "blue", "gold"))

  expect_length(x, 3)
  expect_silent(grDevices::col2rgb(x))   # all elements are valid colors

})


test_that("usecol() resolves a single color", {

  x <- usecol("red")

  expect_length(x, 1)
  expect_silent(grDevices::col2rgb(x))

})


# E. Removing duplicate colors (distinct) ----------

test_that("usecol(distinct = TRUE) removes visual duplicate colors", {

  expect_length(usecol(c("red", "red", "blue"), distinct = TRUE), 2)
  expect_length(usecol(c("red", "red", "blue")),                  3)  # kept by default

})


# F. Palette keywords ----------

test_that("usecol() resolves a palette passed by name (as a string)", {

  expect_length(usecol("pal_seeblau"), length(pal_seeblau))  # "pal_seeblau" -> pal_seeblau

})

## eof. ------------------------------------------
