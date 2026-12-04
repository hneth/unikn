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


# E. Layout options of the wrappers ----------

test_that("mark(), uline(), and post() accept x_layout and new_plot options", {

  for (xl in list("left", "center", "right", .05)) {
    expect_no_error(suppressMessages(mark(labels = c("A", "BB"), x_layout = xl, new_plot = "blank")))
    expect_no_error(suppressMessages(uline(labels = c("A", "BB"), x_layout = xl, new_plot = "blank")))
    expect_no_error(suppressMessages(post(labels = c("A", "BB"), x_layout = xl, new_plot = "xbox")))
  }

})


test_that("mark() handles 3+ labels with a numeric or 'left' x_layout", {

  # (Bug fix: a length > 1 x_layout in an '&&' condition used to throw an error)
  expect_no_error(mark(labels = c("A", "B", "C"), x_layout = "left", new_plot = "blank"))
  expect_no_error(mark(labels = c("A", "B", "C"), x_layout = .1,     new_plot = "blank"))

  # Step-wise marks without a given x_layout still yield a hint:
  expect_message(mark(labels = c("A", "B", "C"), x = c(.1, .2, .3), new_plot = "blank"), "Step-wise")

})


## eof. ------------------------------------------
