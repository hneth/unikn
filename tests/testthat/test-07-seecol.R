## test-07-seecol.R | unikn
## ------------------------
## ---------------------------

# Tests for seecol() ------------------------------------------------------

# A. Viewing a single palette ----------

test_that("seecol() returns a single palette as a named character vector", {
  
  x <- seecol(pal_unikn)

  expect_type(x, "character")
  expect_false(is.list(x))
  expect_length(x, length(pal_unikn))   # same number of colors as the input palette
  expect_false(is.null(names(x)))       # color names are present
  expect_false(anyNA(names(x)))
  
})


test_that("seecol() returns its result invisibly", {
  
  expect_invisible(seecol(pal_unikn))
  
})


test_that("seecol(n = k) extends or reduces the number of colors", {
  
  expect_length(seecol(pal_unikn,   n =  3),  3)
  expect_length(seecol(pal_seeblau, n = 10), 10)  # extend (interpolate) from 5 to 10
  expect_length(seecol(pal_unikn,   n =  1),  1)
  
})


test_that("seecol() accepts a custom vector of colors", {
  
  x <- seecol(c("red", "blue", "gold"))

  expect_length(x, 3)
  expect_silent(grDevices::col2rgb(x))   # all elements are valid colors

})


test_that("seecol(alpha =) applies transparency (8-digit HEX)", {
  x <- seecol(pal_unikn, alpha = 0.5)

  expect_true(all(grepl("^#[0-9A-Fa-f]{8}$", x)))  # #RRGGBBAA
  
})


test_that("seecol(NA) returns NA", {
  
  expect_true(all(is.na(seecol(NA))))
  
})


# B. Viewing / comparing several palettes ----------

test_that("seecol() with no argument shows several palettes (a named list)", {
  
  x <- seecol()

  expect_true(is.list(x))
  expect_gt(length(x), 1)
  expect_false(anyNA(names(x)))
  
})


test_that("seecol() compares a list of (named) palettes and keeps their names", {
  
  x <- seecol(list(pal_seeblau, pal_pinky))

  expect_true(is.list(x))
  expect_length(x, 2)
  expect_equal(names(x), c("pal_seeblau", "pal_pinky"))
  
})


# Regression: A variable holding a list with a custom (unnamed) palette
# previously produced NA names (see seecol() list-naming fix):

test_that("seecol() names custom list elements without producing NA", {
  
  ml <- list(c("red", "blue"), pal_unikn)
  x  <- seecol(ml)

  expect_length(x, 2)
  expect_false(anyNA(names(x)))

  ml2 <- list(c("red", "blue"), c("gold", "green"))
  x2  <- seecol(ml2)

  expect_length(x2, 2)
  expect_false(anyNA(names(x2)))
  
})


test_that("seecol() honors the explicit names of a named list", {
  
  x <- seecol(list(aa = c("red", "blue"), bb = pal_unikn))

  expect_length(x, 2)
  expect_false(anyNA(names(x)))
  expect_equal(names(x)[1], "aa")   # the custom slot uses the provided name
  
})


test_that("seecol() keeps a named palette's name when mixed with a custom one", {
  
  x <- seecol(list(c("red", "blue"), pal_seeblau))

  expect_length(x, 2)
  expect_false(anyNA(names(x)))
  expect_true(nzchar(names(x)[2]))  # the non-custom palette keeps a (non-empty) name
  
})


# C. Cube view (dispatch to plot_cube()) ----------

test_that("seecol(cube = TRUE) dispatches to plot_cube() and returns the colors", {
  
  x <- seecol(pal_unikn, cube = TRUE)

  expect_type(x, "character")
  expect_length(x, length(pal_unikn))
  expect_silent(grDevices::col2rgb(x))
  
})


test_that("seecol(cube = TRUE) falls back to the comparison view for a list", {
  
  expect_message(
    seecol(list(pal_seeblau, pal_pinky), cube = TRUE), 
    "cube")
  
})

## eof. ------------------------------------------
