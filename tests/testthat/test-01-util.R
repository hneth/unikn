## test-01-util.R | unikn
## ----------------------

# Tests for the utility functions of util.R -------------------------------
# (add_quotes, monotonic, set_seed, url_unikn)


# A. add_quotes() ----------

test_that("add_quotes() wraps a string in quotation marks", {

  q <- add_quotes("a")

  expect_equal(nchar(q), 3)   # opening quote + "a" + closing quote
  expect_match(q, "a")
  expect_false(identical(q, "a"))

})


# B. monotonic() ----------

test_that("monotonic() detects monotonic sequences", {

  expect_true(monotonic(1:3))
  expect_true(monotonic(c(3, 2, 1)))
  expect_false(monotonic(c(1, 3, 2)))

})


# C. set_seed() ----------

test_that("set_seed() returns the seed and makes results reproducible", {

  expect_equal(set_seed(42), 42)

  set_seed(1); a <- runif(3)
  set_seed(1); b <- runif(3)
  expect_equal(a, b)

})


# D. url_unikn() ----------

test_that("url_unikn() strips the protocol / www prefix", {

  u <- url_unikn("https://www.uni-konstanz.de/")

  expect_type(u, "character")
  expect_match(u, "uni-konstanz.de")
  expect_false(grepl("http|www", u))

})


## eof. ------------------------------------------
