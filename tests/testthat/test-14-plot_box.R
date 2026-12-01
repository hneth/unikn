## test-14-plot_box.R | unikn
## --------------------------

# Basic tests for plot_box() ----------------------------------------------


test_that("plot_box() runs without error", {

  expect_no_error(plot_box(Seeblau))
  
  expect_no_error(plot_box("green4", cross = FALSE))
  
  expect_no_error(plot_box("gold", box_dim = c(5, 5, 10, 10), x_cex = 1, x_dis = 0, 
                           x_col = "blue3", x_lwd = 2, grid = TRUE))

})


## eof. ------------------------------------------
