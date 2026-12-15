## test-19-plot_demo.R
## unikn | 2026 12 15
## ------------------


# Basic tests for the demo plots and demopal() ----------


# A. Type-specific demo plots (return the plotted data) ----------

test_that("the demo-plot helpers run and return their data", {

  expect_s3_class(plot_ncurve(pal_unikn,  seed = 1), "data.frame")
  expect_s3_class(plot_polygon(pal_unikn, seed = 1), "data.frame")
  expect_s3_class(plot_scatter(pal_unikn, seed = 1), "data.frame")
  expect_s3_class(plot_shapes(pal_unikn,  seed = 1), "data.frame")
  expect_true(is.table(plot_table(pal_unikn, seed = 1)))
  expect_no_error(plot_bar(pal_unikn, seed = 1))

})


# B. demopal() wrapper ----------

test_that("demopal() runs for selected and random types", {

  expect_no_error(demopal(pal_petrol, type = 1,        seed = 1))
  expect_no_error(demopal(pal_unikn,  type = "shapes", seed = 1))
  expect_no_error(demopal(pal_unikn,  type = NA,       seed = 1))  # random type

})


test_that("demopal(type = 'all') plots every type in a grid", {

  out <- demopal(pal_unikn, type = "all", seed = 1)

  expect_type(out, "list")
  
  expect_length(out, 6)   # bar, curve, mosaic, polygon, scatter, shapes

})


test_that("demopal() with several types shows 1 shared subtitle (custom, default, or hidden)", {

  out <- demopal(pal_unikn, type = c("bar", "curve"), sub = "My subtitle", seed = 1)
  expect_named(out, c("bar", "curve"))

  expect_silent(demopal(pal_unikn, type = c("mosaic", "shapes"), seed = 1))
  expect_silent(demopal(pal_unikn, type = c("bar", "scatter"), col_par = NA, seed = 1))

})


# C. Options of the demo-plot helpers ----------

test_that("plot_bar() runs for all combinations of beside, horiz, and as_prop", {

  for (bs in c(TRUE, FALSE)) {
    
    for (hz in c(TRUE, FALSE)) {
      
      for (ap in c(TRUE, FALSE)) {
        
        expect_no_error(plot_bar(pal_seeblau, beside = bs, horiz = hz, as_prop = ap, seed = 1))
        
      }
      
    }
    
  }

})


test_that("the demo-plot helpers accept a col_par color", {

  expect_no_error(plot_bar(pal_seeblau,     col_par = "black", seed = 1))
  expect_no_error(plot_ncurve(pal_seeblau,  col_par = "black", seed = 1))
  expect_no_error(plot_table(pal_seeblau,   col_par = "black", seed = 1))
  expect_no_error(plot_polygon(pal_seeblau, col_par = "black", seed = 1))
  expect_no_error(plot_scatter(pal_seeblau, col_par = "black", seed = 1))
  expect_no_error(plot_shapes(pal_seeblau,  col_par = "black", seed = 1))

})


test_that("plot_shapes() handles all label types and positions", {

  lbls <- list(NA, "no", "names", "name", "hex", "rgb",
               c("names", "hex", "rgb"), c("A", "B"))

  for (lb in lbls) {
    
    for (lp in c("below", "center")) {
      
      expect_no_error(plot_shapes(pal_seeblau, labels = lb, label_pos = lp, seed = 1))
      
    }
    
  }

  # Unnamed colors: Name labels fall back to HEX values:
  expect_no_error(plot_shapes(c("red", "gold", "blue"), labels = "names"))
  expect_no_error(plot_shapes(usecol(pal_unikn, n = 30), labels = c("names", "rgb")))

})


test_that("plot_shapes() handles all color orders", {

  for (od in list("keep", "original", "shuffle", "random", "rev", "reverse",
                  TRUE, FALSE, c(5, 3, 1), 99)) {
    expect_no_error(plot_shapes(pal_seeblau, order = od, seed = 1))
  }

  expect_message(plot_shapes(pal_seeblau, order = "sideways"), "Unknown 'order'")

})


test_that("plot_shapes() accepts n, cex, and pch", {

  expect_no_error(plot_shapes(pal_seeblau, n = 3, seed = 1))
  expect_no_error(plot_shapes(pal_seeblau, cex = 4, pch = 22))

})


test_that("demopal() resolves palettes by name and reports invalid types", {

  expect_no_error(demopal("pal_petrol", type = "bar"))
  expect_no_error(demopal("red", type = "bar"))  # a single color (not a palette name)
  expect_no_error(demopal(c(rev(pal_pinky), pal_seeblau, pal_peach, pal_petrol), type = "shapes"))
  expect_true(is.na(demopal(NA)))

  expect_message(demopal(type = "no_such_type", seed = 1), "is not in")
  expect_message(demopal(type = 99, seed = 1), "is not in 1:6")

})


# D. Targeted tests (for otherwise missed branches) ----------

test_that("the demo-plot helpers make col_par transparent (for alpha < 1)", {

  expect_no_error(plot_bar(pal_seeblau,     col_par = "black", alpha = .5, seed = 1))
  expect_no_error(plot_table(pal_seeblau,   col_par = "black", alpha = .5, seed = 1))
  expect_no_error(plot_polygon(pal_seeblau, col_par = "black", alpha = .5, seed = 1))
  expect_no_error(plot_shapes(pal_seeblau,  col_par = "black", alpha = .5, seed = 1))

})


test_that("plot_table() and plot_polygon() handle a single color", {

  expect_no_error(plot_table("gold", seed = 1))
  expect_no_error(plot_polygon("gold", seed = 1))

})


# E. Symbols, shape numbers, and icon arrays in plot_shapes() ----------

test_that("plot_shapes(pch = NA) uses 1 random fillable symbol (reproducibly)", {

  x <- plot_shapes(pal_seeblau, seed = 1)
  
  expect_length(unique(x$pch), 1)
  expect_true(x$pch[1] %in% 21:25)
  expect_equal(plot_shapes(pal_seeblau, seed = 1)$pch, x$pch)  # same seed, same symbol

  y <- plot_shapes(pal_unikn, pch = 21:25)  # given symbols are recycled
  
  expect_equal(y$pch, rep(21:25, length.out = length(pal_unikn)))
  expect_no_error(plot_shapes(pal_seeblau, pch = 16))  # a non-fillable symbol

})


test_that("plot_shapes(n =) draws n shapes per color, and n = NA an icon array", {

  expect_equal(nrow(plot_shapes(pal_seeblau)), 5)               # n = 1 (default)
  expect_equal(nrow(plot_shapes(pal_seeblau, n = 3)), 15)       # 3 per color
  
  ia <- plot_shapes(pal_seeblau, n = NA)                        # icon array: 5 x 5
  
  expect_equal(nrow(ia), 25)
  expect_equal(length(unique(ia$x)), 5)                         # a square grid
  expect_equal(nrow(plot_shapes(pal_seeblau, n = "square")), 25)

  # Icon array rows show 1 color each (unless shuffled):
  expect_true(all(tapply(ia$col, ia$y, function(v) length(unique(v))) == 1))
  
  sh <- plot_shapes(pal_seeblau, n = NA, order = "shuffle", seed = 2)
  
  expect_equal(sort(table(sh$col)), sort(table(ia$col)))        # same colors, shuffled positions

})


test_that("plot_shapes() caps the total number of shapes", {

  expect_lte(nrow(plot_shapes(pal_unikn, n = 500)), 400)
  expect_lte(nrow(plot_shapes(usecol(pal_unikn, n = 30), n = NA)), 400)

})


test_that("plot_shapes() labels only the first shape of each color (for n > 1)", {

  expect_no_error(plot_shapes(pal_seeblau, n = NA, labels = "names"))
  expect_no_error(plot_shapes(pal_seeblau, n = NA, order = "shuffle", labels = "hex", label_pos = "center"))
  expect_no_error(plot_shapes(pal_unikn_pref, pch = 24, labels = "names", label_pos = "center"))

})


## eof. ------------------------------------------
