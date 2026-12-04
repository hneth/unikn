## test-05-color_def_2.R | unikn
## -----------------------------

# Tests for the color definitions of color_def_2.R ------------------------
# (combined uni.kn color palettes)


# A. Combined unikn palettes (identity) ----------

test_that("the combined unikn palettes have their defined lengths", {

  expect_length(pal_unikn,       11)
  expect_length(pal_unikn_pref,   9)
  expect_length(pal_unikn_light, 10)
  expect_length(pal_unikn_dark,  10)
  expect_length(pal_unikn_pair,  16)

})


test_that("pal_unikn is a data frame spanning seeblau to black", {

  expect_true(is.data.frame(pal_unikn))
  expect_equal(names(pal_unikn)[1],                   "seeblau5")
  expect_equal(names(pal_unikn)[length(pal_unikn)],   "black")

})


test_that("the combined palettes contain only valid colors", {

  pals <- list(pal_unikn, pal_unikn_pref, pal_unikn_light,
               pal_unikn_dark, pal_unikn_pair)

  for (p in pals) {
    expect_silent(grDevices::col2rgb(unlist(p)))
  }

})


# B. Consistency with base definitions ----------

test_that("pal_unikn includes the defined white and black poles", {

  cols <- toupper(unname(unlist(pal_unikn)))

  expect_true("#FFFFFF" %in% cols)   # white
  expect_true("#000000" %in% cols)   # black

})

test_that("pal_unikn_pair starts with the seeblau and pinky pairs", {

  expect_equal(names(pal_unikn_pair)[1:4], c("seeblau5", "seeblau3", "pinky4", "pinky2"))

})


## eof. ------------------------------------------
