## test-07-seecol.R
## unikn | 2026 12 26
## ------------------


# Tests for seecol() ----------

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


test_that("seecol(cube = TRUE) shows several palettes as paths (and returns them)", {

  expect_no_message(x <- seecol(list(pal_seeblau, pal_pinky), cube = TRUE))  # (no fallback)
  expect_type(x, "list")
  expect_length(x, 2)
  expect_length(x[[1]], length(pal_seeblau))

  expect_no_error(seecol(list(pal_seeblau, pal_pinky), cube = list(type = "l", shadows = "floor")))
  expect_no_error(seecol("grad", cube = TRUE))  # a keyword (several palettes)

})


# D. Palette keywords ----------

test_that("seecol() shows a list of palettes for every keyword", {

  keys <- c("all", "all_unikn", "unikn_all",
            "basic", "unikn_basic", "basic_unikn",
            "pair", "all_pair", "pair_all",
            "pref", "pref_all", "all_pref",
            "grad", "grad_all", "all_grad")

  for (k in keys) {
    x <- seecol(k)
    expect_type(x, "list")
    expect_gt(length(x), 1)
  }

  # Keywords with n and alpha (which are added to the main title):
  expect_length(seecol("grad", n = 3)[[1]], 3)
  expect_true(all(grepl("^#[0-9A-Fa-f]{8}$", seecol("basic", alpha = .5)[[1]])))
  expect_no_error(seecol("pair", n = 3, alpha = .5))

})


test_that("seecol('add') uses 'all' instead (with a message)", {

  expect_message(x <- seecol("add"), "deprecated")
  expect_equal(length(x), length(seecol("all")))

})


test_that("get_pal_key() handles all keywords and rejects invalid ones", {

  for (k in c("all", "unikn_all", "basic", "pair", "pref", "grad")) {
    expect_type(get_pal_key(k), "list")
  }

  expect_type(get_pal_key("grad", n = 3, alpha = .5), "list")
  expect_error(get_pal_key("no_such_key"), "Invalid keyword")
  expect_error(get_pal_key("add"), "No color palettes found")  # (no added palettes)

})


# E. Argument checks and messages ----------

test_that("seecol(title =) is deprecated in favor of main", {

  # (title silently replaces a missing main; a message only appears when both are set)
  expect_no_error(seecol(pal_seeblau, title = "Old title"))
  expect_message(seecol(pal_seeblau, main = "Main", title = "Old title"), "deprecated")

})


test_that("seecol() rejects invalid hex and rgb values", {

  expect_error(seecol(pal_seeblau, hex = "yes"), "hex")
  expect_error(seecol(pal_seeblau, rgb = "yes"), "rgb")

})


test_that("seecol() corrects the interplay of col_brd and lwd_brd", {

  expect_message(seecol(pal_seeblau, lwd_brd = 0),           "lwd_brd <= 0")
  expect_message(seecol(pal_seeblau, col_brd = "black"),     "requires lwd_brd")
  expect_message(seecol(pal_seeblau, lwd_brd = 2),           "requires col_brd")
  expect_no_message(seecol(pal_seeblau, col_brd = "black", lwd_brd = 2))

})


test_that("seecol() uses custom pal_names for single and several palettes", {

  expect_no_error(seecol(c("red", "gold", "blue"), pal_names = c("a", "b", "c")))

  y <- seecol(list(pal_seeblau, pal_pinky), pal_names = c("blue", "pink"))
  expect_equal(names(y), c("blue", "pink"))

})


test_that("seecol() handles display options (hex, rgb, n, main, sub, mar_note)", {

  expect_no_error(seecol(pal_unikn, hex = TRUE, rgb = TRUE))
  expect_no_error(seecol(pal_unikn, hex = FALSE, rgb = FALSE))
  expect_no_error(seecol(pal_seeblau, n = 15))   # many colors: thinned indices
  expect_no_error(seecol(pal_seeblau, n = 25, hex = TRUE, rgb = TRUE))
  expect_no_error(seecol(pal_seeblau, main = "Main", sub = "Sub", mar_note = "Note"))
  expect_no_error(seecol(list(pal_seeblau, usecol(pal_pinky, n = 12)), sub = "Sub"))
  expect_no_error(seecol(list(pal_seeblau, pal_pinky), scale_x = TRUE))

})


test_that("seecol(cube = TRUE) passes hex and rgb labels to plot_cube()", {

  expect_no_error(seecol(pal_seeblau, cube = TRUE, hex = TRUE, rgb = TRUE))

})


# F. Targeted tests (for otherwise missed branches) ----------

test_that("seecol(cube = list(...)) passes arguments on to plot_cube()", {

  expect_message(seecol(pal_seeblau, cube = list(type = "plane", lwd_outline = 2)),
                 "non-planar")  # (5 colors span a polygon that may be non-planar)
  expect_no_error(seecol(pal_seeblau, cube = list(labels = "hex", main = "Custom")))

})


test_that("seecol() thins the color indices when comparing many colors", {

  expect_no_error(seecol(list(pal_seeblau, usecol(pal_seeblau, n = 80))))

})


test_that("seecol() names a custom palette slot by pal_names or by its position", {

  x <- seecol(list(pal_seeblau, c("red", "blue")), pal_names = "mine")  # 1 name for 1 custom slot
  expect_equal(names(x), c("pal_seeblau", "mine"))

  y <- seecol(list(a = pal_seeblau, c("red", "blue")))  # an empty list name
  expect_false(any(is.na(names(y)) | names(y) == ""))

})


test_that("seecol() uses the current col.sub for its margin note", {

  op <- par(col.sub = "red")
  on.exit(par(op))

  expect_no_error(seecol(pal_seeblau, mar_note = "A note"))

})


test_that("seecol() accepts the names of palettes", {

  pdf(NULL)
  on.exit(dev.off(), add = TRUE)

  p_1 <- seecol(pal_seeblau)
  p_2 <- seecol(list(pal_seeblau, pal_peach))

  # A single name (with or without "pal_", or as a variable):
  v <- "seeblau"
  expect_equal(seecol("seeblau"), p_1)
  expect_equal(seecol("pal_seeblau"), p_1)
  expect_equal(seecol(v), p_1)

  # Names in lists (1 palette per element):
  expect_equal(seecol(list("seeblau", pal_peach)), p_2)
  expect_equal(seecol(list("seeblau", "peach")), p_2)
  expect_named(seecol(list("seeblau", c("red", "blue"))), c("pal_seeblau", "c(\"red\", \"blue\")"))

  # Other views:
  expect_length(seecol(list("seeblau", pal_peach), swatch = TRUE), 2)
  expect_length(seecol(list("seeblau", pal_peach), cube = TRUE), 2)

  # Unknown names are still reported:
  expect_error(seecol("seeblua"), "\"seeblua\" does not exist")

})


## eof. ------------------------------------------
