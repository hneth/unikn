## test-17-plot_cube.R
## unikn | 2026 12 26
## ------------------


# Basic tests for plot_cube() ----------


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


test_that("plot_cube() honors an explicit 'type' for grouped input", {

  grp <- list(pal_seeblau, pal_pinky)

  expect_no_error(plot_cube(grp, type = "l"))      # each palette as a line
  expect_no_error(plot_cube(grp, type = "b"))      # lines + points
  expect_no_error(plot_cube(grp, type = "plane"))  # each palette as a plane
  expect_no_error(plot_cube(grp, type = "p"))      # points only

  for (lc in c("path", "pairs", "all")) {          # line_connect applies per group
    
    expect_no_error(plot_cube(grp, type = "l", line_connect = lc))
    
  }

  # Mixed group sizes still work (default = geometry by size; explicit type = uniform):
  mix <- list("red", c("gold", "navy"), c("red", "green", "blue"))
  
  expect_no_error(plot_cube(mix))                  # point + line + plane (by size)
  expect_no_error(plot_cube(mix, type = "l"))      # point + 2 lines

})


# Input checks and messages ----------

test_that("plot_cube() rejects missing and invalid colors", {

  expect_error(plot_cube(NA), "at least 1")
  expect_error(plot_cube(c("red", "no_such_color")), "Invalid color")

})


test_that("plot_cube() reports invalid or ignored options", {

  expect_message(plot_cube(pal_seeblau, type = "zigzag"), "Invalid 'type'")
  expect_message(plot_cube(list(pal_seeblau, pal_pinky), type = "box"), "not supported for grouped")
  expect_message(plot_cube(pal_seeblau, type = "l", line_connect = "zigzag"), "Invalid 'line_connect'")
  expect_message(plot_cube(c("red", "blue"), type = "plane"), "requires >= 3 colors")
  expect_message(plot_cube(c("red"), type = "plane"), "requires >= 3 colors")
  expect_message(plot_cube(pal_seeblau, type = "plane"), "non-planar")

})


# Geometry options ----------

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
  expect_message(plot_cube(pal_unikn, type = "box", col_brd = "black", n_boxes = 10), "lwd_brd = 1")
  expect_no_error(plot_cube(c("black", "white"), type = "box", shade = TRUE, theta = 0, phi = 0))

})


test_that("plot_cube() splits the cube frame into back/front layers at any angle", {

  # The near corner (and thus which edges / face grid draw on top) varies with theta/phi;
  # exercise several views (and grid on/off) to cover all front/back-layer code paths:
  
  for (th in c(-30, 0, 30, 150)) {
    
    for (ph in c(0, 15, 40)) {

      expect_no_error(plot_cube(pal_unikn, type = "box", n_boxes = 10, theta = th, phi = ph))
      expect_no_error(plot_cube(pal_unikn, type = "box", grid = TRUE,  theta = th, phi = ph))

    }
    
  }

})


# Points, labels, shadows, and reference lines ----------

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


test_that("plot_cube() accepts axis-plane names for 'shadows' faces", {

  for (sh in list("RG", "GR", "RB", "BR", "GB", "BG",   # any order / case
                  "rg", c("RG", "GB"), c("rb", "side"))) {

    expect_no_error(plot_cube(pal_seeblau, shadows = sh))

  }

  # An invalid 'shadows' value is tolerated, with a message:
  expect_message(plot_cube(pal_seeblau, shadows = "xy"), "Ignoring invalid")
  expect_message(plot_cube(pal_seeblau, shadows = "RR"), "Ignoring invalid")
  expect_no_error(suppressMessages(plot_cube(pal_seeblau, shadows = c("RG", "xy"))))  # valid + invalid

})


test_that("plot_cube() casts shadow lines when points are linked by lines", {

  expect_no_error(plot_cube(pal_seeblau, type = "l", shadows = "all"))           # flat path
  expect_no_error(plot_cube(pal_seeblau, type = "b", shadows = "floor"))         # path + points
  expect_no_error(plot_cube(pal_seeblau, type = "l", shadows = "all", col_shadow = NA))  # gradient shadow lines
  expect_no_error(plot_cube(pal_pinky, type = "l", shadows = "all", line_connect = "all"))

  expect_no_error(plot_cube(list(pal_seeblau, pal_pinky), type = "l", shadows = "all"))  # grouped lines
  expect_no_error(plot_cube(list(Seeblau, c(Pinky, Seegruen),                   # auto: a 2-color line casts a shadow,
                                 c("red", "green", "blue")),                    # the 3-color plane does not
                            type = "auto", shadows = "all"))

})


# Cube, grid, and axis options ----------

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


test_that("plot_cube(type = 'auto') draws groups of 4+ colors as paths (not planes)", {

  expect_no_error(plot_cube(list(pal_seegruen, pal_bordeaux), type = "auto"))                    # 2 palette paths
  expect_no_error(plot_cube(list(pal_seegruen, pal_bordeaux), type = "auto", shadows = "floor")) # with path shadows
  expect_no_error(plot_cube(list("tomato", c("black", "white"), c("cyan", "magenta", "yellow"),
                                 pal_seeblau), type = "auto"))                                    # point, line, plane, path

})


test_that("plot_cube() supports col_bg, col_brd, and lwd_brd (as seecol() and plot_swatch())", {

  expect_no_error(plot_cube(pal_seeblau, col_bg = "grey90"))                       # background
  expect_no_error(plot_cube(pal_seeblau, col_brd = "white", lwd_brd = 3))          # point borders
  expect_message(plot_cube(pal_seeblau, pch = 16, lwd_brd = 1), "automatic")        # non-fillable symbols
  expect_message(plot_cube(pal_unikn, type = "box", lwd_brd = 2), "automatic")      # box edges (auto colors)
  expect_no_error(plot_cube(pal_unikn, type = "box", col_brd = "black", lwd_brd = .5))

  # The background is restored after plotting:
  bg0 <- par("bg")
  plot_cube(pal_seeblau, col_bg = "black")
  expect_equal(par("bg"), bg0)

})


test_that("seecol(cube = TRUE) passes col_bg, col_brd, and lwd_brd on to plot_cube()", {

  expect_no_error(seecol(pal_seeblau, cube = TRUE, col_bg = "grey90"))
  expect_message(seecol(pal_seeblau, cube = TRUE, col_brd = "white"), "lwd_brd")  # (seecol's interplay rule)
  expect_no_error(seecol(pal_seeblau, cube = list(col_brd = "black", lwd_brd = 2), col_brd = "white", lwd_brd = 1))

})


test_that("plot_cube() accepts the names of palettes", {

  # Get the colors of points drawn:
  bgs <- NULL
  local_mocked_bindings(points = function(..., bg = NA) { bgs <<- c(bgs, bg) }, .package = "graphics")

  get_bgs <- function(...) { bgs <<- NULL; plot_cube(..., show_corners = FALSE); bgs }

  p_1 <- get_bgs(pal_seeblau)
  p_2 <- get_bgs(list(pal_seeblau, pal_peach))
  expect_length(p_1, 5)
  expect_length(p_2, 10)

  # A single name (with or without "pal_", or as a variable):
  v <- "seeblau"
  expect_equal(get_bgs("seeblau"), p_1)
  expect_equal(get_bgs("pal_seeblau"), p_1)
  expect_equal(get_bgs(v), p_1)

  # Names in vectors (dropping NA) and lists:
  expect_length(get_bgs(c("seeblau", "red", NA)), 6)
  expect_equal(get_bgs(list("seeblau", "peach")), p_2)
  expect_equal(get_bgs(list("seeblau", pal_peach)), p_2)

  # Unknown names are still reported:
  expect_error(plot_cube("seeblua"), "Invalid color\\(s\\): seeblua")

})


## eof. ----------
