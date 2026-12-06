## test-19-plot_text.R | unikn
## ---------------------------

# Basic tests for plot_text() ---------------------------------------------


test_that("plot_text() runs without error", {

  expect_no_error(suppressMessages(plot_text("hi")))

  expect_no_error(suppressMessages(plot_text(c("one", "two", "three"))))

})


# Layout options ----------------------------------------------------------

test_that("plot_text() handles all x_layout options (with and without mark)", {

  lbls <- c("One", "Two", "Three")

  for (mk in c(FALSE, TRUE)) {

    for (xl in list("left", "center", "right", .1, c(.1, .2), c(.1, .2, .3, .4))) {
      expect_no_error(suppressMessages(
        plot_text(labels = lbls, x = .2, x_layout = xl, mark = mk, new_plot = "blank")))
      expect_no_error(suppressMessages(
        plot_text(labels = lbls, x = NA, x_layout = xl, mark = mk, new_plot = "blank")))
    }
  }

})


test_that("plot_text() handles pos, padding, and recycled cex/font values", {

  for (p in 1:4) {
    expect_no_error(suppressMessages(plot_text(labels = "Text", pos = p, new_plot = "blank")))
  }
  expect_message(plot_text(labels = "Text", pos = 5, new_plot = "blank"), "Invalid pos")

  expect_no_error(plot_text(labels = "Text", mark = TRUE, padding = .5, new_plot = "blank"))
  expect_no_error(plot_text(labels = "Text", mark = TRUE, padding = c(.5, .2), new_plot = "blank"))
  expect_no_error(plot_text(labels = c("A", "B", "C"), cex = c(1, 2), font = c(1, 2), new_plot = "blank"))
  expect_no_error(plot_text(labels = "A", cex = c(1, 2), font = c(1, 2), new_plot = "blank"))
  expect_no_error(plot_text(labels = c("A", "B"), x = c(.1, .4), y = NA, mark = TRUE, new_plot = "blank"))
  expect_no_error(plot_text(labels = c("A", "B", "C"), y = NULL, new_plot = "blank"))

})


test_that("plot_text() handles all new_plot types and plot options", {

  for (np in c("blank", "empty", "slide", "frame", "xbox", "box", "none", "no", NA)) {
    expect_no_error(suppressMessages(plot_text(labels = "Text", new_plot = np)))
  }

  for (np in c("blank", "slide", "xbox")) {
    expect_no_error(plot_text(labels = "Text", new_plot = np, col_bg_plot = "gold"))
  }

  expect_message(plot_text(labels = "Text", new_plot = "bogus"), "Unknown new_plot")

  expect_no_error(plot_text(labels = "Text", new_plot = "blank",
                            mar_all = 1, oma_all = 0, grid = TRUE))

  expect_message(plot_text(labels = "Text", y = 2, new_plot = "blank"), "beyond current plot")

})


## eof. ------------------------------------------
