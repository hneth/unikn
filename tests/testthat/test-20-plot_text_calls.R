## test-20-plot_text_calls.R | unikn
## ---------------------------------

# Basic tests for mark(), uline(), post(), and heading() ------------------


# A. mark() ----------

test_that("mark() runs without error", {

  expect_no_error(mark("hi"))

})


# B. uline() ----------

test_that("uline() runs without error", {

  expect_no_error(uline("hi"))

})


# C. post() ----------

test_that("post() runs without error", {

  expect_no_error(post("hi"))

})


# D. heading() ----------

test_that("heading() runs without error", {

  expect_no_error(heading(c("Line 1", "Line 2", "Line 3")))

})


## eof. ------------------------------------------
