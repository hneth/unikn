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

  expect_no_error(post("hello", new_plot = "xbox")) # create new xbox
  
  expect_no_error(post("world!", y = .50, new_plot = "none"))  # add to same xbox

})


# D. heading() ----------

test_that("heading() runs without error", {

  expect_no_error(heading(c("Line 01", "Line 2", "Line 003"))) # no step-wise titles

})


test_that("heading() provides a message for step-wise titles", {
  
  expect_message(heading(c("Line 1", "Line 02", "Line 003")), "Step-wise titles are discouraged")
  
})


## eof. ------------------------------------------
