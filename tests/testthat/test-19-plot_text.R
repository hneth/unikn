## test-19-plot_text.R | unikn
## ---------------------------

# Basic tests for plot_text() ---------------------------------------------


test_that("plot_text() runs without error", {

  expect_no_error(suppressMessages(plot_text("hi")))

  expect_no_error(suppressMessages(plot_text(c("one", "two", "three"))))

})


## eof. ------------------------------------------
