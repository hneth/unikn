## test-21-plot_themes.R | unikn
## -----------------------------

# Basic tests for the ggplot2 themes --------------------------------------
# (theme_unikn, theme_grau, theme_bwkn, theme_minikn)


test_that("the unikn themes return ggplot2 theme objects", {

  expect_true(inherits(theme_unikn(),  "theme"))
  expect_true(inherits(theme_grau(),   "theme"))
  expect_true(inherits(theme_bwkn(),   "theme"))
  expect_true(inherits(theme_minikn(), "theme"))

})


test_that("the unikn themes are also gg objects (usable with ggplot2)", {

  expect_true(inherits(theme_unikn(),  "gg"))
  expect_true(inherits(theme_minikn(), "gg"))

})


## eof. ------------------------------------------
