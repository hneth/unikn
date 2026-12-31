## util_plot.R | unikn
## spds | uni.kn | 2026 12 31
## ---------------------------

# Plot-related utility functions (mostly for internal use, not exported).


# Utility functions for plotting: -------- 


# - plot_axes: Check whether axes are desired: ------

# Goal: In demopal() plots: Hide axes when col_par has been set to NA:
# Return: Boolean/logical value.

plot_axes <- function(col_par){
  
  if (!is.null(col_par) && is.na(col_par)) { # if col_par has been set to NA: 
    
    FALSE  # w/o axes 
    
  } else {
    
    TRUE # default
    
  }
  
} # plot_axes().


# - plot_col: Plot a vector of colors (as circles or rectangles) -------

plot_col <- function(x,         # a *vector* of colors to be plotted. 
                     ypos = 1,  # position on y axis. 
                     shape = "rect",
                     xlen = 1, ylen = 1, 
                     distance = 0,     # distance between shapes (to be subtracted from size). 
                     plot.new = TRUE,  # TODO: Set to FALSE once done! 
                     ...               # other graphics parameters (e.g., lwd)
) {
  
  # 1. Handle inputs: -----
  
  # Key parameters:
  len_x <- length(x)  # length of vector x (i.e., nr. of colors to plot)
  
  # Should a new plot be created? 
  if (plot.new) {
    
    if (distance > 0) {
      xlim <- c(0 - distance * len_x, len_x * (1 + distance))
    } else {
      xlim <- c(0, len_x)
    }
    
    plot(x = 0, type = "n", xlim = xlim, ylim = c(0, 2))  # create an empty plot.
    
  } else {
    
    # Check for graphic device: 
    if (dev.cur() == 1) {
      stop("No graphic device to be plotted on.  Please open a plot or set plot.new to 'TRUE'.")
    }
    
  }
  
  
  # 2. Position parameters: -----
  
  # Shape centers:
  # ToDo: Allow scaling shape widths to fill a FIXED total width 
  #       (e.g., each shape with a width of 10/len_x).

  xpos <- 1:len_x * xlen - (0.5 * xlen)
    # was: xpos <- (1:len_x) - 0.5  # subtracting 0.5 assumes a shape width of 1.
    # xpos = c(2.5/2, 2.5/2 + 5/2)  # example 2 vs. 5.
  
  if (shape == "circle") { xpos <- (1:len_x) - 0.5 }
  
  # Adjust xpos by distance:
  mid <- mean(xpos)  # get midpoint. 
  add <- cumsum(rep(distance/len_x, sum(xpos < mid - 0.0001)))  # values to be added to the 1st half 
    # Note: subtraction of a very small value may be necessary 
     # because some comparisons appear to suffer from imprecision of floats.
  sub <- add * (-1)                              # values to be subtracted from the 2nd half 
  xpos <- xpos + if (len_x %% 2 == 0) {c(rev(sub), add)} else  # even numbers: no center position needed
  {c(rev(sub), 0, add)}                                        # odd numbers: include a middle (0)
  
  # Recycle other constants (to len_x):
  ypos <- rep(ypos, length.out = len_x) 
  xlen <- rep(xlen, length.out = len_x)
  ylen <- rep(ylen, length.out = len_x)
  
  
  # 3. Plot shapes: ------ 
  plot_shape(pos_x = xpos,  # x positions of the shapes. 
             pos_y = ypos,  # position in y dimension (given). 
             xlen = xlen, ylen = ylen,  # length of the axes. 
             col_fill = unlist(x),  # filling color. 
             shape = shape,  # shape parameter. 
             ...  # graphics parameters (e.g., lwd)
  )
  
} # plot_col().



# - resolve_brd: Resolve the interplay of border color (col_brd) and border width (lwd_brd) ------
#              consistently for seecol(), plot_swatch(), and plot_cube():
#
# Rules (each correction is reported by a message):
# 1. An invalid lwd_brd (not a positive number) is ignored (lwd_brd = NULL).
# 2. Setting only col_brd uses lwd_brd = 1.
# 3. Setting only lwd_brd uses col_brd = col_default
#    (or automatic border colors, if col_default = NULL).
#
# Returns a list of the resolved col_brd and lwd_brd (each possibly NULL).

resolve_brd <- function(col_brd = NULL, lwd_brd = NULL, col_default = "white"){

  # 1. Invalid lwd_brd:
  if (!is.null(lwd_brd)) {

    if (is.numeric(lwd_brd) && length(lwd_brd) == 1 && !is.na(lwd_brd) && (lwd_brd <= 0)) {
      message("Setting (lwd_brd <= 0) is not allowed: Using lwd_brd = NULL.")
      lwd_brd <- NULL
    } else if (!is.numeric(lwd_brd) || length(lwd_brd) != 1 || is.na(lwd_brd)) {
      message("Invalid lwd_brd (must be a positive number): Using lwd_brd = NULL.")
      lwd_brd <- NULL
    }

  }

  # 2. Only col_brd set:
  if (!is.null(col_brd) && is.null(lwd_brd)) {
    message("Setting col_brd requires lwd_brd: Using lwd_brd = 1.")
    lwd_brd <- 1
  }

  # 3. Only lwd_brd set:
  if (!is.null(lwd_brd) && is.null(col_brd)) {

    if (is.null(col_default)) {
      message("Setting lwd_brd without col_brd: Using automatic border colors.")
    } else {
      message(paste0("Setting lwd_brd requires col_brd: Using col_brd = '", col_default, "'."))
      col_brd <- col_default
    }

  }

  list(col_brd = col_brd, lwd_brd = lwd_brd)

} # resolve_brd().

## Check:
# resolve_brd()                          # (NULL, NULL)
# resolve_brd(col_brd = "black")         # lwd_brd = 1
# resolve_brd(lwd_brd = 2)               # col_brd = "white"
# resolve_brd(lwd_brd = 2, col_default = NULL)  # automatic colors
# resolve_brd(lwd_brd = 0)               # lwd_brd = NULL


# - plot_exists: Check whether a plot exists ------ 

plot_exists <- function(){
  
  if (is.null(dev.list())) {FALSE} else {TRUE}
  
} # plot_exists().



# - map_xy: Flip and/or rotate xy-coordinates (within a box) ------ 

# Goal: Change the orientation of a plot by mapping the coordinates (x, y) of a box (xlim, ylim) 
#       to those of the flipped and/or rotated box, BEFORE plotting them.  
#       (Base R plots cannot be rotated after plotting.) 
# - flip:   Swap rows and columns (keeping the top left corner)? 
# - rotate: Rotate (counterclockwise) by a multiple of 90 degrees (after any flipping).
# Note: If the orientation swaps the axes (see swap_xy()), xlim and ylim are swapped as well.

swap_xy <- function(rotate = 0, flip = FALSE) { isTRUE(flip) != (rotate %% 180 != 0) }

map_xy <- function(x, y, rotate = 0, flip = FALSE, xlim = c(0, 1), ylim = c(0, 1)) {
  
  rot <- rotate %% 360
  
  if (!(rot %in% c(0, 90, 180, 270))) { stop("'rotate' must be a multiple of 90 (degrees).", call. = FALSE) }
  if ((rot == 0) && !flip) { return(list(x = x, y = y)) }  # as is
  
  # Relative positions (in the unit square):
  u <- (x - xlim[1]) / (xlim[2] - xlim[1])
  v <- (y - ylim[1]) / (ylim[2] - ylim[1])
  
  if (flip) { u_0 <- u;  u <- 1 - v;  v <- 1 - u_0 }
  
  p <- switch(as.character(rot),
              "0"   = list(u, v),
              "90"  = list(1 - v, u),
              "180" = list(1 - u, 1 - v),
              "270" = list(v, 1 - u))
  
  if (swap_xy(rotate, flip)) { x_0 <- xlim;  xlim <- ylim;  ylim <- x_0 }
  
  list(x = xlim[1] + p[[1]] * (xlim[2] - xlim[1]),
       y = ylim[1] + p[[2]] * (ylim[2] - ylim[1]))
  
} # map_xy().

## Check:
# map_xy(0, 1)                 # top left corner
# map_xy(0, 1, rotate = 90)    # bottom left
# map_xy(0, 1, rotate = -90)   # top right
# map_xy(0, 1, flip = TRUE)    # top left (but rows become columns)



# - plot_grid: Plot a grid of points (to position objects) ------ 

plot_grid <- function(col = grey(0, .50)){
  
  if (dev.cur() == 1) {  # no graphics device open (null device)
    
    message("No existing plot: Please plot something first...")  
    
  } else {
    
    # Determine dimensions of current plot: ---- 
    
    dim_plot <- par("usr")  # Note added 4% margin if par("xaxs") == "r"
    
    x_min <- dim_plot[1] 
    x_max <- dim_plot[2]
    y_min <- dim_plot[3]
    y_max <- dim_plot[4]
    
    x_dim <- abs(x_max - x_min)  # dimensions
    y_dim <- abs(y_max - y_min)
    
    # max values in figure range (excluding axes):
    if (x_min < 0){
      x_top <- x_min + x_max
    } else {
      x_top <- x_max
    }
    
    if (y_min < 0){
      y_top <- y_min + y_max
    } else {
      y_top <- y_max
    }
    
    # Add default grid: ---- 
    
    grid(col = col)
    
    # Mark extreme points: ---- 
    
    # (a) overall (far corners):
    points(x_min, y_min, pch = 15, col = col, cex = 1)  # bot left
    points(x_max, y_min, pch = 15, col = col, cex = 1)  # bot right
    points(x_min, y_max, pch = 15, col = col, cex = 1)  # top left 
    points(x_max, y_max, pch = 15, col = col, cex = 1)  # top right    
    
    # (b) figure:
    points(0,     0,     pch = 1, col = col, cex = 2)  # plot origin
    points(x_top, y_top, pch = 0, col = col, cex = 2)  # plot max
    
    
    # Plot a grid of points: ---- 
    
    # Parameters: 
    x_dig <- nchar(as.integer(x_dim))  # N of digits
    y_dig <- nchar(as.integer(y_dim)) 
    
    min_dig <- min(x_dig, y_dig)
    max_dig <- max(x_dig, y_dig)
    
    stepsize <- 10^(min_dig - 1)  # use min (to plot points even when dimension differ in order of magnitude)
    
    grid_x <- rep(seq(0, x_top, by = stepsize), times = length(seq(0, y_top, by = stepsize)))  # x/horizontal
    grid_y <- rep(seq(0, y_top, by = stepsize), each =  length(seq(0, x_top, by = stepsize)))  # y/vertical
    
    # Plot points: 
    points(grid_x, grid_y, pch = 3, col = col, cex = 3/4)
    
  }
  
} # plot_grid().

## Check: 
# # Defaults: 
# plot.new()
# plot_grid()
# 
# # Larger plot:
# plot(x = 0, y = 0, type = "n", xlim = c(0, 1000), ylim = c(0, 500))
# plot_grid(col = "red")
# 
# # Dimensions differ by order of magnitude:
# plot(x = 0, y = 0, type = "n", xlim = c(0, 100), ylim = c(0, 10))
# plot_grid(col = "steelblue")



# - plot_mar: Set plotting margins ------

plot_mar <- function(mar_all = 0, oma_all = 0){
  
  # Record graphical parameters (par):
  opar <- par(no.readonly = TRUE)  # all par settings that can be changed.
  on.exit(par(opar)) # restore original settings
  
  ## Plotting area: ----- 
  
  ## Margins (in lines): 
  # mar_all <- 0  # all inner
  # oma_all <- 0  # all outer
  
  par(mar = c(0, 0, 0, 0) + mar_all)      # margins; default: par("mar") = 5.1 4.1 4.1 2.1.
  par(oma = c(0, 0, 0, 0) + oma_all)  # outer margins; default: par("oma") = 0 0 0 0.
  
  ## Plot:
  plot(0, 0, type = "p")
  grid()
  points(x = 0, y = 0, pch = 3, cex = 2, col = "forestgreen")
  text(x = 0, y = 0, labels = "Origin", cex = 1, font = 1, pos = 4, col = "firebrick")
  
  # Return:
  invisible()
  
} # plot_mar().

## Check:

# par("mar")  # => # 5.1 4.1 4.1 2.1 (default)
# par("oma")  # => # 0   0   0   0   (default)

## Outside of function:
# plot(0, 0, type = "p")
# grid()
# points(x = 0, y = 0, pch = 3, cex = 2, col = "forestgreen")
# text(x = 0, y = 0, labels = "Origin", cex = 1, font = 1, pos = 4, col = "firebrick")

## Inside of function:
# plot_mar()



# - plot_shape: Plot a shape in some color ------

plot_shape <- function(pos_x, pos_y,  # midpoint of shape  
                       col_fill,      # fill color  
                       col_brd = NA,
                       xlen = 1, ylen = 1,  # height of axis lengths  
                       shape = "rect",      # shape 
                       ...  # other graphics parameters (e.g., lwd): passed to symbols() 
) {
  
  # Prepare inputs for vectorized solution: -----
  
  len_max <- max(c(length(pos_y), length(pos_x)))  # get length of longer position vector. 
  
  # Recycle all vectors to length of longest vector:
  pos_x <- rep(pos_x, length.out = len_max)
  pos_y <- rep(pos_y, length.out = len_max)
  xlen  <- rep(xlen,  length.out = len_max)
  ylen  <- rep(ylen,  length.out = len_max)
  
  
  # Rectangles: ----- 
  
  if (shape == "rect") {
    
    symbols(x = pos_x, y = pos_y, 
            rectangles = cbind(xlen, ylen),  # as matrix: width and height of rectangles
            add = TRUE,
            inches = FALSE,  # use unit on x axis
            fg = col_brd,    # line color
            bg = col_fill,   # filling
            ...              # other graphics parameters (e.g., lwd)
    )
    
  }
  
  
  # Circles: ----- 
  
  if (shape == "circle") {
    
    symbols(x = pos_x, y = pos_y, 
            circles = xlen/2,  # as vector (only using xlen): radii of circles
            add = TRUE, 
            inches = FALSE,  # use unit on x axis 
            fg = col_brd,    # line color
            bg = col_fill,   # filling
            ...              # graphics parameters (e.g., lwd)
    )
    
  } 
  
} # plot_shape().




# - layout_y: Compute y-coordinates given y range, heights of objects, and layout_type options ------

layout_y <- function(y_top, y_bot, height_seq, layout_type) {
  
  y_out  <- NA  # initialize  
  N_lbls <- length(height_seq)
  
  # Handle inputs: ---- 
  
  # Treat layout_type == "flush" as special case of numeric layout_type (fixed distance of 0):
  if (!is.numeric(layout_type) && (layout_type == "flush")) {layout_type <- 0} 
  
  # Handle unknown layout_type: 
  if ( !is.numeric(layout_type) && 
       ( (layout_type != "even") ) ) {
    
    warning("Unknown layout_type: Using 'even' layout...")
    
    layout_type <- "even"
    
  }
  
  # (A) Numeric distance values: Space gaps by some given numeric value(s): ---- 
  
  if (is.numeric(layout_type)) {
    
    line_dist <- layout_type  #  some fixed line distance value(s) (constant or vector)
    # if (is.na(line_dist)) { line_dist <- .10 }  # some default value         
    
    ## OLD: 1 constant line_dist value:
    # line_dist_constant    <- line_dist[1]  # use 1st value as constant
    # line_distance_addends <- c(0, rep(line_dist_constant, (N_lbls - 1)))  # start with 0, N_lbls values overall
    # line_distance_cumsum  <- cumsum(line_distance_addends) 
    
    # NEW: 1 or more line_dist values: 
    # Recycle line_dist to a length of N_lbls (if necessary): 
    if (length(line_dist) < N_lbls){
      line_dist <- rep(line_dist, ceiling(N_lbls/length(line_dist)))[1:N_lbls]
    }
    line_distance_addends <- c(0, line_dist)[1:N_lbls]  # start with 0, N_lbls values overall
    
  } # if if (is.numeric(layout_type)) etc. 
  
  
  # (B) Compute equal distance values for "even" layout_type: ----   
  
  if (!is.numeric(layout_type) && (layout_type == "even")){
    
    # ## 1. Consider only (between) line distances (not line heights): ---- 
    # 
    # # Compute line_dist if NOT considering height_sum:
    # line_dist <- abs(y_top - y_bot) / (N_lbls - 0)  # evenly spaced across available space (from y_top to y_bot)
    # 
    # line_distance_addends  <- c(0, rep(line_dist, (N_lbls - 1)))  # start with 0, N_lbls values overall
    # line_distance_cumsum   <- cumsum(line_distance_addends) 
    # 
    # y_out <- (y_top - line_distance_cumsum)
    
    
    ## 2. Also incorporate line heights: ---- 
    
    # Compute line_dist when also considering height_sum:
    height_sum <- sum(height_seq)
    line_dist <- abs((y_top - y_bot) - height_sum) / (N_lbls - 1)  # evenly spaced across remaining space (after removing height_sum)
    
    line_distance_addends  <- c(0, rep(line_dist, (N_lbls - 1)))  # start with 0, N_lbls values overall
    
  } # if (layout_type == "even") etc. 
  
  
  # # (C) Flush layout: ----
  # 
  # # Note: layout_type == "flush" is no longer needed, as it is a special case of numeric 
  # #       layout_type = 0" (handled below): 
  # 
  # if (!is.numeric(layout_type) && (layout_type == "flush")){
  #   
  #   # Problem: Rectangles can vary in height (due to cex and font differences).
  #   # Solution: Desired distance between 2 rectangles A (current) and B (next) depends on both heights: 
  #   #           50% of A (current) + 50% of B (next):
  #   
  #   next_height <- c(height_seq[2:N_lbls], 0)           # height of next rect
  #   y_dist <- (1/2 * height_seq) + (1/2 * next_height)  # desired distances in y direction
  #   cum_y_dist <- cumsum(y_dist)                              # cumulative distances in y direction
  #   act_y_dist <- c(0, cum_y_dist)[1:N_lbls]   # shift by 1: start with 0, drop final cum_y_dist
  #   
  #   y_out <- (y_top - act_y_dist)
  #   
  # } # if (layout_type == "flush") etc.   
  
  
  line_distance_cumsum  <- cumsum(line_distance_addends) 
  
  ## Account for different (text/rect) heights: 
  # Problem: Rectangles can vary in height (due to cex and font differences).
  # Solution: Desired distance between 2 rectangles A (current) and B (next) depends on both heights: 
  #           50% of A (current) + 50% of B (next):
  
  next_height <- c(height_seq[2:N_lbls], 0)           # height of next rect
  y_dist <- (1/2 * height_seq) + (1/2 * next_height)  # desired distances in y direction
  cum_y_dist <- cumsum(y_dist)                        # cumulative distances in y direction
  act_y_dist <- c(0, cum_y_dist)[1:N_lbls]   # shift by 1: start with 0, drop final cum_y_dist
  
  y_out <- (y_top - (line_distance_cumsum + act_y_dist))
  
  # print(paste0("y_out = ", y_out))  # 4debugging  
  
  # (D) Warn if lowest y is below y_bot: ----
  min_y_out <- min(y_out, na.rm = TRUE)
  
  # print(paste0("y_bot = ", y_bot))          # 4debugging
  # print(paste0("min_y_out = ", min_y_out))  # 4debugging
  
  if (min_y_out < y_bot) {
    message(paste0("Minimum y of layout is ", min_y_out, ", while y_bot = ", y_bot))
  }
  
  
  # (E) Output: ---- 
  
  return(y_out)
  
} # layout_y(). 

## Check:
# layout_y(y_top = 1, y_bot = 0, height_seq = rep(.10, 5), layout_type = "even")
#
# layout_y(y_top = 1, y_bot = 0, height_seq = rep(.10, 5), layout_type = "flush")
# layout_y(y_top = 1, y_bot = 0, height_seq = rep(.30, 5), layout_type = "flush") # see message 
#
# layout_y(y_top = 1, y_bot = 0, height_seq = rep(.10, 5), layout_type = .25) # fixed steps as constant
# layout_y(y_top = 1, y_bot = 0, height_seq = rep(.10, 5), layout_type = c(.2, .3)) # fixed steps as vector (is recycled)
# layout_y(y_top = 1, y_bot = 0, height_seq = rep(.10, 5), layout_type = c(.1, .2, .3, .4)) # fixed steps as vector (is recycled)
# layout_y(y_top = 1, y_bot = 0, height_seq = rep(.10, 5), layout_type = c(.1, .2, .3, .4, 99)) # fixed steps as vector (additional value ignored) 
#
# layout_y(y_top = 1, y_bot = 0, height_seq = rep(.10, 5), layout_type = "odd")  # warning and return 0.



# - plot_panels_set() and plot_panels_reset(): Combine several plots (in a grid of panels) ------ 

# Goal: Arrange the next n_row x n_col plots on the same device (in panels, filled by row), 
#       add an overall title (main) and subtitle (sub), and then restore the original settings. 
# Note: Works with plots that only change and restore the 'par' settings they need 
#       (e.g., plot_swatch() and base R plots), but not (yet) with plots that restore 
#       all 'par' settings (e.g., seecol() and plot_cube()), as this resets the panel layout.

# Environment for storing the original settings (between set and reset): 
panels_env <- new.env(parent = emptyenv())


# - plot_panels_set: Set up a grid of n_row x n_col panels (with outer margins for titles) ------ 

plot_panels_set <- function(n_row = 1, n_col = 1,     # number of rows x columns
                            main = NULL, sub = NULL,  # overall title and subtitle (drawn by plot_panels_reset())
                            oma = NULL,               # outer margins (in lines; default: room for main and sub)
                            oma_add = 0,              # extra outer lines, recycled as c(bottom, left, top, right)
                            pad = 0,                  # extra padding (in lines) between the titles and the plot(s)
                            col_bg = NULL){           # background color (of the entire page; default: keep current)

  # Outer margins (in lines): Room for main (top) and sub (bottom):
  if (is.null(oma)){

    oma <- c(ifelse(is.null(sub), 0, 1.50), 0, ifelse(is.null(main), 0, 2.50), 0)

  }

  # Extra padding (in lines) between the titles and the plot(s), on the title sides:
  if (!is.null(sub))  { oma[1] <- oma[1] + pad }  # bottom
  if (!is.null(main)) { oma[3] <- oma[3] + pad }  # top

  # Extra outer lines (recycled as c(bottom, left, top, right)):
  oma <- oma + rep_len(oma_add, 4)

  # Store original settings (and titles/padding) for plot_panels_reset():
  panels_env$opar <- graphics::par(c("mfrow", "oma", "bg"))
  panels_env$main <- main
  panels_env$sub  <- sub
  panels_env$pad  <- pad

  graphics::par(mfrow = c(n_row, n_col), oma = oma)
  
  # Background color (drawn with the 1st panel; unname, as par() misreads a named 'bg'):
  if (!is.null(col_bg)) { graphics::par(bg = unname(unlist(col_bg))[1]) }
  
  invisible(panels_env$opar)
  
} # plot_panels_set().



# - plot_panels_reset: Add overall titles (to the current page) and restore original settings ------ 

plot_panels_reset <- function(main = NULL,     # main title
                              sub  = NULL,     # sub title (default: reserves room for titles)
                              pad  = NULL,     # padding between titles and plots (default: as set by plot_panels_set())
                              adj_main = .50,  # justification of main (0 = left, .50 = center, 1 = right)
                              adj_sub  = 1,    # justification of sub  (0 = left, .50 = center, 1 = right)
                              cex_main = 1.10,
                              cex_sub = .80,
                              col_main = grDevices::grey(.20, alpha = 1),
                              col_sub =  grDevices::grey(.60, alpha = 1),
                              font_main = 1,    # font face of main (1 = plain, 2 = bold, 3 = italic, 4 = bold-italic)
                              font_sub  = 1,    # font face of sub  (1 = plain, 2 = bold, 3 = italic, 4 = bold-italic)
                              family_main = "", # font family of main ("" = device default; e.g., "sans", "serif", "mono")
                              family_sub  = ""){# font family of sub  ("" = device default; e.g., "sans", "serif", "mono")

  if (is.null(panels_env$opar)){

    message("plot_panels_reset: No panels set (use plot_panels_set() first).")

    return(invisible(NULL))

  }

  if (is.null(main)) { main <- panels_env$main }

  if (is.null(sub))  { sub  <- panels_env$sub }

  if (is.null(pad))  { pad  <- panels_env$pad }

  if (is.null(pad))  { pad  <- 0 }  # fallback (if not stored by plot_panels_set())

  # Check whether a plot has actually been drawn (plot.new called) on the current page:
  # Note: A zero-ink mtext() probe succeeds only once a plot exists (an open device is not enough).
  plot_drawn <- tryCatch({ graphics::mtext("", side = 3, line = 0, outer = TRUE); TRUE },
                         error = function(e) FALSE)

  if (plot_drawn){

    # Overall titles (in outer margins of the current page; pad shifts them away from the plots):
    if (!is.null(main)) { graphics::mtext(main, side = 3, line = .75 + pad, outer = TRUE, adj = adj_main, font = font_main, family = family_main, cex = cex_main, col = col_main) }

    if (!is.null(sub))  { graphics::mtext(sub,  side = 1, line = .25 + pad, outer = TRUE, adj = adj_sub,  font = font_sub,  family = family_sub,  cex = cex_sub,  col = col_sub) }

  } else {  # called without a plot: skip titles, but still restore the previous options (below)

    message("plot_panels_reset: Called without a plot (restoring previous plotting options; no titles drawn).")

  }

  # Restore original settings (incl. background color, and clear stored state):
  opar <- panels_env$opar
  graphics::par(opar)
  rm(list = ls(panels_env), envir = panels_env)
  
  invisible(opar)
  
} # plot_panels_reset().


## Check:
# 
# # (1) A 4x4 grid:
# plot_panels_set(2, 2, main = "2x2 panels with swatch layouts", sub = "Colors of pal_unikn_pref",
#                 oma_add = c(3, 2, 3, 2), pad = 3)  # c(bottom, left, top, right))
# plot_swatch(pal_unikn_pref, layout = "tile", asp =  1)
# plot_swatch(pal_unikn_pref, layout = "line", asp = 10)
# plot_swatch(pal_unikn_pref, layout = "pie",   shape = NA)
# plot_swatch(pal_unikn_pref, layout = "donut", shape = NA)
# plot_panels_reset()
# 
# # (2) After reset:
# plot_swatch(pal_unikn_pref, layout = "tile", main = "A tile plot")
# 
# # (3) With a background color (restored by plot_panels_reset()):
# plot_panels_set(1, 2, main = "Two swatch panels", col_bg = pal_seeblau[[1]])
# plot_swatch(pal_unikn, layout = "tile")
# plot_swatch(pal_unikn, layout = "donut", shape = NA)
# plot_panels_reset()
#
# # (4) A single (1x1) panel (the default) with extra outer lines and title padding:
# plot_panels_set(main = "A panel", sub = "Colors of pal_unikn",
#                 oma_add = c(4, 2, 3, 2), pad = 3)  # c(bottom, left, top, right)
# plot_swatch(sample(pal_unikn, size = 49, replace = TRUE), layout = "tile", asp = 1)
# plot_panels_reset(font_main = 2, font_sub = 1, family_main = "mono", family_sub = "arial",  
#                   col_main = pal_seeblau[[5]], col_sub = pal_grau[[5]],  # title colors
#                   adj_main = .5, adj_sub = .5)  # title left, subtitle center



# - plot_panels_frame: Draw frames/lines around or inside a panel set ------

# Draws a frame (on the current page) in one or more regions of a panel set (as set by plot_panels_set()):
# "outer" (device edge, incl. captions), "inner" (around the panel block, excl. captions),
# "margin" (enclosing all panels, offset 'line' margin-line(s) into the outer margins; anchored by 'from'
# either outside the block ("inner", e.g. into an 'oma_add' band) or inside the device edge ("outer",
# surrounding the captions)), and/or "each" (the figure region of every panel/cell). To be called after
# the panels are drawn (and before plot_panels_reset(), which restores the layout).

plot_panels_frame <- function(which = "outer",    # frame(s) to draw: any of "outer", "inner", "margin", "each"
                              line = 1,           # 'margin' frame: offset (in lines); c(bottom, left, top, right), recycled
                              from = "inner",     # 'margin' frame anchor: "inner" (lines outside the block) or "outer" (lines inside the device edge)
                              col = grDevices::grey(.75, alpha = 1),  # frame color (default: thin grey)
                              lwd = .75,          # line width
                              lty = 1){           # line type

  which <- match.arg(which, choices = c("outer", "inner", "margin", "each"), several.ok = TRUE)

  # Require a plot to have been drawn (an open device is not enough; same probe as plot_panels_reset()):
  plot_drawn <- tryCatch({ graphics::mtext("", side = 3, line = 0, outer = TRUE); TRUE },
                         error = function(e) FALSE)

  if (!plot_drawn){

    message("plot_panels_frame: Called without a plot (nothing to frame).")

    return(invisible(NULL))

  }

  # (1) Frame around the whole set (at the device edge, incl. captions / oma):
  
  if ("outer" %in% which) { graphics::box(which = "outer", col = col, lwd = lwd, lty = lty) }

  
  # (2) Frame around the panel block (excl. captions / oma):

  if ("inner" %in% which) { graphics::box(which = "inner", col = col, lwd = lwd, lty = lty) }


  # (3) Frame enclosing all panels, offset 'line' margin-line(s) into the outer margins (anchored by 'from'):

  if ("margin" %in% which){

    if (!is.numeric(line) || any(!is.finite(line))) { stop("'line' must be a (vector of) finite number(s).", call. = FALSE) }

    from <- match.arg(from, choices = c("inner", "outer"))

    line <- rep_len(line, 4)  # c(bottom, left, top, right)

    din <- graphics::par("din")  # device size (in inches; NOT 'fin', which is one panel under mfrow)
    omi <- graphics::par("omi")  # outer margins (in inches)
    lh  <- graphics::par("csi")  # height of a margin line (in inches)

    # Frame boundary in normalized device coordinates (NDC): measured either outward from the panel block
    # ('from = "inner"', into the oma / an 'oma_add' band) or inward from the device edge
    # ('from = "outer"', surrounding the captions); clamped to the page:

    if (from == "inner"){  # 'line' line(s) outside the panel block

      x0 <- (omi[2] - line[2] * lh) / din[1]
      x1 <- 1 - (omi[4] - line[4] * lh) / din[1]
      y0 <- (omi[1] - line[1] * lh) / din[2]
      y1 <- 1 - (omi[3] - line[3] * lh) / din[2]

    } else {               # 'line' line(s) inside the device edge

      x0 <- (line[2] * lh) / din[1]
      x1 <- 1 - (line[4] * lh) / din[1]
      y0 <- (line[1] * lh) / din[2]
      y1 <- 1 - (line[3] * lh) / din[2]

    }

    x0 <- max(0, x0); x1 <- min(1, x1); y0 <- max(0, y0); y1 <- min(1, y1)

    # Convert NDC to the current panel's user coordinates and draw (xpd = NA allows drawing across the whole page):
    ux <- graphics::grconvertX(c(x0, x1), from = "ndc", to = "user")
    uy <- graphics::grconvertY(c(y0, y1), from = "ndc", to = "user")

    graphics::rect(ux[1], uy[1], ux[2], uy[2], border = col, lwd = lwd, lty = lty, xpd = NA)

  }


  # (4) Frame inside each panel (the figure region of every cell):
  
  if ("each" %in% which){

    mf <- graphics::par("mfrow")
    nr <- mf[1]
    nc <- mf[2]

    mfg_0 <- graphics::par("mfg")  # store current panel (to restore below)

    for (i in 1:nr){

      for (j in 1:nc){

        # Select cell (i, j) without clearing it, then frame its figure region
        # (tryCatch skips any not-yet-drawn cell of a partially filled grid):
        
        tryCatch({ graphics::par(mfg = c(i, j, nr, nc))
                   graphics::box(which = "figure", col = col, lwd = lwd, lty = lty) },
                 error = function(e) NULL)

      }

    }

    graphics::par(mfg = mfg_0)  # restore the current panel

  }

  invisible(which)

} # plot_panels_frame().


## Check:

# # (1) 2x2 panels with a dark grey solid outer frame and light grey dashed inner (per-panel) frames:
# plot_panels_set(2, 2, main = "Framed panels", sub = "Colors of pal_unikn_pref", 
#                 oma_add = c(4, 3, 4, 3), pad = 3)  # c(bottom, left, top, right)
# 
# plot_swatch(pal_unikn_pref, layout = "tile", asp = 1)
# plot_swatch(pal_unikn_pref, layout = "line", asp = 10)
# plot_swatch(pal_unikn_pref, layout = "pie",   shape = NA)
# plot_swatch(pal_unikn_pref, layout = "donut", shape = NA)
# 
# plot_panels_frame(which = "outer", col = grey(.33), lwd = 1.5, lty = 1)  # dark grey, solid
# plot_panels_frame(which = "each",  col = grey(.67), lwd = .75,  lty = 2)  # light grey, dashed
#
# plot_panels_reset()
#
# # (2) "margin" frames enclosing all panels, anchored by 'from' (both inside AND outside the captions):
# #     'from = "inner"' sits between the panels and the captions; 'from = "outer"' surrounds the captions.
# plot_panels_set(2, 2, main = "Margin frames", sub = "Colors of pal_seeblau",
#                 oma_add = c(3, 3, 3, 3), pad = 2)  # reserve extra outer bands (room for both frames)
# 
# plot_swatch(pal_seeblau, layout = "tile", asp = 1)
# plot_swatch(pal_seeblau, layout = "line", asp = 8)
# plot_swatch(pal_seeblau, layout = "donut", shape = NA)
# plot_swatch(pal_seeblau, layout = "pie",   shape = NA)
# 
# plot_panels_frame(which = "margin", from = "inner", line = 1, col = "gold", lwd = 1)  # inside captions: 1st line from panels
# plot_panels_frame(which = "margin", from = "inner", line = 2, col = "grey", lwd = 2)  # 2nd line from panels
# 
# plot_panels_frame(which = "margin", from = "outer", line = 1, col = "steelblue", lwd = 1)  # surrounding captions: 1st line from edge
# plot_panels_frame(which = "margin", from = "outer", line = 2, col = "firebrick", lwd = 2)  # 2nd line from edge
# 
# plot_panels_reset()



## Done: ------

# - Created a pair of plot_panels_set() and plot_panels_reset() helpers (a light version,
#   named "panels" to avoid confusion with plot_grid()).

# - Extended the pair: default to a single (1x1) panel; 'oma_add' adds extra outer lines
#   (recycled as c(bottom, left, top, right)); 'pad' adds extra padding (in lines) between
#   the titles and the plot(s). [2026-12-19]

# - Made plot_panels_reset() robust when called without a plot: a zero-ink mtext() probe
#   detects whether a plot was actually drawn (an open device alone is not enough); if not,
#   it skips the titles, restores the previous plotting options, and reports this in a message. [2026-12-19]

# - Made the sub-title justification user-adjustable via 'adj_sub' (0 = left, .50 = center,
#   1 = right; default 1), matching 'adj_main' for the main title. [2026-12-19]

# - Made the title fonts user-adjustable: 'font_main'/'font_sub' set the face (1 = plain, 2 = bold,
#   3 = italic, 4 = bold-italic) and 'family_main'/'family_sub' set the family ("" = device default;
#   portable: "sans", "serif", "mono"; a system/decorative font name depends on the device/OS). [2026-12-19]

# - Added plot_panels_frame(): draws thin grey frame(s) on the current panel set via base graphics'
#   box(which = ...), selected by a 'which' vector of any of "outer" (device edge, incl. captions),
#   "inner" (panel block, excl. captions), and "each" (figure region of every cell; overlaid on the
#   already-drawn panels via par(mfg = ...)). [2026-12-20]

# - Extended plot_panels_frame() with which = "margin": a frame enclosing all panels, offset 'line'
#   margin-line(s) into the outer margins. 'from' anchors the offset either outside the panel block
#   ("inner", e.g. into an 'oma_add' band, between the panels and the captions) or inside the device
#   edge ("outer", surrounding the captions). Computed in normalized device coordinates from
#   par("din")/"omi"/"csi" (device size, not one panel's "fin"), converted to user coordinates via
#   grconvertX/Y, and drawn with rect(xpd = NA). [2026-12-20]

# - Added map_xy() and swap_xy(): Flip and/or rotate the coordinates of a plot before plotting 
#   (used in plot_swatch()). [2026-12-31]


## ToDo: ------

# ToDo next: ------  


# +++ here now +++ 


# ToDo in future: ------

# - ToDo 2: Make plots grid-safe (by only restoring the 'par' settings they change), 
#           so that plot_panels_set() also works with seecol(), plot_cube(), demopal(), etc. 

# - ToDo X: layout_y: Implement 2 special "layout_type"s of "flush" and "even" 
#           as special cases of numeric y-values (y_dist = 0 and y_dist = constant)


## eof. ----------