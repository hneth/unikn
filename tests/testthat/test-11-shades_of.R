## test-11-shades_of.R | unikn
## ---------------------------

# Tests for shades_of() ---------------------------------------------------


test_that("shades_of(n) returns n colors", {

  expect_length(shades_of(5),                5)
  expect_length(shades_of(3, "red", "blue"), 3)

})


test_that("shades_of() spans from col_1 to col_n", {

  sh <- shades_of(5, "black", "white")

  expect_equal(toupper(sh[1]),          "#000000")
  
  expect_equal(toupper(sh[length(sh)]), "#FFFFFF")

})


test_that("shades_of(alpha =) adds transparency (8-digit HEX)", {

  expect_true(all(grepl("^#[0-9A-Fa-f]{8}$", shades_of(4, alpha = 0.5))))

})


## eof. ------------------------------------------
