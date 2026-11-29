## test-17-plot_demo.R | unikn
## ---------------------------

# Basic tests for the demo plots and demopal() ----------------------------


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


## eof. ------------------------------------------
