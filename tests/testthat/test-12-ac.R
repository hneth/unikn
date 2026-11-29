## test-12-ac.R | unikn
## --------------------

# Tests for ac() ----------------------------------------------------------


test_that("ac() adds an alpha channel (8-digit HEX)", {

  expect_equal(unname(ac("red", 0.5)), "#FF000080")
  expect_true(grepl("^#[0-9A-Fa-f]{8}$", ac("red")))  # default alpha = .50

})


test_that("ac() preserves length and applies per-color alpha values", {

  expect_length(ac(c("red", "blue"), 0.5), 2)
  expect_equal(unname(ac(c("red", "blue"), c(0.2, 0.8))),
               c("#FF000033", "#0000FFCC"))

})

## eof. ------------------------------------------
