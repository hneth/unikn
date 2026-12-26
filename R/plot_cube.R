## plot_cube.R | unikn
## spds | uni.kn | 2026 12 26
## --------------------------

## Plot R colors as points in a 3D RGB color cube.

## Goal: Visualize one or more colors as points in a 3D-cube 
##       whose axes correspond to the R, G, and B values 
##       of the RGB color model (ranging from 0 to 255).

## Uses base graphics (persp + trans3d), so that no additional
## package dependencies are required (as in riskyr::plot_plane).


# plot_cube: Documentation ------

#' Plot colors as points in a 3D RGB color cube
#'
#' \code{plot_cube} plots one or more colors \code{x}
#' as points in a 3-dimensional cube whose axes correspond
#' to the red, green, and blue values of the RGB color model
#' (ranging from 0 to 255).
#'
#' \code{plot_cube} provides the \strong{cube view} of colors,
#' showing \emph{where} colors lie relative to each other
#' (e.g., their distances, gradients, and gamuts).
#' It complements the \strong{standard view} of \code{\link{seecol}}
#' (showing \emph{what} each color is: its name, HEX and RGB values, and position)
#' and the \strong{swatch view} of \code{\link{plot_swatch}}
#' (showing \emph{how} colors look together).
#' It accepts single colors, palettes, or a list of color groups or palettes
#' (for comparison), and it can be reached via \code{seecol(pal, cube = TRUE)}.
#'
#' Each color is converted into its RGB coordinates
#' (via \code{\link{col2rgb}}) and shown as a point
#' at the corresponding location in the color cube.
#' Points are filled with the color they represent, so that
#' the location of a point in the cube illustrates the
#' additive composition of its color from the three
#' primary colors (Red, Green, and Blue).
#'
#' \code{plot_cube} uses base graphics
#' (i.e., \code{\link{persp}} and \code{\link{trans3d}})
#' and requires no additional package dependencies.
#'
#' @param x A (character) vector of colors to be plotted,
#' specified as R color names (e.g., \code{"deepskyblue"}),
#' HEX values (e.g., \code{"#59C7EBFF"}), or any mixture thereof.
#' Color palettes (e.g., \code{pal_unikn}) are also accepted,
#' as are the names of \strong{unikn} palettes (e.g., \code{"seeblau"} or \code{"pal_seeblau"}).
#'
#' Alternatively, \code{x} may be a \strong{list} of color groups,
#' which provides control over \emph{which} colors are linked
#' as lines or planes (\code{c()} structures list elements into groups).
#' The \code{type} argument sets the geometry drawn for \emph{each} group
#' (just as for a flat vector), with a default of \code{type = "b"} for lists:
#'   \itemize{
#'   \item \code{type = "b"} (the list \emph{default}) connects each group by
#'   \emph{lines} and also marks its colors as \emph{points};
#'   \item \code{type = "l"} connects each group by \emph{lines} only (no points);
#'   \item \code{type = "plane"} spans each group (of 3+ colors) by a \emph{plane}
#'   only (2 colors yield a line; no points);
#'   \item \code{type = "p"} shows the colors as \emph{points} only;
#'   \item \code{type = "auto"} lets each group's geometry follow its own \emph{size}
#'   (1 color = point, 2 = line, 3 = plane, 4 or more = a path of points and lines,
#'   as for \code{type = "b"}), with all colors marked as points.
#'   (As 4 or more colors generally do not lie in a plane, longer groups,
#'   e.g., color palettes, are shown as paths.)
#'   }
#' For example, \code{plot_cube(list(pal_seeblau, pal_pinky), type = "l")} draws
#' 2 lines, while \code{plot_cube(list(Seeblau, c(Pinky, Seegruen),
#' c("red", "green", "blue")), type = "auto")} shows 1 point, 1 line, and 1 plane
#' in the same cube. The \code{line_connect} argument governs how each group's
#' colors are linked (for \code{type = "l"}/\code{"b"}).
#' A single data frame palette (e.g., \code{pal_unikn}) is \emph{not}
#' treated as a list of groups, but as one flat vector of colors.
#'
#' @param type Type of geometric element to draw from the colors \code{x}:
#'   \itemize{
#'   \item \code{"p"}: Plot colors as \strong{points} (default);
#'   \item \code{"l"}: Connect colors by \strong{lines} (a path through RGB space);
#'   \item \code{"b"}: Draw \strong{both} points and lines;
#'   \item \code{"plane"}: Span a \strong{plane} (filled polygon) through the colors
#'   (requires 3 or more colors; 3 colors yield a triangle);
#'   \item \code{"box"}: Plot colors as 3D \strong{boxes} (one box per color),
#'   centered on each color's RGB coordinate (see \code{n_boxes} for size).
#'   }
#' By default, connecting lines and plane fills are shown as color \emph{gradients}
#' (i.e., each location is shown in the color of the corresponding RGB mixture),
#' to illustrate the additive mixing of colors in RGB space.
#' In all cases, only the colors \code{x} \emph{provided} (i.e., the points that
#' define the line or plane) are labeled by default (see \code{labels}).
#' For \strong{grouped} input (a \code{list}), \code{type} sets the geometry of
#' each group and defaults to \code{"b"}; the additional value \code{"auto"}
#' lets each group's geometry follow its size (see the \code{x} argument above).
#' Default: \code{type = "p"} (for a vector); \code{type = "b"} (for a list).
#'
#' @param col_points Color(s) used for the plotted points.
#' Default: \code{col_points = NA} uses each point's own color
#' (i.e., every color in \code{x} is plotted in that color).
#' Providing a color (or color vector) overrides this,
#' so that all points are shown in the specified color(s).
#'
#' @param cex_points Scaling factor for the size of points.
#' Default: \code{cex_points = 2}.
#'
#' @param pch Plotting symbol for points (see \code{\link{points}}).
#' Default: \code{pch = 21} (a fillable circle).
#'
#' @param col_brd Color of shape borders, i.e., of points
#' (for fillable symbols, i.e., \code{pch} in \code{21:25})
#' and of box edges (for \code{type = "box"}).
#' Default: \code{col_brd = NULL} (i.e., a dark grey for points;
#' for \code{type = "box"}, each box's edge grey is chosen automatically
#' to \emph{contrast} with its own color: dark colors get a light grey edge,
#' bright colors a dark grey edge).
#' Specifying \code{col_brd} uses that one color for all point borders or box edges.
#'
#' @param lwd_brd Line width of shape borders, i.e., of points
#' and of box edges (for \code{type = "box"}).
#' Default: \code{lwd_brd = NULL} (i.e., 1 for fillable point symbols,
#' 2 for other symbols, and box edges scaled to the box size via \code{n_boxes}).
#' Setting only \code{col_brd} uses \code{lwd_brd = 1};
#' setting only \code{lwd_brd} keeps the automatic border colors (see \code{col_brd});
#' an invalid \code{lwd_brd} (not a positive number) is ignored
#' (each with a message, as in \code{\link{seecol}} and \code{\link{plot_swatch}}).
#'
#' @param n_boxes Number of boxes per axis (for \code{type = "box"}):
#' Each box has a side length of \code{255 / n_boxes} (in RGB units),
#' so larger values yield smaller boxes (that overlap less often).
#' Default: \code{n_boxes = 20} (i.e., box side \code{= 12.75}).
#'
#' Boxes are \emph{axis-aligned} (their edges run parallel to the RGB axes). 
#' Under the default \emph{perspective} projection of \code{\link{persp}}
#' (\code{d = 1}), however, parallel 3D lines converge toward vanishing points, 
#' so a given axis direction projects to a slightly different 2D angle at different
#' locations within the cube. As a result, boxes in the \emph{interior} may appear
#' \emph{rotated} relative to the enclosing cube's outer edges (a projection effect). 
#' To reduce it, pass a larger \code{d} (e.g., \code{d = 8}, via \code{...})
#' for a (near-)\emph{orthographic} view, in which each box's edges run parallel 
#' to the enclosing cube (see \code{d} in \code{\link{persp}}).
#'
#' As base graphics provides no depth buffer, boxes are drawn back-to-front
#' (a painter's algorithm) and their mutual occlusion (and that of the cube frame)
#' is \emph{approximate}: From some viewing angles, boxes that overlap or sit on a cube
#' edge may not be hidden perfectly. Again, a (near-)orthographic view 
#' (i.e., larger \code{d} values, e.g., \code{d = 8}) or fewer, smaller boxes 
#' (i.e., larger \code{n_boxes} values) tend to yield cleaner overlaps.
#'
#' @param shade Boolean: Shade the faces of each box (for \code{type = "box"})
#' to enhance the 3D effect? When \code{shade = TRUE}, the most \emph{viewer-facing}
#' face (i.e., the one actually seen) shows the color's \emph{true} RGB value, while
#' faces turned away from the viewer are only \emph{gently} darkened (to at most ~15\%),
#' so a box's visible color stays faithful while gaining some depth. (The shading is
#' thus based on the \emph{viewing direction}, not a fixed "top" face, so it works at
#' any \code{theta}/\code{phi}.) The default \code{shade = FALSE} draws \emph{every}
#' face in the true color, relying on the box's edges (\code{col_brd}) to convey its
#' 3D shape.
#' Default: \code{shade = FALSE}.
#'
#' @param ref_lines Boolean: Draw a vertical reference line
#' from each point down to the floor (R-by-G base plane) of the cube
#' (to ease judging a point's height on the B/blue axis)?
#' Default: \code{ref_lines = FALSE}.
#'
#' @param col_line Color of connecting lines (for \code{type = "l"} or \code{"b"})
#' and of the plane outline (for \code{type = "plane"}).
#' Default: \code{col_line = NA} (i.e., show lines and plane outlines as a color gradient
#' of the mixtures between consecutive colors).
#'
#' @param lwd_line Line width of connecting lines
#' (for \code{type = "l"} or \code{"b"}).
#' Raise value for thicker, more visible lines.
#' Default: \code{lwd_line = 3}.
#'
#' @param lwd_outline Line width of plane outlines
#' (for \code{type = "plane"} and planes of grouped input),
#' drawn along the outer edges of a plane only.
#' Use \code{lwd_outline = 0} to draw no outline.
#' Default: \code{lwd_outline = 1}.
#'
#' @param line_connect How to connect 3 or more colors by lines
#' (for \code{type = "l"} or \code{"b"}):
#'   \itemize{
#'   \item \code{"all"}: Connect \emph{all pairs} of colors
#'   (i.e., \code{n * (n - 1) / 2} lines, a complete graph);
#'   \item \code{"pairs"}: Connect only \emph{disjoint consecutive pairs}
#'   of colors, i.e., (1st, 2nd), (3rd, 4th), etc.
#'   (yielding \code{floor(n / 2)} lines; if \code{n} is odd, the final
#'   color remains unpaired, but is still shown as a point);
#'   \item \code{"path"}: Connect only \emph{consecutive} colors
#'   (i.e., \code{n - 1} lines, tracing the palette in its given order).
#'   }
#' For 2 colors, all 3 options yield the same single line.
#' (The value \code{"pairwise"} is accepted as an alias for \code{"all"}.)
#' Default: \code{line_connect = "path"}.
#'
#' @param col_fill Fill color for the plane (for \code{type = "plane"}).
#' Default: \code{col_fill = NA} (i.e., fill the plane with a color gradient
#' showing the gamut of all mixtures of the defining colors).
#'
#' @param fill_alpha Opacity of the plane fill (in range \code{[0, 1]}).
#' Default: \code{fill_alpha = .75}.
#'
#' @param fill_res Resolution of color gradients
#' (i.e., the number of line segments per connection, and the
#' granularity of the plane tessellation).
#' Higher values yield smoother gradients (but slower plotting).
#' Default: \code{fill_res = 20}.
#'
#' @param shadows Project each point onto one or more faces of the cube
#' (as "shadow" points, to aid judging its 3D location). Options
#' (one or more of which may be combined) are:
#'   \itemize{
#'   \item \code{"floor"} (or \code{"RG"}/\code{"GR"}): Project onto the R-by-G plane (i.e., set B = 0);
#'   \item \code{"back"} (or \code{"RB"}/\code{"BR"}): Project onto the R-by-B plane (i.e., set G = 0);
#'   \item \code{"side"} (or \code{"GB"}/\code{"BG"}): Project onto the G-by-B plane (i.e., set R = 0);
#'   \item \code{"all"}: Project onto all 3 faces;
#'   \item \code{"none"}: Show no shadows.
#'   }
#' Each face may also be named by the 2 axes of the plane it lies in
#' (the axes the shadow \emph{keeps}, in any order and case, matching the
#' R/G/B axis labels): e.g., the floor is \code{"RG"} or \code{"GR"}.
#' Each shadow is a smaller marker on the corresponding face, linked to
#' its point by a dotted connector. As a projection drops one color channel,
#' a shadow also shows the color with that primary removed.
#' When the colors are connected by \emph{lines} (e.g., \code{type = "l"} or
#' \code{"b"}, or line groups), the lines are projected onto each face as
#' \emph{shadow lines} as well (planes are \emph{not} projected).
#' Default: \code{shadows = "none"}.
#'
#' @param col_shadow Color of the shadow markers (and shadow lines).
#' Default: \code{col_shadow = grey(.70, .9)} (a neutral grey).
#'
#' Setting \code{col_shadow = NA} shows each shadow in its own
#' \emph{projected} color. Projecting a point onto a face sets the
#' one color channel perpendicular to that face (i.e., the RGB axis
#' \emph{not} spanned by the face's plane) to zero:
#' a \code{"floor"} (\code{"RG"}) shadow sets \code{B = 0},
#' a \code{"back"} (\code{"RB"}) shadow sets \code{G = 0}, and
#' a \code{"side"} (\code{"GB"}) shadow sets \code{R = 0} (see \code{shadows}).
#' As one channel is dropped, a projected shadow color thus
#' \emph{systematically differs} from its source color:
#' e.g., \code{"violet"} (238, 130, 238) casts an
#' orange (238, 130, 0) floor shadow, a
#' magenta (238, 0, 238) back shadow, and a
#' blue (0, 130, 238) side shadow.
#'
#' @param show_corners Boolean option to mark the 8 corners of the cube
#' by points in their corresponding colors
#' (i.e., black, white, and the 6 primary/secondary colors RGB/CMY). 
#' Default: \code{show_corners = TRUE}.
#'
#' @param grid Boolean convenience switch to  
#' enable a default reference-grid combination 
#' (akin to the \code{grid} of \code{\link{seecol}}).  
#' \code{grid = TRUE} turns on the inner/volume grid (\code{grid_inner = TRUE}),
#' which in turn draws the face grid on all 6 faces (\code{grid_faces = "all"},
#' so the interior lines end on the faces), at the default spacing (\code{grid_at});
#' \code{grid = FALSE} (default) shows no grid.
#' For finer control, set \code{grid_faces}, \code{grid_inner}, and \code{grid_at}
#' directly.
#' Default: \code{grid = FALSE}.
#'
#' @param grid_faces Draw reference grid lines \emph{on the cube's faces},
#' to ease judging a point's 3D location. Options are:
#'   \itemize{
#'   \item \code{FALSE}: Show no face grid (default);
#'   \item \code{"base"}: Grid on the 3 faces meeting at the black corner
#'   (floor + 2 near walls);
#'   \item \code{"all"}: Grid on all 6 faces (a full box grid).
#'   }
#' Line positions are set by \code{grid_at}.
#' When \code{grid_inner} is enabled, \code{grid_faces} defaults to \code{"all"}
#' (so the interior lines terminate on the faces), unless set explicitly.
#' Default: \code{grid_faces = FALSE}.
#'
#' @param grid_inner Boolean to draw reference grid lines \emph{across the cube's
#' volume} (interior lines connecting opposite faces: front-to-back,
#' top-to-bottom, and left-to-right), as a 3D orientation aid. 
#' Line positions are set by \code{grid_at}; best used sparsely (small
#' \code{grid_at}), as each position adds many interior lines.
#' (Enabling this also sets \code{grid_faces = "all"} by default; see above.)
#' Default: \code{grid_inner = FALSE}.
#'
#' @param grid_at Positioning of the grid lines (for \code{grid_faces} and
#' \code{grid_inner}) along each axis. Options are:
#'   \itemize{
#'   \item an integer \code{k}: Dissect each axis into \code{k} equal sub-sections
#'   (e.g., \code{2} = halves/mid-point (default), \code{3} = thirds, \code{4} = quarters);
#'   \item \code{"ticks"}: At the current axis-tick positions (see \code{n_ticks});
#'   \item a numeric vector: Use custom positions (in \code{0:255}).
#'   }
#' (The endpoints 0 and 255 are always omitted, as they are the cube's edges.)
#' Default: \code{grid_at = 2} (sparse).
#'
#' @param col_grid Color of the \emph{face} grid lines (\code{grid_faces}).
#' Default: \code{col_grid = grey(.60, .60)} (a thin, transparent, darker grey).
#'
#' @param col_grid_inner Color of the \emph{inner} (volume) grid lines (\code{grid_inner}).
#' Default: \code{col_grid_inner = grey(.80, .50)} (a thin, transparent, lighter grey) ---
#' lighter than \code{col_grid}, so the face grid reads as the stronger reference.
#'
#' @param axis_labels Titles for the 3 cube axes (R, G, and B). Options are:
#'   \itemize{
#'   \item a character vector of length\ 3: Use these as axis titles;
#'   \item \code{"short"} (or \code{"rgb"}): Use \code{c("R", "G", "B")} (default);
#'   \item \code{"long"}: Use \code{c("Red", "Green", "Blue")};
#'   \item \code{NA} (or \code{"no"}): Show no axis titles.
#'   }
#' Default: \code{axis_labels = c("R", "G", "B")}.
#'
#' @param axis_ticks Draw tick marks and numeric value labels (in range 0 to 255)
#' along the 3 cube axes? Either a Boolean value, or a numeric vector
#' specifying custom tick positions (in \code{0:255}).
#' Default: \code{axis_ticks = TRUE}.
#'
#' @param n_ticks Number of (equally spaced) ticks per axis
#' (only used when \code{axis_ticks = TRUE}).
#' Default: \code{n_ticks = 5} (i.e., ticks at 0, 64, 128, 191, 255).
#'
#' @param cex_axis Scaling factor for axis titles and tick values.
#' Default: \code{cex_axis = NA} (i.e., use \code{cex_lbl}).
#'
#' @param labels Type(s) of labels for the points.
#' One or more of the following label types may be specified
#' (and are shown on separate lines when combined):
#'   \itemize{
#'   \item \code{"names"}: Show the names of \code{x}
#'   (or the color values, if no names are available);
#'   \item \code{"rgb"}: Show each point's RGB triplet (as \code{(R, G, B)});
#'   \item \code{"hex"}: Show each point's HEX value (e.g., \code{"#59C7EB"}).
#'   }
#' Thus, \code{labels = c("names", "rgb", "hex")} shows all 3 representations
#' of each color in the same cube.
#' Setting \code{labels = NA} (or \code{"no"}) shows no labels, and passing
#' a character vector (of custom labels) shows these labels instead.
#' Default: \code{labels = "names"}.
#'
#' @param theta Horizontal rotation angle (azimuth, used by \code{\link{persp}}).
#' Default: \code{theta = -30}.
#'
#' @param phi Vertical rotation angle (colatitude, used by \code{\link{persp}}).
#' Default: \code{phi = 15}.
#'
#' @param main Main plot title.
#' Default: \code{main = "Colors in 3D RGB space"}.
#'
#' @param cex_lbl Scaling factor for text labels (axes, titles, point labels).
#' Default: \code{cex_lbl = .85}.
#'
#' @param col_bg Color of plot background.
#' Default: \code{col_bg = NULL} (i.e., the current background color).
#'
#' @param col_cube Color for the edges and axes of the cube.
#' Default: \code{col_cube = grey(.50, 1)}.
#'
#' @param ... Other (graphical) parameters passed to \code{\link{persp}}
#' (e.g., \code{d}, \code{expand}).
#' In particular, \code{d} controls the strength of the perspective projection:
#' the default (\code{d = 1}) shows clear perspective, whereas larger values
#' (e.g., \code{d = 8}) approach an \emph{orthographic} view (relevant for
#' \code{type = "box"}; see \code{n_boxes}).
#'
#' @return A projection matrix (of class returned by \code{\link{persp}})
#' that maps 3D coordinates to the 2D plotting plane (returned invisibly).
#'
#' @examples
#' # A. Basics: ------ 
#' 
#' plot_cube("tomato")                        # a single color
#' plot_cube(c("red", "green", "blue"))       # primary RGB colors
#' plot_cube(c("black", "grey50", "white"))   # grey diagonal
#'
#' # Showing color palettes:
#' plot_cube(pal_unikn)       # a bi-polar color palette
#' plot_cube(pal_unikn_pref)  # a categorical color palette
#'
#' # Reduced color options:
#' col_mix <- c("grey50", "deepskyblue", "forestgreen", "gold", "orchid", "tomato")
#' plot_cube(col_mix, show_corners = FALSE)    # hide corner colors
#' plot_cube(pal_unikn, col_points = "black")  # all points in 1 color
#'
#' # Labeling points (by names, RGB or HEX values, or combinations):
#' col_4 <- c("red3", "green4", "gold", "violet")
#' plot_cube(col_4)                                     # names (default)
#' plot_cube(col_4, labels = "hex")                     # HEX values
#' plot_cube(col_4, labels = "rgb")                     # RGB values
#' plot_cube(col_4, labels = c("names", "hex", "rgb"))  # all 3 types
#' plot_cube(col_4, labels = "no")                      # no labels
#'
#' # Connecting points by lines (type = "l" or "b"):
#' plot_cube(c("black", "white"), type = "l")  # line (grey diagonal)
#' plot_cube(c("red", "blue"), type = "b")     # line with points (red-blue gradient)
#'
#' # Changing the viewing angle:
#' plot_cube(pal_unikn, theta = 40, phi = 40)
#'
#' # With >2 colors: All pairs, disjoint pairs, or a connecting path (default):
#' plot_cube(col_4, type = "l", line_connect = "all")       # all pairs
#' plot_cube(col_4, type = "b", line_connect = "pairs")     # disjoint pairs (and points)
#' plot_cube(pal_unikn, type = "b", line_connect = "path")  # connecting path (in palette order)
#'
#' # Using line_connect = "pairs" to link disjoint color pairs, e.g., to show
#' # the 3 complementary RGB/CMY pairs (each line crosses the grey cube center):
#' plot_cube(c("red", "cyan", "green", "magenta", "blue", "yellow"), type = "b", 
#'           line_connect = "pairs", grid = TRUE, main = "Complementary colors")
#'
#' # Spanning a plane through 3 colors (type = "plane"):
#' plot_cube(c("red", "green", "blue"), type = "plane")  # gamut of 3 primary RGB colors
#' # plot_cube(c("cyan", "yellow", "magenta"),           # gamut of 3 opposite RGB colors
#' #            type = "plane", labels = c("names", "rgb"))
#' pts_3 <- c(rgb(1, 0, 0), rgb(1, 1, 0), rgb(0, .50, 1))  # 3 RGB points (in 0...1)
#' plot_cube(pts_3, type = "plane", labels = c("rgb"), theta = 90, phi = 45) # gamut
#'
#' # Colors as 3D boxes (type = "box"): Box faces show each color's RGB value
#' plot_cube(c("cyan3", "gold", "grey80", "grey20", "skyblue", "tomato"), type = "box") # point boxes
#' # Boxes partially occlude axes:
#' col_8 <- c("black", "white", "red", "cyan", "blue", "yellow", "green", "magenta")
#' plot_cube(col_8, type = "box", n_boxes = 5, theta = 0, phi = 40)
#' plot_cube(pal_unikn, type = "box", grid = TRUE)       # a palette as boxes
#' # plot_cube(pal_unikn, type = "box", n_boxes = 10, phi = 15)    # fewer, larger boxes
#' # plot_cube(pal_unikn, type = "box", shade = TRUE)  # shaded faces (subtle 3D effect)
#' # plot_cube(pal_unikn, type = "box", d = 10)        # near-orthographic (edges parallel)
#' 
#' # Grouped colors: Passing a list links colors within each c() group.
#' # By default (type = "b"), each group is drawn as lines (and points):
#' plot_cube(list(c("red", "cyan"), c("green", "magenta")),  # 2 lines (+ points)
#'           lwd_line = 5, grid = TRUE)
#'
#' # type = "auto" lets each group's geometry follow its size
#' # (1 color = point, 2 = line, 3 = plane, 4+ = path):
#' plot_cube(list("tomato",                         # unlinked point
#'                c("black", "white"),              # b/w diagonal (line)
#'                c("cyan", "magenta", "yellow")),  # CMY gamut (plane)
#'           type = "auto")
#'
#' # Groups may be palettes (and data frames are flattened per group):
#' plot_cube(list(pal_seegruen, pal_bordeaux), type = "auto")            # 2 paths (points & lines)
#' plot_cube(list(pal_seeblau, pal_pinky, pal_seegruen), type = "line")  # 3 lines (no points)
#' plot_cube(list(pal_unikn, pal_signal), type = "plane")                # 2 planes
#'
#' # Shadow points (projections onto cube faces):
#' plot_cube(c("tomato", "deepskyblue"), shadows = "floor")  # on the floor (B = 0)
#' plot_cube(pal_seeblau, shadows = "all")                   # on all 3 faces
#' plot_cube(pal_seeblau, shadows = c("RG", "GB"))           # faces named by axes (floor + side)
#' plot_cube(c("grey20", "grey50", "grey80"),                # shadows in projected colors
#'           shadows = "all", col_shadow = NA)
#'
#' # Shadow lines: Linked points also project connecting lines:
#' plot_cube(pal_pinky, type = "b", shadows = "all")                   # shadow points & lines
#' plot_cube(pal_pinky, type = "b", shadows = "all", col_shadow = NA)  # all projections in color
#' plot_cube(pal_seeblau, type = "l", shadows = "floor", col_shadow = NA)  # projection in color
#'
#' # Axis options (titles and value ticks):
#' plot_cube(pal_unikn, axis_labels = "long")           # long axis titles
#' plot_cube(pal_unikn, n_ticks = 11)                   # finer axis scale (0, 25.5, ...)
#' plot_cube(pal_unikn, axis_ticks = c(0, 128, 255))    # custom tick positions
#' plot_cube(pal_unikn, axis_ticks = FALSE)             # no ticks (titles only)
#' plot_cube(pal_unikn, axis_labels = "no", axis_ticks = FALSE)  # bare cube
#'
#' # Grid options (to aid judging 3D locations): 
#' # Reference grids can improve orientation, but only when used sparsely:
#' 
#' # a. Default of grid = TRUE (splits cube into octants): 
#' col_mix <- c("grey50", "deepskyblue", "forestgreen", "gold", "orchid", "tomato")
#' plot_cube(col_mix, grid = TRUE)
#'
#' # b. Both grids at thirds (more structure, but quickly gets dense): 
#' plot_cube(col_mix, grid = TRUE, grid_at = 3)
#'
#' # c. Both grids at rare axis ticks (to align grid with tick labels):
#' plot_cube(col_mix, grid = TRUE, grid_at = "ticks", n_ticks = 4)
#'
#' # d. Face grid only (often suffices, as inner grid may not be needed):
#' plot_cube(pal_unikn, grid_faces = "base", n_ticks = 5, grid_at = "ticks")
#'
#'
#' # B. Basic demonstrations of the 3D color cube (RGB/CMY): ------
#'
#' # 1. The 8 color corners of the RGB cube (b/w + RGB + CMY):
#' col_8 <- c("black", "white", "red", "cyan", "blue", "yellow", "green", "magenta")
#' plot_cube(col_8, theta = -30, phi = 30, labels = c("names", "rgb", "hex"),
#'           main = "The 6 corners of the RGB cube")
#'
#' # 2. The main black-grey-white diagonal of the cube (with all shades of grey):
#' greys <- paste("grey", seq(0, 100, length.out = 5))  # 5 shades of grey (black to white)
#' plot_cube(greys, type = "b", line_connect = "path", 
#'           lwd_line = 5, labels = c("names", "hex", "rgb"),
#'           phi = 20, theta = -30, main = "5 shades of grey (on b/w diagonal)")
#'
#' # 3. Complementarity of the RGB and CMY color systems:
#' #    Each CMY secondary (cyan, magenta, yellow) is the complement of an RGB
#' #    primary (red, green, blue): It occupies the opposite corner of the cube,
#' #    and a color and its complement mix to grey (at the cube's center).
#' 
#' # 6 main color corners (RGB vs. CMY):
#' col_6 <- c("red", "cyan", "blue", "yellow", "green", "magenta")
#' plot_cube(col_6, labels = c("names", "rgb"),
#'           main = "RGB vs CMY: 6 complementary corners of the cube")
#'           
#' # All 4 cube diagonals:
#' col_8 <- c("black", "white", "red", "cyan", "blue", "yellow", "green", "magenta")
#' plot_cube(col_8, type = "b", line_connect = "pairs", lwd_line = 5,
#'           grid = TRUE, phi = 30, theta = 0, main = "The 4 main diagonals")
#'             
#' # 2 triangular planes:
#' plot_cube(c("red", "blue", "green"), type = "plane", main = "The RGB plane")
#' plot_cube(c("cyan", "yellow", "magenta"), type = "plane", main = "The CYK plane")
#'
#'
#' # C. Illustrating (unikn) colors and color palettes: ------
#' 
#' # 1. Main unikn colors as (labeled) points:
#' plot_cube(pal_unikn_pref, grid = TRUE, main = "The main unikn colors")
#'
#' # 2. The default unikn palette (black - Seeblau shades - white) as a path:
#' plot_cube(pal_unikn, type = "b", line_connect = "path", lwd_line = 5,
#'           main = "A bi-polar default palette (pal_unikn)")
#'           
#' # 3. A color palette's shade ramp as a connecting path:
#' plot_cube(pal_pinky, type = "b", line_connect = "path", lwd_line = 5,
#'           shadows = "all", col_shadow = NA, theta = -40, phi = 20, 
#'           main = "The path of pal_pinky (with colored shadows on projection planes)")
#'                      
#' # 4. The gamut (plane) of mixtures spanned by 3 key colors:
#' plot_cube(c(Seeblau, Pinky, Seegruen), type = "plane",
#'           theta = 0, phi = 20, main = "A gamut of 3 key colors")
#'
#'
#' @family color functions
#'
#' @seealso
#' \code{\link{seecol}} for the standard view (what each color is: names, HEX and RGB values);
#' \code{\link{plot_swatch}} for the swatch view (how colors look together, in tile/line/pie/donut layouts);
#' \code{\link{usecol}} for using color palettes;
#' \code{\link{newpal}} for defining new color palettes;
#' \code{\link{col2rgb}} for converting colors to RGB values.
#'
#' @importFrom graphics persp points lines polygon text title
#' @importFrom grDevices col2rgb rgb grey trans3d adjustcolor
#'
#' @export


# plot_cube: Definition ------

plot_cube <- function(x,                       # vector of colors to plot
                      # What to draw:
                      type = "p",              # "p" (points), "l" (lines), "b" (both), "plane", or "box" (3D cubes)
                      # Point options:
                      col_points = NA,         # NA: Use each point's own color
                      cex_points = 2,          # point size
                      pch = 21,                # point symbol (fillable)
                      col_brd = NULL,          # border color of points and box edges (NULL: dark grey for points, contrasting grey for boxes)
                      lwd_brd = NULL,          # border line width of points and box edges (NULL: automatic)
                      # Box options (type "box"):
                      n_boxes = 20,            # number of boxes per axis: Box side = 255 / n_boxes
                      shade = FALSE,           # shade cube faces for a 3D effect? FALSE: Flat (true point color on every face)
                      ref_lines = FALSE,       # Draw a vertical reference line from each point to the floor (RG base plane)?
                      # Line options (type "l"/"b"):
                      col_line = NA,           # NA: Gradient (color line by local mix); else a fixed color
                      lwd_line = 3,            # line thickness (connecting lines); raise for more visible lines
                      line_connect = "path",   # for >2 points: "all" (all pairs), "pairs" (disjoint consecutive pairs), or "path" (consecutive points)
                      # Plane options (type "plane"):
                      col_fill = NA,           # NA: Gradient fill (gamut of mixtures); else a fixed fill color
                      lwd_outline = 1,         # thickness of the plane outline (outer edges only; 0: no outline)
                      fill_alpha = .75,        # opacity of the plane fill (in [0, 1])
                      fill_res = 20,           # resolution of gradient (line segments / plane tessellation)
                      # Shadow (projection) options:
                      shadows = "none",        # project points onto cube faces: "floor", "back", "side", "all", or "none"
                      col_shadow = grey(.70, .90), # shadow marker color (NA: Use each point's projected color)
                      # Cube options:
                      show_corners = TRUE,     # Mark the 8 cube corners (in their own colors)? 
                      col_cube = grey(.50, 1), # color of cube edges/axes
                      col_bg = NULL,           # color of plot background (NULL: current background)
                      # Grid options: 
                      grid = FALSE,            # Switch: Enable a default grid_faces + grid_inner combination? 
                      grid_faces = FALSE,      # grid lines ON the cube's FACES: FALSE, "base" (3 near faces), or "all" (6 faces)
                      grid_inner = FALSE,      # grid lines ACROSS the cube's volume (interior): TRUE / FALSE
                      grid_at = 2,             # Grid positioning: A sub-section count (2, 3, 4, ...), "ticks", or a numeric vector of positions
                      col_grid = grey(.60, .60),        # color of the FACE grid lines (thin, transparent; darker)
                      col_grid_inner = grey(.80, .50),  # color of the INNER grid lines (thin, transparent; lighter)
                      # Axis options:
                      axis_labels = c("R", "G", "B"),  # axis titles ("long"/"no"/custom 3-vector)
                      axis_ticks = TRUE,       # Draw tick marks and numeric values along the axes.
                      n_ticks = 5,             # number of ticks per axis (when axis_ticks = TRUE)
                      cex_axis = NA,           # scaling of axis titles + tick values (NA: Derive from cex_lbl)
                      # Labels:
                      labels = "names",        # "names"/"rgb"/"hex" (or combinations), NA/"no", or a vector
                      # Viewing angles and titles:
                      theta = -30, phi = 15,   # persp rotation angles
                      main = "Colors in 3D RGB space",
                      cex_lbl = .85,           # scaling of text labels
                      ...                      # other persp() parameters
) {
  
  ## (0) Handle and verify inputs: ------
  
  # Detect GROUPED input: A plain list of color groups (but NOT a data frame
  # palette, like pal_unikn, which is list-like but denotes 1 flat palette):
  grouped <- is.list(x) && !is.data.frame(x)
  
  if (grouped) {  # x is a list of groups: Flatten each group (dropping NA / empty groups):
    
    groups <- lapply(x, function(g) { g <- unlist(g, use.names = TRUE); g[!is.na(g)] })
    groups <- groups[vapply(groups, length, integer(1)) > 0]  # drop empty groups
    groups <- resolve_pal_names(groups)  # allow for names of palettes (e.g., "seeblau")
    
    cols <- unlist(groups, use.names = TRUE)                   # all colors (in group order)
    
    type_given <- !missing(type)  # was an explicit 'type' passed? (resolved into 'grp_type' below)
    
  } else {  # x is a (flat) vector or data frame palette:
    
    cols <- unlist(x, use.names = TRUE)
    cols <- cols[!is.na(cols)]
    cols <- resolve_pal_names(cols)  # allow for names of palettes (e.g., "seeblau")
    
  }
  
  if (length(cols) < 1) {
    
    stop("plot_cube: 'x' must contain at least 1 (non-NA) color.")
    
  }
  
  # Verify that all inputs are valid colors:
  is_col <- function(z) {  # Local helper: Is z a valid color?
    
    vapply(z, function(zi) {
      tryCatch({grDevices::col2rgb(zi); TRUE}, error = function(e) FALSE)
    }, logical(1))
    
  }
  
  ok <- is_col(cols)
  
  if (any(!ok)) {
    
    stop(paste0("plot_cube: Invalid color(s): ",
                paste(cols[!ok], collapse = ", "), "."))
    
  }
  
  # Convert colors to RGB coordinates (each in 0:255):
  rgb_mat <- grDevices::col2rgb(cols)  # 3 x n matrix (rows R, G, B)
  
  R <- rgb_mat["red",   ]
  G <- rgb_mat["green", ]
  B <- rgb_mat["blue",  ]
  
  n <- length(cols)
  
  # Convert colors to HEX values (include alpha only when not fully opaque):
  rgba <- grDevices::col2rgb(cols, alpha = TRUE)  # 4 x n matrix (rows R, G, B, alpha)
  
  pt_hex <- toupper(mapply(function(r, g, b, a) {
    
    if (a >= 255) { grDevices::rgb(r, g, b,    maxColorValue = 255) }  # #RRGGBB
    
    else          { grDevices::rgb(r, g, b, a, maxColorValue = 255) }  # #RRGGBBAA
    
  }, rgba[1, ], rgba[2, ], rgba[3, ], rgba[4, ], USE.NAMES = FALSE))
  
  
  ## (1) Resolve point colors and labels: ------
  
  # Point colors:
  if (all(is.na(col_points))) {
    
    pt_cols <- cols                              # use each point's own color
    
  } else {
    
    pt_cols <- rep(col_points, length.out = n)   # use provided color(s)
    
  }
  
  # Labels: Resolve 'labels' into a per-point label vector (pt_lbls):
  pt_lbls <- NULL  # Default: No labels
  
  # Recognized label-TYPE keywords (names, RGB, or HEX values):
  known_types <- c("name", "names", "rgb", "hex")
  
  # Treat NA / "no" / "none" / "off" as: Show no labels:
  no_labels <- (length(labels) == 1) &&
    (is.na(labels) || tolower(labels) %in% c("no", "none", "off"))
  
  if (!no_labels) {
    
    lab <- tolower(labels)
    
    if (all(lab %in% known_types)) {  # one or more label TYPES (names/rgb/hex):
      
      # Keep requested types in the order given (and normalize "name" to "names"):
      types <- unique(lab)
      types[types == "name"] <- "names"
      types <- unique(types)
      
      # Helper: Build 1 label component (as a per-point vector):
      make_part <- function(type) {
        
        switch(type,
               "names" = { nm <- names(cols)              # use names of x (if available)
               if (is.null(nm) || any(nm == "")) { cols } else { nm } },
               "rgb"   = paste0("(", R, ", ", G, ", ", B, ")"),  # RGB triplet
               "hex"   = pt_hex                                  # HEX value
        )
        
      }
      
      # Build and stack the requested components on separate lines (per point):
      parts   <- lapply(types, make_part)
      pt_lbls <- do.call(paste, c(parts, sep = "\n"))
      
    } else {  # custom label vector (recycled to n):
      
      pt_lbls <- rep(labels, length.out = n)
      
    }
    
  } # if (!no_labels)
  
  
  ## (2) Set up plotting area: ------
  
  opar <- graphics::par(no.readonly = TRUE)  # store graphics settings
  on.exit({opar[["new"]] <- FALSE; graphics::par(opar)})  # restore on exit (but never leave 'new = TRUE')
  
  # Resolve the interplay of col_brd and lwd_brd (as in seecol() and plot_swatch()),
  # but keep automatic border colors when only lwd_brd is set:
  brd_set <- resolve_brd(col_brd = col_brd, lwd_brd = lwd_brd, col_default = NULL)
  col_brd <- brd_set$col_brd
  lwd_brd <- brd_set$lwd_brd
  
  graphics::par(new = FALSE)                  # always start a fresh frame (so persp() never overplots a prior plot)
  if (!is.null(col_bg)) { graphics::par(bg = col_bg) }  # background color (restored on exit)
  graphics::par(mar = c(2.5, 2, 3, 2) + 0.1) # margins (room for title + axis labels)
  graphics::par(xpd = TRUE)                   # allow axis labels to extend beyond the box
  
  lim <- c(0, 255)  # range of each RGB axis
  
  
  ## (3) Draw the empty RGB cube (and capture projection matrix): ------
  
  # Dummy (invisible) surface spanning the base plane (z = 0):
  dummy_x <- lim
  dummy_y <- lim
  dummy_z <- matrix(0, nrow = 2, ncol = 2)
  
  pmat <- graphics::persp(x = dummy_x, y = dummy_y, z = dummy_z,
                          xlim = lim, ylim = lim, zlim = lim,
                          theta = theta, phi = phi,
                          col = NA, border = NA,   # invisible surface
                          box = FALSE,             # we draw the cube ourselves
                          scale = TRUE, expand = 1,
                          xlab = "R", ylab = "G", zlab = "B",
                          ...)
  
  # Local helper: Project 3D point(s) to the 2D plane:
  tr <- function(x, y, z) grDevices::trans3d(x, y, z, pmat)
  
  # Local helper: Relative depth of 3D point(s) (larger = nearer the viewer):
  depth <- function(x, y, z) {
    
    m <- cbind(x, y, z, 1) %*% pmat
    
    m[, 3] / m[, 4]
    
  }
  
  # Eye (center of projection) in RGB coordinates: The homogeneous point that projects to
  # x = y = w = 0 (i.e., the null vector of the x, y, and w columns of pmat):
  eye_h <- svd(t(pmat[, c(1, 2, 4)]), nv = 4)$v[, 4]
  
  # Local helper: Which 3D points (x, y, z) are hidden by an axis-aligned box [lo, hi]
  # (i.e., the point lies inside the box, or its line of sight toward the eye passes through it)?
  # Local helper: Lines of sight from 3D points P (n x 3) toward the eye: P + t * D, for t in (0, t_max]:
  sight_lines <- function(P) {
    
    if (abs(eye_h[4]) > 1e-12) {  # finite eye (perspective): segment from P to the eye
      E <- eye_h[1:3] / eye_h[4]
      list(D = sweep(-P, 2, E, "+"), t_max = 1)  # D = E - P (per point)
    } else {                      # eye at infinity (parallel projection): a fixed direction
      dv <- eye_h[1:3]
      if (depth(dv[1], dv[2], dv[3]) < depth(0, 0, 0)) { dv <- -dv }  # point toward the viewer
      list(D = matrix(dv, nrow = nrow(P), ncol = 3, byrow = TRUE), t_max = Inf)
    }
    
  }
  
  hidden_by_box <- function(x, y, z, lo, hi) {
    
    P  <- cbind(x, y, z)
    sl <- sight_lines(P);  D <- sl$D;  t_max <- sl$t_max
    
    t_near <- rep(-Inf, nrow(P));  t_far <- rep(Inf, nrow(P))
    
    for (a in 1:3) {  # slab test (per axis):
      
      par_a <- abs(D[, a]) < 1e-12
      out_a <- par_a & ((P[, a] < lo[a]) | (P[, a] > hi[a]))  # parallel to and outside this slab
      
      t1 <- (lo[a] - P[, a]) / D[, a];  t2 <- (hi[a] - P[, a]) / D[, a]
      t1[par_a] <- -Inf;  t2[par_a] <- Inf
      
      t_near <- pmax(t_near, pmin(t1, t2))
      t_far  <- pmin(t_far,  pmax(t1, t2))
      t_far[out_a] <- -Inf  # (no intersection)
    }
    
    (t_near <= t_far) & (t_far > 1e-9) & (t_near < t_max)
    
  }
  
  # Local helper: Which 3D points (x, y, z) are hidden by a sphere (center ctr, radius rad)
  # (i.e., the point lies inside the sphere, or its line of sight toward the eye passes through it)?
  hidden_by_sphere <- function(x, y, z, ctr, rad) {
    
    P  <- cbind(x, y, z)
    sl <- sight_lines(P);  D <- sl$D
    
    f  <- sweep(P, 2, ctr)                    # P - ctr
    a  <- rowSums(D * D);  b <- 2 * rowSums(f * D);  cc <- rowSums(f * f) - rad^2
    disc <- b^2 - 4 * a * cc
    
    t1 <- (-b - sqrt(pmax(disc, 0))) / (2 * a)
    t2 <- (-b + sqrt(pmax(disc, 0))) / (2 * a)
    
    (cc <= 0) | ((disc >= 0) & (t2 > 1e-9) & (t1 < sl$t_max))
    
  }
  
  # Define the 8 corners of the cube:
  corners <- expand.grid(R = lim, G = lim, B = lim)
  
  # Classify the cube's faces and edges by viewer depth, so the wireframe (edges + face grid)
  # can be drawn in 2 layers: a BACK layer (behind the content) and a FRONT layer (the 3 edges
  # and 3 faces nearest the viewer). As base graphics has no depth buffer, the FRONT layer is
  # drawn AFTER the markers / boxes (see Section 6), so that interior content correctly recedes
  # behind the near frame (rather than overpainting it):
  cnr_depth <- depth(corners$R, corners$G, corners$B)        # depth of each corner (larger = nearer)
  near_cnr  <- as.numeric(corners[which.max(cnr_depth), ])   # the viewer-nearest corner c(R, G, B)
  
  # A face (axis 'fix' in 1:3 held at value 'fv') is a FRONT face if it lies at the near
  # corner's value on its fixed axis (i.e., the 3 faces meeting at the nearest corner):
  face_is_front <- function(fix, fv) { fv == near_cnr[fix] }
  
  # An edge (between corner rows i, j) is a FRONT edge if its 2 fixed coordinates (the axes it
  # does NOT vary along) both match the near corner (i.e., it meets the nearest corner). These
  # 3 edges are the only frame lines interior content can legitimately hide behind; the far-corner
  # and silhouette edges never need to overdraw content (content projects inside the silhouette):
  edge_is_front <- function(i, j) {
    
    vary <- which(corners[i, ] != corners[j, ])  # the single axis this edge varies along
    fixd <- setdiff(1:3, vary)                    # the 2 axes it is fixed on
    
    all(as.numeric(corners[i, fixd]) == near_cnr[fixd])
    
  }
  
  ## Optional: Draw an auxiliary reference grid (on cube faces and/or across the cube's volume): ------
  
  # Helper: Draw 1 (thin, solid) grid line between two 3D points p and q (each c(R, G, B)):
  # Local helper: Projected scale at a 3D point ctr (inches per RGB unit, perpendicular to the view):
  # The squared projected lengths of unit steps along the 3 axes sum to about 2 * S^2, so S = sqrt(sum / 2):
  view_scale <- function(ctr) {
    
    usr <- par("usr");  pin <- par("pin")
    fx  <- pin[1] / (usr[2] - usr[1]);  fy <- pin[2] / (usr[4] - usr[3])  # inches per user unit (x, y)
    p0  <- tr(ctr[1], ctr[2], ctr[3])
    
    s2 <- vapply(1:3, function(ax) {
      e <- ctr;  e[ax] <- e[ax] + 1
      p1 <- tr(e[1], e[2], e[3])
      ((p1$x - p0$x) * fx)^2 + ((p1$y - p0$y) * fy)^2
    }, numeric(1))
    
    sqrt(sum(s2) / 2)
    
  } # view_scale().
  
  # Local helper: Vectorized point-in-polygon (crossing-number) test for 2D points (px, py) vs polygon (vx, vy):
  pts_in_poly <- function(px, py, vx, vy) {
    
    nv <- length(vx);  inside <- logical(length(px));  jv <- nv
    
    for (iv in seq_len(nv)) {
      hit <- ((vy[iv] > py) != (vy[jv] > py)) &
        (px < (vx[jv] - vx[iv]) * (py - vy[iv]) / (vy[jv] - vy[iv]) + vx[iv])
      inside <- xor(inside, hit)
      jv <- iv
    }
    
    inside
    
  } # pts_in_poly().
  
  # Local helper: Draw a 3D line from p to q, omitting the parts hidden by occluders ('occl': a list of
  # 3D boxes {px, py, lo, hi} or spheres {px, py, ctr, rad}, hidden where the line of sight passes
  # through them, or of 2D shapes {px, py, dmax}, hidden where the shape is nearer). A line that touches
  # a sphere (point) or a marker box {touch = TRUE} is hidden over its whole outline (so that lines
  # running into a point or corner marker stop at its outline, while lines passing by in front of it
  # are drawn over it). Lines are sampled,
  # and the visible runs drawn (only_over = TRUE: only the visible runs lying over an occluder):
  occluded_line <- function(p, q, occl, col, lwd = 1, ns = NULL, only_over = FALSE) {
    
    # Number of samples: About 100 per inch of the projected line (so that small occluders,
    # e.g., points, are resolved finely), but at least 32:
    if (is.null(ns)) {
      e2  <- tr(c(p[1], q[1]), c(p[2], q[2]), c(p[3], q[3]))
      usr <- par("usr");  pin <- par("pin")
      len_in <- sqrt((diff(e2$x) * pin[1] / (usr[2] - usr[1]))^2 + (diff(e2$y) * pin[2] / (usr[4] - usr[3]))^2)
      ns <- max(32L, ceiling(100 * len_in))
    }
    
    tt <- seq(0, 1, length.out = ns)
    ex <- p[1] + tt * (q[1] - p[1])
    ey <- p[2] + tt * (q[2] - p[2])
    ez <- p[3] + tt * (q[3] - p[3])
    
    xy <- tr(ex, ey, ez)
    dp <- depth(ex, ey, ez)
    
    hidden <- logical(ns)
    over   <- logical(ns)  # samples lying over (i.e., inside the outline of) any occluder
    
    for (b in occl) {
      in_b <- pts_in_poly(xy$x, xy$y, b$px, b$py)  # (2D pre-filter)
      if (!any(in_b)) { next }
      over <- over | in_b
      if (!is.null(b$lo)) {  # a 3D box:
        touch <- isTRUE(b$touch) &&  # (a marker box that the line runs into: hide the line over it)
          any(ex >= b$lo[1] & ex <= b$hi[1] & ey >= b$lo[2] & ey <= b$hi[2] & ez >= b$lo[3] & ez <= b$hi[3])
        if (touch) {
          hidden <- hidden | in_b
        } else {             # hidden where the line of sight passes through the box
          hidden[in_b] <- hidden[in_b] | hidden_by_box(ex[in_b], ey[in_b], ez[in_b], b$lo, b$hi)
        }
      } else if (!is.null(b$ctr)) {  # a sphere (point):
        touch <- any((ex - b$ctr[1])^2 + (ey - b$ctr[2])^2 + (ez - b$ctr[3])^2 <= b$rad^2)
        if (touch) {         # a line running into the point stops at its outline
          hidden <- hidden | in_b
        } else {             # a line passing by: hidden where its line of sight passes through the sphere
          hidden[in_b] <- hidden[in_b] | hidden_by_sphere(ex[in_b], ey[in_b], ez[in_b], b$ctr, b$rad)
        }
      } else {               # a 2D shape (corner marker): hidden where it is nearer
        hidden <- hidden | (in_b & (dp < b$dmax))
      }
    }
    
    # Draw the visible runs (maximal stretches of 2+ consecutive non-hidden samples);
    # only_over = TRUE: Only the visible parts lying over an occluder (to re-draw a line in front of it):
    vis <- !hidden
    if (only_over) { vis <- vis & over }
    k <- 1L
    
    while (k <= ns) {
      
      if (vis[k]) {
        k2 <- k
        while (k2 < ns && vis[k2 + 1]) { k2 <- k2 + 1 }
        if (k2 > k) { graphics::lines(xy$x[k:k2], xy$y[k:k2], col = col, lwd = lwd) }
        k <- k2 + 1L
      } else {
        k <- k + 1L
      }
      
    }
    
  } # occluded_line().
  
  gline <- function(p, q, col = col_grid) {
    
    graphics::lines(tr(c(p[1], q[1]), c(p[2], q[2]), c(p[3], q[3])), col = col, lwd = 1)
    
  }
  
  # The 'grid' switch enables the inner (volume) grid (grid_faces then follows from the rule below):
  if (isTRUE(grid) && identical(grid_inner, FALSE)) { grid_inner <- TRUE }
  
  # When an inner grid is shown, default grid_faces to "all" (so interior lines end ON the far faces),
  # unless grid_faces was set explicitly:
  if (isTRUE(grid_inner) && missing(grid_faces)) { grid_faces <- "all" }
  
  # Resolve 'grid_at' into grid positions (dropping the endpoints 0 and 255, which are cube edges):
  if (is.character(grid_at) && grid_at[1] == "ticks") {
    
    at_pos <- round(seq(0, 255, length.out = n_ticks))      # at the axis-tick positions
    
  } else if (is.numeric(grid_at) && length(grid_at) == 1) {
    
    at_pos <- round(seq(0, 255, length.out = grid_at + 1))  # dissect each axis into 'grid_at' equal sub-sections
    
  } else {
    
    at_pos <- round(grid_at)                                # a numeric vector of custom positions
    
  }
  
  at_pos <- at_pos[at_pos > 0 & at_pos < 255]
  
  # (a) grid_faces helper: Draw the FACE grid for 1 layer ("back" / "front"), so front-face
  # grid lines can be deferred until after the content. Only faces matching the layer are drawn:
  draw_face_grid <- function(layer = "back", boxes = NULL, only_over = FALSE) {
    
    if (length(at_pos) == 0 || identical(grid_faces, FALSE)) { return(invisible()) }
    
    # Draw the grid on 1 face (the coordinate 'fix' in 1:3 (= R/G/B) is held at value 'fv'):
    face_grid <- function(fix, fv) {
      
      oth <- setdiff(1:3, fix)  # the 2 axes spanning this face
      
      for (v in at_pos) {
        
        for (k in 1:2) {        # 2 line families (1 per spanning axis)
          
          p <- q <- numeric(3)
          p[fix] <- fv;  q[fix] <- fv
          p[oth[k]] <- v;          q[oth[k]] <- v          # held constant across this line
          p[oth[3 - k]] <- 0;      q[oth[3 - k]] <- 255    # spans the face
          
          if (!is.null(boxes)) {  # omit the parts hidden by boxes
            occluded_line(p, q, occl = boxes, col = col_grid, only_over = only_over)
          } else {
            gline(p, q)
          }
          
        }
        
      }
      
    }
    
    faces <- if (identical(tolower(grid_faces), "all")) {
      
      list(c(3, 0), c(3, 255), c(2, 0), c(2, 255), c(1, 0), c(1, 255))  # all 6 faces
      
    } else {
      
      list(c(3, 0), c(2, 0), c(1, 0))  # "base": Floor (B=0) + 2 walls (G=0, R=0)
    }
    
    for (f in faces) {  # draw only the faces belonging to this layer:
      
      if ((layer == "front") == face_is_front(f[1], f[2])) { face_grid(f[1], f[2]) }
      
    }
    
  } # draw_face_grid().
  
  # (b) grid_inner helper: Grid lines ACROSS the cube's volume (connecting opposite faces).
  # These are kept in the BACK layer only, as volume lines interleave with content at all depths
  # (for boxes, they are drawn after the boxes and occluded by them):
  draw_inner_grid <- function(boxes = NULL) {
    
    if (length(at_pos) == 0 || !isTRUE(grid_inner)) { return(invisible()) }
    
    for (axis in 1:3) {         # each family of lines spans one axis (0 to 255) ...
      
      oth <- setdiff(1:3, axis)
      
      for (v1 in at_pos) {      # ... at a lattice of positions on the other 2 axes:
        
        for (v2 in at_pos) {
          
          p <- q <- numeric(3)
          
          p[oth[1]] <- v1; q[oth[1]] <-  v1
          p[oth[2]] <- v2; q[oth[2]] <-  v2
          p[axis]   <-  0;  q[axis]  <- 255
          
          if (!is.null(boxes)) {  # omit the parts hidden by boxes
            occluded_line(p, q, occl = boxes, col = col_grid_inner)
          } else {
            gline(p, q, col = col_grid_inner)
          }
          
        }
        
      }
      
    }
    
  } # draw_inner_grid().
  
  # (c) Cube-edge helper: Draw the 12 edges for 1 layer ("back" / "front"). An edge connects 2
  # corners differing on exactly 1 axis; only edges belonging to the requested layer are drawn.
  # 'boxes' (a list of occluders, or NULL) occludes the edges (via occluded_line()): A box hides
  # the parts of an edge whose line of sight to the viewer passes through the box. So an edge
  # running into a box (e.g., at a cube corner) remains visible over the box's faces until it
  # pierces the box (and corner markers that are not hidden by a box stop the edge at their outline):
  draw_cube_edges <- function(layer = "back", boxes = NULL, only_over = FALSE) {
    
    for (i in 1:(nrow(corners) - 1)) {
      
      for (j in (i + 1):nrow(corners)) {
        
        if (sum(corners[i, ] != corners[j, ]) == 1) {  # differ on 1 axis => edge
          
          front <- edge_is_front(i, j)
          
          if ((layer == "front") == front) {  # draw only this layer's edges
            
            ci <- as.numeric(corners[i, ]);  cj <- as.numeric(corners[j, ])
            
            if (!is.null(boxes)) {  # occlude this edge where boxes (or corner markers) cover it:
              
              occluded_line(ci, cj, occl = boxes, col = col_cube, only_over = only_over)
              
            } else {  # unclipped (back/silhouette edges, or no boxes): 1 line end-to-end:
              
              seg <- tr(c(ci[1], cj[1]), c(ci[2], cj[2]), c(ci[3], cj[3]))
              
              graphics::lines(seg, col = col_cube, lwd = 1)
              
            }
            
          }
          
        }
        
      }
      
    }
    
  } # draw_cube_edges().
  
  # Draw the BACK layer of the frame (face grid, inner grid, and the far-corner / silhouette edges);
  # the FRONT layer (3 near edges + front-face grid) is drawn after the content (see Section 6).
  # For boxes, the ENTIRE frame is drawn after the boxes (and occluded by them, see Section 6), so
  # that every edge (incl. back edges) can run partially into a box until it pierces it:
  box_mode <- !grouped && (tolower(type[1]) %in% c("box", "boxes", "voxel", "voxels"))
  
  if (!box_mode) {
    draw_face_grid("back")
    draw_inner_grid()
    draw_cube_edges("back")
  }
  
  ## Axis titles, tick marks, and numeric value labels: ------
  ## (along the 3 cube edges emanating from the black (0,0,0) corner)
  
  # (a) Resolve axis titles (a 3-vector, a keyword, or NA/"no" to hide):
  if (length(axis_labels) == 1 &&
      (is.na(axis_labels) || tolower(axis_labels) %in% c("no", "none", "off"))) {
    
    ax_titles <- NA                             # hide axis titles
    
  } else if (length(axis_labels) == 1 && tolower(axis_labels) == "long") {
    
    ax_titles <- c("Red", "Green", "Blue")      # long axis titles
    
  } else if (length(axis_labels) == 1 && tolower(axis_labels) %in% c("short", "rgb")) {
    
    ax_titles <- c("R", "G", "B")               # short axis titles
    
  } else {
    
    ax_titles <- rep(axis_labels, length.out = 3)  # custom axis titles
    
  }
  
  # (b) Resolve tick positions (TRUE/FALSE, or a numeric vector of positions in 0:255):
  if (is.logical(axis_ticks)) {
    
    tick_pos <- if (isTRUE(axis_ticks)) round(seq(0, 255, length.out = n_ticks)) else numeric(0)
    
  } else {
    
    tick_pos <- round(axis_ticks)               # custom tick positions
    
  }
  
  # (c) Axis geometry: Direction of each axis + outward normal (away from cube center):
  s <- sqrt(0.5)  # unit-vector component (for 45-degree outward directions)
  
  axis_vec <- list(R = c(1, 0, 0), G = c(0, 1, 0), B = c(0, 0, 1))  # axis directions
  
  out_dir  <- list(R = c(0, -s, -s),   # R axis: Push labels toward front-bottom
                   G = c(-s, 0, -s),   # G axis: Push labels toward left-bottom
                   B = c(-s, -s,  0))  # B axis: Push labels toward left-front
  
  cex_ax    <- if (is.na(cex_axis)) cex_lbl else cex_axis  # size of axis titles
  
  tick_len  <-  8   # length of tick marks   (in RGB units)
  tick_gap  <- 24   # offset of tick values  (from axis, in RGB units)
  title_gap <- 56   # offset of axis titles  (from axis, in RGB units)
  
  for (ax in c("R", "G", "B")) {
    
    av <- axis_vec[[ax]]  # axis direction
    od <- out_dir[[ax]]   # outward direction
    
    # Tick marks + numeric value labels:
    if (length(tick_pos) > 0) {
      
      for (p in tick_pos) {
        
        base <- p * av               # tick position on the axis
        end  <- base + od * tick_len # outer end of tick mark
        seg  <- tr(c(base[1], end[1]), c(base[2], end[2]), c(base[3], end[3]))
        
        graphics::lines(seg, col = col_cube, lwd = 1)
        
        lp <- base + od * tick_gap   # position of value label
        
        graphics::text(tr(lp[1], lp[2], lp[3]), labels = p,
                       col = col_cube, cex = cex_ax * .75)
      }
      
    }
    
    # Axis title (at mid-axis, pushed further outward):
    if (!all(is.na(ax_titles))) {
      
      mid <- 128 * av
      tp  <- mid + od * title_gap
      
      graphics::text(tr(tp[1], tp[2], tp[3]),
                     labels = ax_titles[match(ax, c("R", "G", "B"))],
                     col = col_cube, cex = cex_ax, font = 2)
    }
    
  } # for (ax ...)
  
  
  ## (4) Optionally mark the 8 cube corners (in their own colors): ------
  
  if (show_corners) {
    
    corner_cols <- grDevices::rgb(corners$R, corners$G, corners$B, maxColorValue = 255)
    cnr <- tr(corners$R, corners$G, corners$B)
    
    graphics::points(cnr, pch = 22, bg = corner_cols, col = col_cube,
                     cex = cex_points * .70, lwd = .80)
  }
  
  
  ## (5) Connect points by lines or a plane (optional): ------
  
  # Normalize 'type' (accepting several synonyms):
  type <- tolower(type)
  
  if (type %in% c("line", "lines", "path"))                    { type <- "l" }
  if (type %in% c("both"))                                     { type <- "b" }
  if (type %in% c("poly", "polygon", "plane", "fill", "tri", "triangle")) { type <- "plane" }
  if (type %in% c("point", "points"))                          { type <- "p" }
  if (type %in% c("box", "boxes", "voxel", "voxels"))          { type <- "box" }  # 3D cubes (note: NOT "cube", to avoid clash with seecol(cube=))
  if (type %in% c("auto", "size", "by_size", "bysize"))        { type <- "auto" } # grouped: geometry by group size
  
  if (!type %in% c("p", "l", "b", "plane", "box", "auto")) {
    
    message("plot_cube: Invalid 'type'; using type = \"p\" (points).")
    
    type <- "p"
    
  }
  
  # Resolve the geometry for grouped input: an explicit 'type' selects it,
  # applied to EVERY group (as for a flat vector); the list default is "b":
  #   "b" (default): connect each group by lines, and mark its colors as points;
  #   "l": connect each group by lines only (no points);
  #   "plane": span each group (of 3+ colors) by a plane only (2 colors = line; no points);
  #   "p": show the colors as points only;
  #   "auto": geometry follows each group's size (1 = point, 2 = line, 3 = plane, 4+ = path; with points).
  
  if (grouped) {
    
    grp_type <- if (type_given) type else "b"
    
    if (grp_type == "box") {  # 'box' has no grouped geometry: fall back to size-based dispatch:
      
      message("plot_cube: type = \"box\" is not supported for grouped 'x'; using geometry by group size (type = \"auto\").")
      
      grp_type <- "auto"
    }
    
  } else if (type == "auto") {  # 'auto' applies to grouped input only: treat a flat 'auto' as points:
    
    type <- "p"
    
  }
  
  P <- cbind(R, G, B)  # n x 3 matrix of point coordinates (in RGB space)
  
  # For grouped input: Map each group to its row indices in P (in group order):
  
  if (grouped) {
    
    grp_len   <- vapply(groups, length, integer(1))
    
    grp_end   <- cumsum(grp_len)
    
    grp_start <- grp_end - grp_len + 1L
    
    group_idx <- Map(function(s, e) s:e, grp_start, grp_end)  # list of index vectors into P
    
  }
  
  
  # Helper: RGB coordinate -> color string (clamped to [0, 255]; optional alpha in [0, 1]):
  
  coord_col <- function(r, g, b, alpha = NA) {
    
    r <- min(max(r, 0), 255); g <- min(max(g, 0), 255); b <- min(max(b, 0), 255)
    
    if (is.na(alpha)) { grDevices::rgb(r, g, b, maxColorValue = 255) }
    
    else              { grDevices::rgb(r, g, b, alpha * 255, maxColorValue = 255) }
    
  }
  
  
  # Helper: Draw 1 (gradient or solid) line between 2 points p1 and p2:
  # (uses round line ends (lend = 1) so that thick gradient lines join smoothly)
  
  draw_line <- function(p1, p2, lwd = lwd_line) {
    
    if (is.na(col_line[1])) {  # color gradient: 
      
      # Subdivide & color each sub-segment by its local mix: 
      tt <- seq(0, 1, length.out = max(2, round(fill_res)) + 1)
      
      for (s in 1:(length(tt) - 1)) {
        
        a0  <- (1 - tt[s])     * p1 + tt[s]     * p2
        a1  <- (1 - tt[s + 1]) * p1 + tt[s + 1] * p2
        mid <- (a0 + a1) / 2
        
        graphics::lines(tr(c(a0[1], a1[1]), c(a0[2], a1[2]), c(a0[3], a1[3])),
                        col = coord_col(mid[1], mid[2], mid[3]), 
                        lwd = lwd, lend = 1)
      }
      
    } else {  # solid line color:
      
      graphics::lines(tr(c(p1[1], p2[1]), c(p1[2], p2[2]), c(p1[3], p2[3])),
                      col = col_line[1], 
                      lwd = lwd, lend = 1)
    }
    
  } # draw_line(). 
  
  
  # Helper: Draw a (gradient or solid) plane/polygon through the points in matrix 'Pg'
  # (>= 3 rows; triangulated as a single triangle for 3 points, else a fan from point 1):
  
  draw_plane <- function(Pg) {
    
    ng   <- nrow(Pg)
    tris <- if (ng == 3) list(c(1, 2, 3)) else lapply(2:(ng - 1), function(i) c(1, i, i + 1))
    
    # Barycentric position of weights (i/m, j/m) in a triangle A-B-C:
    
    bary <- function(A, B, C, i, j, m) {
      
      wb <- i / m; wc <- j / m; wa <- 1 - wb - wc
      
      wa * A + wb * B + wc * C
      
    }
    
    # Fill 1 sub-triangle with the color at its centroid:
    
    fill_tri <- function(v1, v2, v3) {
      
      cen <- (v1 + v2 + v3) / 3
      
      graphics::polygon(tr(c(v1[1], v2[1], v3[1]), c(v1[2], v2[2], v3[2]), c(v1[3], v2[3], v3[3])),
                        col = coord_col(cen[1], cen[2], cen[3], 
                                        alpha = fill_alpha), border = NA)
      
    } # fill_tri().
    
    m <- max(1, round(fill_res))  # tessellation resolution
    
    for (tri in tris) {
      
      # Triangle corners (named pa/pb/pc to avoid clobbering the R/G/B channels):
      pa <- Pg[tri[1], ]; pb <- Pg[tri[2], ]; pc <- Pg[tri[3], ]
      
      if (is.na(col_fill[1])) {  # gradient fill (via barycentric tessellation):
        
        for (i in 0:(m - 1)) {
          
          for (j in 0:(m - 1 - i)) {
            
            fill_tri(bary(pa, pb, pc, i, j, m), bary(pa, pb, pc, i + 1, j, m), bary(pa, pb, pc, i, j + 1, m))
            
            if (i + j < m - 1) {  # inverted sub-triangle:
              
              fill_tri(bary(pa, pb, pc, i + 1, j, m), bary(pa, pb, pc, i, j + 1, m), bary(pa, pb, pc, i + 1, j + 1, m))
            }
            
          }
          
        }
        
      } else {  # solid fill color:
        
        graphics::polygon(tr(c(pa[1], pb[1], pc[1]), c(pa[2], pb[2], pc[2]), c(pa[3], pb[3], pc[3])),
                          col = grDevices::adjustcolor(col_fill[1], alpha.f = fill_alpha), border = NA)
        
      }
      
    } # for (tri).
    
    
    # Draw the plane outline: Only the outer edges (1 -> 2 -> ... -> ng -> 1), not the
    # inner diagonals of the fan; as gradient (or solid col_line) lines of width lwd_outline:
    
    if (!is.na(lwd_outline) && lwd_outline > 0) {
      
      for (k in seq_len(ng)) {
        
        draw_line(Pg[k, ], Pg[(k %% ng) + 1, ], lwd = lwd_outline)
        
      }
    }
    
  } # draw_plane().
  
  
  # Helper: Enumerate the point-index pairs to connect for the row indices 'idx'
  # (per 'line_connect'), ordered back-to-front for cleaner overplotting:
  
  connect_pairs <- function(idx) {
    
    ni <- length(idx)
    
    if (ni < 2) { return(list()) }
    
    if (line_connect == "path") {         # consecutive: ni - 1 lines (a path)
      
      prs <- lapply(1:(ni - 1), function(k) c(idx[k], idx[k + 1]))
      
    } else if (line_connect == "pairs") { # disjoint consecutive pairs: (1,2),(3,4),...
      
      n_pairs <- ni %/% 2  # (if ni is odd, the last index remains unpaired)
      prs <- if (n_pairs >= 1) lapply(1:n_pairs, function(k) c(idx[2 * k - 1], idx[2 * k])) else list()
      
    } else { # "all" pairs (complete graph): ni * (ni - 1) / 2 lines
      
      prs <- list()
      
      for (i in 1:(ni - 1)) {
        
        for (j in (i + 1):ni) { prs[[length(prs) + 1]] <- c(idx[i], idx[j]) }
        
      }
      
    }
    
    # Order lines back-to-front (by mid-point depth):
    
    if (length(prs) > 1) {
      
      mid_depth <- vapply(prs, function(pr) {
        mp <- (P[pr[1], ] + P[pr[2], ]) / 2
        depth(mp[1], mp[2], mp[3])
      }, numeric(1))
      
      prs <- prs[order(mid_depth, decreasing = TRUE)]
      
    }
    
    prs
    
  } # connect_pairs().
  
  
  # Helper: Draw 1 shadow line between 2 already-projected points sp1 and sp2
  # (grey by default, or a projected-color gradient when col_shadow = NA):
  
  draw_shadow_line <- function(sp1, sp2) {
    
    lwd_s <- max(1, lwd_line * .50)  # thinner than the main connecting lines
    
    if (is.na(col_shadow)) {  # gradient: color each sub-segment by its projected mix
      
      tt <- seq(0, 1, length.out = max(2, round(fill_res)) + 1)
      
      for (s in 1:(length(tt) - 1)) {
        
        a0  <- (1 - tt[s])     * sp1 + tt[s]     * sp2
        a1  <- (1 - tt[s + 1]) * sp1 + tt[s + 1] * sp2
        mid <- (a0 + a1) / 2
        
        graphics::lines(tr(c(a0[1], a1[1]), c(a0[2], a1[2]), c(a0[3], a1[3])),
                        col = coord_col(mid[1], mid[2], mid[3]), lwd = lwd_s, lend = 1)
        
      }
      
    } else {  # solid shadow color:
      
      graphics::lines(tr(c(sp1[1], sp2[1]), c(sp1[2], sp2[2]), c(sp1[3], sp2[3])),
                      col = col_shadow, lwd = lwd_s, lend = 1)
      
    }
    
  } # draw_shadow_line().
  
  
  ## (5*) Grouped input: Draw each group by 'type' (or, by default, its size): ------
  
  if (grouped) {
    
    # Order groups back-to-front (by centroid depth) for cleaner overplotting:
    if (length(group_idx) > 1) {
      
      grp_depth <- vapply(group_idx, function(g) {
        cen <- colMeans(P[g, , drop = FALSE])
        depth(cen[1], cen[2], cen[3])
      }, numeric(1))
      
      group_idx <- group_idx[order(grp_depth, decreasing = TRUE)]
      
    }
    
    for (g in group_idx) {
      
      if (length(g) < 2) { next }  # a single color: An unlinked point (drawn in step (6) below)
      
      if (grp_type %in% c("l", "b")) {        # connect the group by lines (per 'line_connect'):
        
        for (pr in connect_pairs(g)) { draw_line(P[pr[1], ], P[pr[2], ]) }
        
      } else if (grp_type == "p") {           # points only: nothing to link (points drawn in step (6))
        
        # (no lines or planes)
        
      } else if (length(g) == 2) {            # "auto"/"plane", 2 colors: A line
        
        draw_line(P[g[1], ], P[g[2], ])
        
      } else if (grp_type == "auto" && length(g) >= 4) {  # "auto", 4+ colors (e.g., a palette): A path (as "b")
        
        for (pr in connect_pairs(g)) { draw_line(P[pr[1], ], P[pr[2], ]) }
        
      } else {                                # "auto", 3 colors / "plane", 3+ colors: A plane
        
        draw_plane(P[g, , drop = FALSE])
        
      }
      
    }
    
  } # if (grouped).
  
  
  ## (5a) Lines (connect points: All pairs, disjoint pairs, or along a path): ------
  
  # Normalize 'line_connect' (accepting synonyms):
  line_connect <- tolower(line_connect)
  
  # Catch variants:
  if (line_connect %in% c("path", "seq", "sequential", "chain", "consecutive")) { line_connect <- "path" }  # default
  if (line_connect %in% c("all", "complete", "pairwise")) { line_connect <- "all" }   # "pairwise" kept as alias
  if (line_connect %in% c("pairs", "pair", "disjoint")) { line_connect <- "pairs" }
  
  # Verify: 
  if (!line_connect %in% c("all", "pairs", "path")) {
    
    message("plot_cube: Invalid 'line_connect' argument; using \"all\".")
    
    line_connect <- "all"
    
  }
  
  if (!grouped && type %in% c("l", "b") && n >= 2) {
    
    # Enumerate the point-index pairs to connect:
    if (line_connect == "path") {  # consecutive points: n - 1 lines (a path)
      
      pairs <- lapply(1:(n - 1), function(k) c(k, k + 1))
      
    } else if (line_connect == "pairs") { # disjoint consecutive pairs: (1,2),(3,4),...: floor(n/2) lines
      
      n_pairs <- n %/% 2  # (if n is odd, the last color remains unpaired)
      pairs <- if (n_pairs >= 1) lapply(1:n_pairs, function(k) c(2 * k - 1, 2 * k)) else list()  # nocov (else: unreachable, as n >= 2)
      
    } else {  # "all" pairs (complete graph): n * (n - 1) / 2 lines
      
      pairs <- list()
      
      for (i in 1:(n - 1)) {
        
        for (j in (i + 1):n) { pairs[[length(pairs) + 1]] <- c(i, j) }
        
      }
      
    } # if (line_connect == "path").
    
    # Order lines back-to-front (by mid-point depth) for cleaner overplotting:
    
    if (length(pairs) > 1) {
      
      mid_depth <- vapply(pairs, function(pr) {
        
        mp <- (P[pr[1], ] + P[pr[2], ]) / 2
        
        depth(mp[1], mp[2], mp[3])
        
      }, numeric(1))
      
      pairs <- pairs[order(mid_depth, decreasing = TRUE)]
      
    }
    
    for (pr in pairs) { draw_line(P[pr[1], ], P[pr[2], ]) }
    
  } # if (type %in% c("l", "b") ...).
  
  
  ## (5b) Plane / polygon (span the points): ------
  
  if (!grouped && type == "plane") {
    
    if (n < 3) { # Note: A plane requires >= 3 points:
      
      message("plot_cube: type = \"plane\" requires >= 3 colors; drawing a line instead.")
      
      if (n == 2) { draw_line(P[1, ], P[2, ]) }
      
    } else {
      
      if (n > 3) { # Note: May be non-planar:
        
        message("plot_cube: >3 colors connected as a filled polygon (may be non-planar).")
      }
      
      draw_plane(P[1:n, , drop = FALSE])  # span 1 plane through all n points
      
    } # if (n ...)
    
  } # if (type == "plane").
  
  
  # Whether the colors are shown as markers (points or boxes): also gates shadow points below:
  draw_boxes <- (!grouped && type == "box")                             # draw 3D boxes instead of points
  draw_pts   <- if (grouped) (grp_type %in% c("p", "b", "auto")) else (type %in% c("p", "b", "plane")) # grouped: points for p/b/auto (not l/plane); flat: p/b/plane
  
  
  ## (5c) Shadow points and lines (project points onto cube faces): ------
  
  # Normalize 'shadows' (a vector of faces, "all"/"none", or axis-plane names):
  # Each face may be named by the 2 axes of the plane it lies in (any order/case):
  #   floor = "RG"/"GR" (B = 0), back = "RB"/"BR" (G = 0), side = "GB"/"BG" (R = 0).
  sh_raw <- tolower(shadows)
  
  if (any(sh_raw == "all")) { sh_raw <- c(sh_raw, "floor", "back", "side") }
  
  # Resolve each token to a canonical face (sorting a 2-letter plane name so order is ignored):
  face_of <- function(tok) {
    
    if (tok %in% c("floor", "back", "side")) { return(tok) }
    
    if (grepl("^[rgb]{2}$", tok) && substr(tok, 1, 1) != substr(tok, 2, 2)) {
      
      key <- paste(sort(strsplit(tok, "")[[1]]), collapse = "")  # "gr"/"br"/"bg"
      
      return(c(gr = "floor", br = "back", bg = "side")[[key]])
      
    }
    
    NA_character_  # unrecognized
  }
  
  sh_tok <- setdiff(unique(sh_raw), c("all", "none"))  # tokens to resolve
  sh     <- vapply(sh_tok, face_of, character(1))
  
  if (any(is.na(sh))) {  # note (but tolerate) unrecognized entries:
    
    message('plot_cube: Ignoring invalid \'shadows\' value(s): ',
            paste0('"', sh_tok[is.na(sh)], '"', collapse = ", "),
            '. Valid: "floor"/"RG", "back"/"RB", "side"/"GB", "all", "none".')
    
  }
  
  sh <- unique(unname(sh[!is.na(sh)]))  # canonical faces: floor/back/side
  
  if (length(sh) > 0) { # Draw shadow points and lines:
    
    # Projection of a point onto each face (by zeroing 1 coordinate):
    proj <- list(floor = function(p) c(p[1], p[2],    0),  # onto R-by-G plane (B = 0)
                 back  = function(p) c(p[1],    0, p[3]),  # onto R-by-B plane (G = 0)
                 side  = function(p) c(   0, p[2], p[3]))  # onto G-by-B plane (R = 0)
    
    # Connecting-line segments (as index pairs) to also cast as shadow lines
    # (planes are not projected; a 2-color plane/auto group is a line, and a 4+ color auto group a path):
    link_pairs <- list()
    
    if (grouped) {
      
      if (grp_type %in% c("l", "b")) {
        
        for (g in group_idx) { link_pairs <- c(link_pairs, connect_pairs(g)) }
        
      } else if (grp_type %in% c("auto", "plane")) {
        
        for (g in group_idx) {
          if (length(g) == 2) { link_pairs <- c(link_pairs, list(c(g[1], g[2]))) }
          if (grp_type == "auto" && length(g) >= 4) { link_pairs <- c(link_pairs, connect_pairs(g)) }  # "auto" paths
        }
        
      }
      
    } else if (type %in% c("l", "b")) {
      
      link_pairs <- connect_pairs(seq_len(n))
      
    } else if (type == "plane" && n == 2) {  # a 2-color 'plane' falls back to a line
      
      link_pairs <- list(c(1L, 2L))
    }
    
    for (face in sh) {
      
      f <- proj[[face]]
      
      # Shadow lines (projections of the connecting lines), drawn under the markers:
      for (pr in link_pairs) { draw_shadow_line(f(P[pr[1], ]), f(P[pr[2], ])) }
      
      # Shadow points + connectors: only when the colors are shown as points/boxes,
      # so type = "l"/"plane" (which draw no points) cast shadow lines only:
      if (draw_pts || draw_boxes) for (i in 1:n) {
        
        p  <- P[i, ]
        
        sp <- f(p)  # projected (shadow) coordinate
        
        # Connector line from point to its shadow:
        graphics::lines(tr(c(p[1], sp[1]), c(p[2], sp[2]), c(p[3], sp[3])),
                        col = grey(.80, .70), lwd = 1, lty = 3)
        
        # Shadow marker (grey by default, or the projected color if col_shadow = NA):
        sh_col <- if (is.na(col_shadow)) coord_col(sp[1], sp[2], sp[3]) else col_shadow
        
        s2 <- tr(sp[1], sp[2], sp[3])
        
        # Shadow points:
        graphics::points(s2$x, s2$y, 
                         pch = 21, bg = sh_col, 
                         col = grey(.50, .80),
                         cex = cex_points * .60, 
                         lwd = .80)
      } # for i.
      
    } # for face.
    
  } # if (length(sh) ...)
  
  
  ## (6) Add colors as boxes or points (sorted back-to-front): ------
  
  # (draw_boxes and draw_pts are defined above, before the shadow section.)
  ord <- order(depth(R, G, B), decreasing = TRUE)  # far points first
  
  # Optional reference lines (from each point down to the base plane z = 0):
  if (ref_lines && (draw_pts || draw_boxes)) {
    
    for (i in ord) {
      
      seg <- tr(c(R[i], R[i]), c(G[i], G[i]), c(B[i], 0))
      
      # Draw lines:
      graphics::lines(seg, col = grey(.70, .80), lwd = 1, lty = 3)
      
    } # for i.
    
  } # if.
  
  
  # (6a) Boxes: Draw each color as a 3D box (side = 255 / n_boxes): ---- 
  
  if (draw_boxes) {
    
    s_box <- 255 / max(1, n_boxes)   # box side (in RGB units)
    
    hs    <- s_box / 2               # half-side
    
    # Box line width: Box edge width (internal; not a user argument): 
    # Use 'lwd_box' if set to a fixed value, else scale to box size via n_boxes: 
    # Thin (e.g., .50) for many small boxes (n_boxes > 15),
    # thick (e.g., 1.0) for few large boxes (n_boxes < 5), interpolated linearly in between.
    # The current range [.50, 1.0] can be adjusted later (e.g., raise the upper bound to
    # 1.50 for bolder edges) by changing the two "1.0" constants (and the slope) below:
    
    lwd_box <- lwd_brd  # a numeric lwd_brd overrides the n_boxes-based scaling below
    
    if (is.null(lwd_box)) {
      
      lwd_box <- max(.50, min(1.0, 1.0 - .05 * (n_boxes - 5)))  # fit lwd_box to n_boxes
      
    }
    
    # Box-edge color: If 'col_brd' was not set, auto-pick a grey that CONTRASTS with
    # each box's own color (dark colors get a light grey edge, bright colors a dark grey):
    auto_brd <- is.null(col_brd)
    
    edge_col <- function(bcol) {
      
      if (!auto_brd) { return(col_brd) }  # honor an explicit col_brd
      
      rlu <- col_luminance(bcol, relative = TRUE)  # relative luminance (0...1), via shared helper
      
      # Map 'lum' to a CONTRASTING grey, but into a band that skips mid-grey, so that
      # intermediate (mid-luminance) boxes also get a clearly visible edge:
      # dark boxes (t < .50) -> a LIGHT edge in [.85, 1]; bright boxes (t >= .50) -> a DARK edge in [0, .15].
      gap <- .35  # half-width of the skipped mid band (edges avoid the range (.15, .85))
      
      if (rlu < .50) {
        
        grd <- (.50 + gap) + (.50 - gap) * (.50 - rlu) / .50  # rlu = 0 -> 1 ; rlu -> .50 -> .85 (light edge)
        
      } else {
        
        grd <- (.50 - gap) - (.50 - gap) * (rlu - .50) / .50  # rlu = .50 -> .15 ; rlu = 1 -> 0 (dark edge)
        
      }
      
      grDevices::grey(min(1, max(0, grd)), 1) # (restrict to [0, 1])
      
    }
    
    # (Shading, if enabled, is view-based: see draw_box() below.)
    
    # The 6 box faces: Outward normal 'n' + 4 corner sign-triples (in loop order):
    face_defs <- list(
      
      list(n = c( 0,  0,  1), v = list(c(-1,-1, 1), c( 1,-1, 1), c( 1, 1, 1), c(-1, 1, 1))),  # +B (top)
      list(n = c( 0,  0, -1), v = list(c(-1,-1,-1), c(-1, 1,-1), c( 1, 1,-1), c( 1,-1,-1))),  # -B (bottom)
      
      list(n = c( 1,  0,  0), v = list(c( 1,-1,-1), c( 1, 1,-1), c( 1, 1, 1), c( 1,-1, 1))),  # +R
      list(n = c(-1,  0,  0), v = list(c(-1,-1,-1), c(-1,-1, 1), c(-1, 1, 1), c(-1, 1,-1))),  # -R
      
      list(n = c( 0,  1,  0), v = list(c(-1, 1,-1), c(-1, 1, 1), c( 1, 1, 1), c( 1, 1,-1))),  # +G
      list(n = c( 0, -1,  0), v = list(c(-1,-1,-1), c( 1,-1,-1), c( 1,-1, 1), c(-1,-1, 1)))   # -G
      
    )
    
    # Scale a color's RGB brightness by factor f (keeping its alpha):
    shade_col <- function(col, f) {
      
      cc <- grDevices::col2rgb(col, alpha = TRUE)
      
      grDevices::rgb(cc[1] * f, cc[2] * f, cc[3] * f, cc[4], maxColorValue = 255)
      
    } # shade_col(). 
    
    # Draw 1 box (centered at cen = c(R, G, B), in base color 'bcol'):
    draw_box <- function(cen, bcol) {
      
      cen_d <- depth(cen[1], cen[2], cen[3])  # depth of the box centre (larger = nearer)
      
      # Per face: Projected 2D polygon, centroid depth, and how much it faces the viewer:
      polys <- lapply(face_defs, function(fd) {
        
        vc  <- do.call(rbind, lapply(fd$v, function(sgn) cen + hs * sgn))  # 4 x 3 corners
        cn  <- colMeans(vc)
        fdp <- depth(cn[1], cn[2], cn[3])
        
        list(xy = tr(vc[, 1], vc[, 2], vc[, 3]), 
             d = fdp, 
             vis = (fdp - cen_d))  # vis > 0: face nearer than centre (faces viewer); note: larger depth = nearer
        
      })
      
      # Face colors: Flat (default): true color on every face. shade = TRUE: the most
      # VIEWER-FACING face (the one actually seen) keeps the true color; faces turned away
      # are only gently darker (floor 0.85), so the visible color stays faithful:
      
      if (shade) {
        
        max_vis <- max(vapply(polys, function(p) p$vis, numeric(1)))
        
        if (max_vis <= 0) { max_vis <- 1 }  # safety (degenerate view) # nocov (defensive)
        
        for (k in seq_along(polys)) {
          
          polys[[k]]$col <- shade_col(bcol, 0.85 + 0.15 * (max(0, polys[[k]]$vis) / max_vis))
          
        } # for k.
        
      } else {
        
        for (k in seq_along(polys)) { polys[[k]]$col <- bcol }
        
      }
      
      brd <- edge_col(bcol)  # per-box edge color (auto-contrast grey, or explicit col_brd)
      
      # Draw faces back-to-front (painter's algorithm). Here LARGER depth = NEARER,
      # so we draw in increasing depth (farthest faces first, nearest last on top):
      polys <- polys[order(vapply(polys, function(p) p$d, numeric(1)), decreasing = FALSE)]
      
      for (p in polys) {
        
        graphics::polygon(p$xy$x, p$xy$y, col = p$col, border = brd, lwd = lwd_box)
        
      }
      
    } # draw_box(). 
    
    # Draw boxes: farthest-first (Note: ord is nearest-first, so reverse it) for correct overlap:
    for (i in rev(ord)) { 
      
      draw_box(c(R[i], G[i], B[i]), pt_cols[i]) 
      
    } # for i.
    
  } # if (draw_boxes).
  
  
  # (6b) Points: Draw the point coordinates (BEFORE the front frame layer, which may pass in front of them): ---- 
  
  pts <- tr(R, G, B)
  
  if (draw_pts) {
    
    pt_brd <- if (is.null(col_brd)) grey(.25, 1) else col_brd  # point border color (default: dark grey)
    
    if (pch %in% 21:25) {  # fillable symbols: Use bg for fill, col for border
      
      graphics::points(pts$x[ord], pts$y[ord], pch = pch,
                       bg = pt_cols[ord], col = pt_brd,
                       cex = cex_points, lwd = if (is.null(lwd_brd)) 1 else lwd_brd)
      
    } else {               # non-fillable symbols: Use col for the color
      
      graphics::points(pts$x[ord], pts$y[ord], pch = pch,
                       col = pt_cols[ord], cex = cex_points, lwd = if (is.null(lwd_brd)) 2 else lwd_brd)
      
    }
    
  } # f (draw_pts).
  
  
  # (6a*) FRONT layer of the cube frame: Draw the 3 near-corner edges (and any front-face
  # grid lines) ON TOP of lines, planes, and boxes (so that interior content recedes behind the
  # near frame), and AFTER the points, which occlude these lines as small spheres (so that a
  # front line passes in front of a point it crosses, but stops at a point it runs into). (The back-corner / silhouette edges were already drawn in Section 3,
  # except for boxes: then the entire frame is drawn here, after the boxes and occluded by them.)
  # Corner markers (Section 4) stay behind all content; the front edges stop at their outlines.
  # For boxes, occlude the near edges where a box covers them (so a box centred on an edge, e.g.,
  # at a cube corner, hides the segment it covers, and the edge stops at the box's outline). Each
  # box is reduced to its 2D silhouette (convex hull of the 8 projected corners) + nearest depth:
  
  box_clip <- NULL
  
  if (draw_boxes) {
    
    hs_b <- (255 / max(1, n_boxes)) / 2
    sgn  <- expand.grid(c(-1, 1), c(-1, 1), c(-1, 1))  # 8 corner sign-triples
    
    box_clip <- lapply(seq_len(n), function(k) {
      
      vx <- R[k] + hs_b * sgn[[1]];  vy <- G[k] + hs_b * sgn[[2]];  vz <- B[k] + hs_b * sgn[[3]]
      xy <- tr(vx, vy, vz)
      hh <- grDevices::chull(xy$x, xy$y)  # 2D outline (convex hull of projected corners)
      
      list(px = xy$x[hh], py = xy$y[hh], dmax = max(depth(vx, vy, vz)),  # outline + nearest corner
           lo = c(R[k], G[k], B[k]) - hs_b, hi = c(R[k], G[k], B[k]) + hs_b)  # 3D extent (for exact occlusion)
      
    })
    
  }
  
  # Corner markers (of show_corners) occlude the edges too, so that edges running into a corner stop
  # at its marker's outline (keeping the markers behind all color points and boxes, but in front of
  # the cube frame): Each marker (pch = 22) becomes a small 3D box at its corner (sized to match the
  # drawn marker), so that edges passing IN FRONT of a marker (e.g., in near edge-on views) are drawn:
  
  cnr_clip <- NULL
  
  if (show_corners) {
    
    vis_cnr <- rep(TRUE, nrow(corners))
    
    # A marker hidden by a box (drawn later, e.g., a box at that corner) cannot occlude any edge:
    for (b in box_clip) {
      vis_cnr <- vis_cnr & !hidden_by_box(corners$R, corners$G, corners$B, b$lo, b$hi)
    }
    
    # Half side of a marker square (in inches): A pch 22 square spans about .886 * .375 * cex * cin:
    half_in <- .5 * .886 * .375 * (cex_points * .70) * par("cin")[2] * 1.10  # (+10% for its border)
    usr <- par("usr");  pin <- par("pin")
    hx  <- half_in * (usr[2] - usr[1]) / pin[1]  # in user units (x)
    hy  <- half_in * (usr[4] - usr[3]) / pin[2]  # in user units (y)
    
    cnr_clip <- lapply(which(vis_cnr), function(k) {
      
      ck <- as.numeric(corners[k, ])
      
      hk <- half_in / view_scale(ck)  # half side of the marker box (in RGB units)
      
      list(px = cnr$x[k] + c(-hx, hx, hx, -hx), py = cnr$y[k] + c(-hy, -hy, hy, hy),  # 2D outline
           lo = ck - hk, hi = ck + hk, touch = TRUE)                                  # 3D extent
      
    })
    
  }
  
  if (draw_boxes) {  # box mode: the BACK layer of the frame, now occluded by the boxes
    
    draw_face_grid("back", boxes = box_clip)
    draw_inner_grid(boxes = box_clip)
    draw_cube_edges("back", boxes = c(box_clip, cnr_clip))
    
  }
  
  
  # Points occlude the front frame layer as small spheres (sized to match each drawn point), so that
  # front lines run in front of points they pass, but stop at points they run into (e.g., at corners):
  
  pt_clip <- NULL
  
  if (draw_pts) {
    
    usr <- par("usr");  pin <- par("pin")
    fx  <- pin[1] / (usr[2] - usr[1]);  fy <- pin[2] / (usr[4] - usr[3])  # inches per user unit (x, y)
    r_in <- .5 * .375 * cex_points * par("cin")[2] * 1.05                # point radius (in inches, + border)
    
    pt_clip <- lapply(seq_len(n), function(k) {
      
      ctr <- c(R[k], G[k], B[k])
      p0  <- tr(ctr[1], ctr[2], ctr[3])
      rad <- r_in / view_scale(ctr)                           # sphere radius (in RGB units)
      ang <- seq(0, 2 * pi, length.out = 25)[-25]
      list(px = p0$x + (r_in / fx) * cos(ang), py = p0$y + (r_in / fy) * sin(ang),  # 2D disk outline
           ctr = ctr, rad = rad)
      
    })
    
  }
  
  # Back-layer edges and face-grid lines were drawn before the points, but may pass in front of a
  # point (e.g., the near edge of a face seen nearly edge-on): Re-draw only those parts that lie
  # over a point and in front of it (so that lines running into a point still stop at its outline):
  
  if (draw_pts && !draw_boxes) {
    
    draw_face_grid("back", boxes = pt_clip, only_over = TRUE)
    draw_cube_edges("back", boxes = pt_clip, only_over = TRUE)
    
  }
  
  draw_cube_edges("front", boxes = c(box_clip, cnr_clip, pt_clip))
  draw_face_grid("front", boxes = c(box_clip, pt_clip))
  
  
  
  # (6c) Point labels (slightly above each point / box):  ----
  
  if (!is.null(pt_lbls)) {
    
    lbl_off <- if (draw_boxes) 1.2 else .70  # lift labels clear of the cube
    
    graphics::text(pts$x, pts$y, 
                   labels = pt_lbls,
                   pos = 3, 
                   offset = lbl_off, 
                   cex = cex_lbl, 
                   col = grey(.10, 1))
    
  }
  
  
  ## (7) Add title: ------
  
  if (!is.null(main) && !is.na(main) && nchar(main) > 0) {
    
    graphics::title(main = main, adj = 0, line = 1, font.main = 1, cex.main = 1.2)
    
  }
  
  
  ## (8) Return projection matrix (invisibly): ------
  
  invisible(pmat)
  
} # plot_cube().


## Check: ------

# # Basics:
# plot_cube("deepskyblue")
# plot_cube(c("red", "green", "blue"))
# plot_cube(c("black", "white", "grey"))
#
# # unikn colors:
# plot_cube(pal_unikn)
# plot_cube(pal_seeblau, main = "Seeblau in RGB space")
# plot_cube(usecol(c(rev(pal_seeblau), "white", pal_pinky)), 
#           type = "b", line_connect = "path", lwd_line = 5)
#
# # Labels (names / rgb / hex, or combinations):
# plot_cube(c("red", "gold", "forestgreen"))                        # names (default)
# plot_cube(c("red", "gold", "forestgreen"), labels = "rgb")
# plot_cube(c("red", "gold", "forestgreen"), labels = "hex")
# plot_cube(c("red", "gold", "forestgreen"), labels = c("names", "rgb", "hex"))
# plot_cube(pal_seeblau, labels = "no")                             # no labels
#
# # Lines (all pairs / disjoint pairs / path) and planes:
# plot_cube(c("red", "gold", "forestgreen"), type = "b", lwd_line = 4)           # all pairs (default)
# plot_cube(c("black","red","gold","deepskyblue"), type = "b", lwd_line = 4)     # all pairs (6 lines)
# plot_cube(c("red","cyan","green","magenta"), type = "b", line_connect = "pairs")  # 2 disjoint pairs
# plot_cube(pal_unikn, type = "b", line_connect = "path")                        # connecting path
# plot_cube(c("red", "green", "blue"), type = "plane")                           # gamut plane


## Done: ------

# - Option cube of seecol() passes current colors on to plot_cube() with labels.
# - Points: Plot colors as points in the RGB cube (type = "p").
# - Labels: By names / RGB / HEX values (or combinations); only provided points labeled.
# - Axes: Customizable titles + numeric value ticks (0 to 255).
# - Grid: Optional reference grid on the cube's faces (grid_faces: "base"/"all")
#         and/or across its volume (grid_inner); positioned by grid_at ("ticks" / k / vector).
#         The 'grid' switch enables a default combination.
# - Lines: Connect colors by (gradient) lines (type = "l" / "b"), with adjustable
#          thickness (lwd_line) and "all" (all pairs) / "pairs" (disjoint pairs) / "path" connections.
# - Planes: Span a (gradient-filled) plane through >= 3 colors (type = "plane").
# - Grouped: Pass x as a list of groups to control WHICH colors link: Each group
#            is drawn by size (1 = point, 2 = line, 3 = plane, 4+ = path); defining points shown.
# - Shadows: Project points onto cube faces (shadows = "floor"/"back"/"side"/"all").
# - Boxes: Plot colors as 3D boxes (type = "box"); box side = 255 / n_boxes.
#          Faces show the true color (flat) by default; shade = TRUE adds a 3D light effect.


# - Plane outline: Drawn along the outer edges only (no inner fan diagonals), as gradient
#   (or solid col_line) lines of a separate, thin width (lwd_outline; 0: no outline).

# - Names: Accept names of unikn palettes in 'x' (e.g., "seeblau" or "pal_seeblau", also in vectors
#          and lists), via resolve_pal_names(). [2026-12-26]


# ToDo next: ------

# - ToDo 1: Fix bug: 
#           A - done: type = "auto" now draws groups of 4+ colors (e.g., palettes) as paths (as type = "b"),
#               rather than as (generally non-planar) planes: 1 = point, 2 = line, 3 = plane, 4+ = path. [2026-12-14]
#           B - done: seecol(cube = TRUE) now shows several palettes as paths (type = "b"), rather than
#               falling back to the comparison view. [2026-12-14]

# - ToDo 2: Align plot_cube() with seecol() options and descriptions:
#           A - done: plot_cube() now provides col_bg, col_brd (default NULL: automatic), and lwd_brd
#               (as seecol() and plot_swatch()); seecol(cube = ...) passes them on. [2026-12-14]


# ToDo in future: ------

# - Allow other color models (e.g., HSV) as alternative axes.
# - Gradient-fill planes using a finer (adaptive) tessellation near edges.


## eof. ------------------------------------------
