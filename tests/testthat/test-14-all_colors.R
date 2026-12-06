## test-13-all_colors.R | unikn
## ----------------------------

# Tests for all_colors() --------------------------------------------------


test_that("all_colors() returns a vector of valid colors", {

  ac_all <- all_colors()

  expect_type(ac_all, "character")
  
  expect_gt(length(ac_all), 100)
  
  expect_silent(grDevices::col2rgb(ac_all))

})


test_that("all_colors(distinct = FALSE) keeps (visual) duplicates", {

  expect_gte(length(all_colors(distinct = FALSE)),
             length(all_colors(distinct = TRUE)))

})


## eof. ------------------------------------------
