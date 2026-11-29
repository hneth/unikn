## test-04-color_def_1.R | unikn
## -----------------------------

# Tests for the color definitions of color_def_1.R ------------------------
# (preferred named colors and base color palettes)


# A. Preferred named colors (identity) ----------

test_that("the preferred unikn colors have their defined HEX values", {

  expect_equal(unname(Seeblau),     "#59C7EB")
  expect_equal(unname(Pinky),       "#E0607E")
  expect_equal(unname(Signal),      "#EFDC60")
  expect_equal(unname(Peach),       "#FEA090")
  expect_equal(unname(Petrol),      "#077187")
  expect_equal(unname(Seegruen),    "#0A9086")
  expect_equal(unname(Grau),        "#9AA0A7")
  expect_equal(unname(Karpfenblau), "#3E5496")
  expect_equal(unname(Bordeaux),    "#8E2043")

})


test_that("each preferred color matches its palette element", {

  expect_equal(unname(Seeblau), unname(pal_seeblau[[3]]))   # seeblau3
  expect_equal(unname(Pinky),   unname(pal_pinky[[4]]))     # pinky4
  expect_equal(unname(Signal),  unname(pal_signal[[2]]))    # signal2

})


# B. Base color palettes (identity) ----------

test_that("pal_seeblau is a 5-color data frame with the defined names and values", {

  expect_true(is.data.frame(pal_seeblau))
  
  expect_length(pal_seeblau, 5)
  
  expect_equal(names(pal_seeblau),
               c("seeblau1", "seeblau2", "seeblau3", "seeblau4", "seeblau5"))
  
  expect_equal(unname(unlist(pal_seeblau)),
               c("#CCEEF9", "#A6E1F4", "#59C7EB", "#00A9E0", "#008ECE"))

})


test_that("the base color palettes have their defined lengths", {

  expect_length(pal_seeblau,     5)
  expect_length(pal_peach,       5)
  expect_length(pal_grau,        5)
  expect_length(pal_petrol,      5)
  expect_length(pal_seegruen,    5)
  expect_length(pal_karpfenblau, 5)
  expect_length(pal_pinky,       5)
  expect_length(pal_bordeaux,    5)
  expect_length(pal_signal,      3)

})


test_that("the base palettes contain only valid colors", {

  pals <- list(pal_seeblau, pal_peach, pal_grau, pal_petrol, pal_seegruen,
               pal_karpfenblau, pal_pinky, pal_bordeaux, pal_signal)

  for (p in pals) {
    
    expect_silent(grDevices::col2rgb(unlist(p)))
    
  }

})


# C. Palette collections ----------

test_that("all_pals lists existing palette objects", {

  expect_type(all_pals, "character")
  expect_gt(length(all_pals), 0)
  expect_true(all(vapply(all_pals, exists, logical(1))))

})


## eof. ------------------------------------------
