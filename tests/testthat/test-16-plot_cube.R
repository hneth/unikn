## test-16-plot_cube.R | unikn
## ---------------------------

# Basic tests for plot_cube() ---------------------------------------------


test_that("plot_cube() returns a projection matrix (invisibly)", {

  m <- plot_cube(c("red", "green", "blue"))

  expect_true(is.matrix(m))
  expect_invisible(plot_cube(c("red", "green", "blue")))

})


test_that("plot_cube() runs for all geometry types", {

  expect_no_error(plot_cube(pal_unikn, type = "p"))
  expect_no_error(plot_cube(pal_unikn, type = "l"))
  expect_no_error(plot_cube(c("red", "green", "blue"), type = "plane"))
  expect_no_error(plot_cube(pal_unikn, type = "box"))

})


test_that("plot_cube() accepts grouped (list) input", {

  expect_no_error(plot_cube(list(Seeblau, c(Pinky, Seegruen), c("red", "green", "blue"))))

})


# Input checks and messages ------------------------------------------------

test_that("plot_cube() rejects missing and invalid colors", {

  expect_error(plot_cube(NA), "at least 1")
  expect_error(plot_cube(c("red", "no_such_color")), "Invalid color")

})


test_that("plot_cube() reports invalid or ignored options", {

  expect_message(plot_cube(pal_seeblau, type = "zigzag"), "Invalid 'type'")
  expect_message(plot_cube(list(c("red", "blue")), type = "l"), "ignoring 'type'")
  expect_message(plot_cube(pal_seeblau, type = "l", line_connect = "zigzag"), "Invalid 'line_connect'")
  expect_message(plot_cube(c("red", "blue"), type = "plane"), "requires >= 3 colors")
  expect_message(plot_cube(c("red"), type = "plane"), "requires >= 3 colors")
  expect_message(plot_cube(pal_seeblau, type = "plane"), "non-planar")

})


# Geometry options ---------------------------------------------------------

test_that("plot_cube() accepts type synonyms and all line connections", {

  for (ty in c("line", "lines", "path", "both", "points", "polygon", "boxes")) {
    expect_no_error(suppressMessages(plot_cube(pal_seeblau, type = ty)))
  }

  for (lc in c("all", "complete", "pairwise", "pairs", "disjoint", "path", "chain")) {
    expect_no_error(plot_cube(pal_seeblau, type = "b", line_connect = lc))
  }

  expect_no_error(plot_cube(c("red", "gold", "blue"), type = "b", line_connect = "pairs"))  # odd n
  expect_no_error(plot_cube(pal_seeblau, type = "l", col_line = "black", lwd_line = 1))

})


test_that("plot_cube() draws planes with solid fills and outlines", {

  expect_no_error(plot_cube(c("red", "green", "blue"), type = "plane", col_fill = "grey"))
  expect_no_error(plot_cube(c("red", "green", "blue"), type = "plane", col_line = "black", lwd_outline = 2))
  expect_no_error(plot_cube(c("red", "green", "blue"), type = "plane", lwd_outline = 0))
  expect_no_error(suppressMessages(plot_cube(pal_seeblau, type = "plane", col_fill = "gold")))

})


test_that("plot_cube(type = 'box') handles shading and border colors", {

  expect_no_error(plot_cube(pal_unikn, type = "box", shade = TRUE))
  expect_no_error(plot_cube(pal_unikn, type = "box", col_brd = "black", n_boxes = 10))
  expect_no_error(plot_cube(c("black", "white"), type = "box", shade = TRUE, theta = 0, phi = 0))

})


# Points, labels, shadows, and reference lines ------------------------------

test_that("plot_cube() handles point options, labels, and transparent colors", {

  expect_no_error(plot_cube(pal_seeblau, col_points = "black"))
  expect_no_error(plot_cube(pal_seeblau, pch = 16))  # non-fillable symbol
  expect_no_error(plot_cube(pal_seeblau, labels = c("A", "B")))  # custom labels (recycled)

  for (lb in list(NA, "no", "names", "hex", "rgb", c("names", "hex", "rgb"))) {
    expect_no_error(plot_cube(usecol(pal_seeblau, alpha = .5), labels = lb))
  }

})


test_that("plot_cube() draws shadows and reference lines", {

  for (sh in list("floor", "back", "side", "all", c("floor", "side"))) {
    expect_no_error(plot_cube(pal_seeblau, shadows = sh))
  }

  expect_no_error(plot_cube(pal_seeblau, shadows = "all", col_shadow = NA))
  expect_no_error(plot_cube(pal_seeblau, ref_lines = TRUE))

})


# Cube, grid, and axis options ----------------------------------------------

test_that("plot_cube() handles grid, axis, and cube options", {

  for (ga in list(2, 4, "ticks", c(50, 100, 200))) {
    expect_no_error(plot_cube(pal_seeblau, grid_faces = "base", grid_inner = TRUE, grid_at = ga))
  }
  expect_no_error(plot_cube(pal_seeblau, grid = TRUE))
  expect_no_error(plot_cube(pal_seeblau, grid_faces = "all"))

  for (al in list(NA, "no", "long", "short", "rgb", c("x", "y", "z"))) {
    expect_no_error(plot_cube(pal_seeblau, axis_labels = al))
  }

  expect_no_error(plot_cube(pal_seeblau, axis_ticks = FALSE))
  expect_no_error(plot_cube(pal_seeblau, axis_ticks = c(0, 128, 255), cex_axis = 1))
  expect_no_error(plot_cube(pal_seeblau, show_corners = FALSE, col_cube = "black", main = NA))

})


## eof. ------------------------------------------
