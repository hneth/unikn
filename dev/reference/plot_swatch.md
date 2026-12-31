# Plot colors as a swatch (in various layouts and shapes)

`plot_swatch` shows one or more color palettes as a traditional color
swatch: each color is drawn as a shape (square, rectangle, circle, or
`pch` symbol) and the colors are arranged in a `layout` (as tiles, a
line, donut, or pie).

## Usage

``` r
plot_swatch(
  pal = "unikn_all",
  n = "all",
  alpha = NA,
  layout = "auto",
  shape = "square",
  labels = NULL,
  label_pos = "auto",
  order = "keep",
  gap = NULL,
  size = 1,
  adj_x = 0,
  adj_y = 0,
  angle = 0,
  layer = "keep",
  ncol = NULL,
  nrow = NULL,
  asp = NULL,
  rotate = 0,
  flip = FALSE,
  col_bg = NULL,
  col_brd = NULL,
  lwd_brd = NULL,
  mark_bg_match = TRUE,
  grid = FALSE,
  grid_position = "center",
  col_grid = grey(0.5, 0.5),
  lwd_grid = 0.6,
  main = NA,
  sub = NULL,
  mar_note = NA,
  pal_names = NA,
  seed = NULL,
  ...
)
```

## Arguments

- pal:

  A color palette (as a vector of colors), a list of palettes (for
  comparison), or a palette keyword (e.g., `"unikn_all"`), as in
  [`seecol`](https://hneth.github.io/unikn/dev/reference/seecol.md). The
  names of **unikn** palettes can also be provided as characters (e.g.,
  `"seeblau"` or `"pal_seeblau"`). Default: `pal = "unikn_all"`.

- n:

  Number of colors to use (per palette). Default: `n = "all"` (i.e., use
  all colors).

- alpha:

  Opacity (in `[0, 1]`). Default: `alpha = NA` (i.e., no transparency).

- layout:

  Arrangement of colors, with options: `"line"` (one row per palette),
  `"tile"` (a 2D lattice of tiles filling the plotting area), `"donut"`
  (a ring, with a central hole), or `"pie"` (a disc, reaching the
  center). Default: `layout = "auto"` (i.e., `"tile"` for a single
  palette, `"line"` for multiple palettes).

- shape:

  How each color is marked/shaped, with options: `"square"` (default),
  `"rect"`, `"circle"`, or a fillable `pch` symbol (21:25) — drawn as
  discrete marks; or `"none"` (i.e., `NA`) for continuous regions
  (seamless cells, or solid pie/donut sectors). A *vector* of such shape
  values (one per color, recycled to the length of `pal`) assigns a
  different shape to each color (e.g., mixing circles and squares in one
  array/swatch). This way of mixing shapes is supported for a single
  color palette in the `"tile"` and `"line"` layouts (but not for
  `"none"` per color). Default: `shape = "square"`.

- labels:

  Which per-color labels to show: Any of `"nr"` (the color's index in
  the original, unsorted palette — so it tracks each color when `order`
  re-arranges them), `"name"`, `"hex"`, `"rgb"` (as a combination),
  `"all"` (a shortcut for `"nr"`, `"name"`, `"hex"`, and `"rgb"`), a
  custom character vector, or `NA`/`"no"` (for none). Placement adapts
  to the layout: centered inside the marks of a `"tile"` layout, or on
  the sectors/marks of a `"pie"`/`"donut"` ring (with a contrasting text
  color); below each band in a `"line"` layout (rotated 45 degrees when
  bands become too thin). Default: `labels = NULL` (i.e., context-aware:
  no labels in a `"tile"` layout; names in a `"line"`, `"donut"`, or
  continuous `"pie"`; color indices in a packed `"pie"`). As a special
  case, a `"tile"` layout of only a few colors (up to 4) shows each
  color large with its full labels (nr/name/hex/rgb) below.

- label_pos:

  Where to place labels (relative to each color mark): `"center"`
  (inside the mark, with contrasting text), `"below"` (in a strip
  beneath the mark), or `"outside"` (radially outside, for
  `"pie"`/`"donut"` rings). Positions that do not apply to a layout fall
  back to its default. Default: `label_pos = "auto"` (i.e., per layout:
  centered in a `"tile"` layout, below each band in a `"line"`, on the
  ring for `"pie"`/`"donut"`).

- order:

  Color order: `"keep"` (default), `"rev"`, `"shuffle"`, a custom
  numeric index, or any
  [`sortpal`](https://hneth.github.io/unikn/dev/reference/sortpal.md)
  criterion (e.g., `"lum"`, `"hue"`, `"hex"`). Default:
  `order = "keep"`.

- gap:

  Space between color marks (as a fraction of a cell or segment, in
  `[0, 1]`). Default: `gap = NULL` (i.e., a thin gap for discrete
  shapes, no gap for `shape = "none"`).

- size:

  Shape size, as a factor that multiplies each mark's default size
  (which fits its cell/segment, net of `gap`): `size = 1` is the default
  size, values below 1 shrink, and values above 1 grow (possibly
  overlapping). A value of `0` hides the corresponding mark (and its
  label) entirely, leaving its position (and any reference `grid`)
  unchanged. A scalar value uniformly re-sizes all marks (in any
  `layout`); a vector value individually re-sizes each color/shape
  (recycled to the number of colors/shapes), but is only supported for a
  single color palette in the `"tile"` and `"line"` layouts (as for
  `shape`). Note that `pch` symbols keep a small minimum size (so they
  stay visible), and continuous sectors (`shape = "none"` for
  `"pie"`/`"donut"`) are unaffected. Default: `size = 1`.

- adj_x, adj_y:

  Horizontal and vertical adjustment (nudging) of the positions of color
  marks/shapes and their labels, in units of cells (positive values
  shift marks to the right and up, respectively). One unit corresponds
  to the width/height of a tile (for `layout = "tile"`), the width of a
  color position and the height of a band (for `"line"`), or the default
  size of a mark (for `"pie"` and `"donut"`). A scalar value shifts all
  marks by the same amount; a vector value individually shifts each
  color/shape (in the order of their positions, recycled to the number
  of colors/shapes), but is only supported for a single color palette.
  Labels are shifted with their marks (except that labels below the
  marks of a `"line"` layout remain on a common baseline, i.e., only
  follow `adj_x`). Shifted marks can extend into the plot margins, but
  any reference `grid` is not shifted. Continuous shapes (i.e.,
  `shape = "none"`) are not shifted (with a message). Default:
  `adj_x = 0` and `adj_y = 0` (i.e., no adjustment).

- angle:

  Rotation angle of `"square"` and `"rect"` shapes (in degrees,
  counterclockwise, around the center of each mark/shape). A scalar
  value rotates all marks by the same angle (in any `layout`); a vector
  value individually rotates each color/shape (in the order of their
  positions, recycled to the number of colors/shapes), but is only
  supported for a single color palette. Rotating a mark preserves its
  side lengths, so that rotated marks may overlap (use `size` or `gap`
  to adjust this, and `layer` to change the drawing order). Labels are
  not rotated. Other shapes (i.e., `"circle"`, `pch` symbols, and
  `"none"`) are *not* rotated (with a message). Default: `angle = 0`
  (i.e., no rotation).

- layer:

  Drawing order of the color marks, which determines which marks lie on
  top where marks overlap (e.g., for `size > 1`). Options are a keyword
  (`"keep"`: in the order of their positions; `"rev"`: in reversed
  order; `"size"`: larger marks first, so that smaller marks remain
  visible on top), or a numeric rank value per color (of the original,
  unsorted palette, recycled to its length): Marks with lower ranks are
  drawn first (at the bottom), marks with higher ranks are drawn last
  (on top), and ties keep their position order. Unlike `order` (which
  re-arranges the positions of colors), `layer` only changes the drawing
  order (i.e., the positions stay the same). Labels are always drawn on
  top of all marks. A vector of ranks is only supported for a single
  color palette. Default: `layer = "keep"`.

- ncol, nrow:

  Number of columns/rows (for `layout = "tile"`). Default: `NULL` (i.e.,
  derived to fill the plotting area).

- asp:

  Aspect ratio of the plot. Default: `asp = NULL` (i.e., fill the
  plotting area for tiles/lines; `asp = 1` is enforced for
  `"pie"`/`"donut"` and can be set to `1` for square tiles).

- rotate:

  Rotation angle of the entire layout (in degrees, counterclockwise). In
  `"tile"` and `"line"` layouts, `rotate` must be a multiple of `90`
  (e.g., `90`, `-90`, or `180`), whereas `"pie"` and `"donut"` layouts
  can be rotated by any value. Only the positions of colors are rotated:
  Shapes, labels, and names stay upright, and `adj_x`, `adj_y`, and
  `angle` refer to the plot as shown. Importantly, `ncol` and `nrow`
  describe a `"tile"` layout *before* it is flipped or rotated. Default:
  `rotate = 0` (i.e., no rotation).

- flip:

  Flip the entire layout (before any rotation)? In `"tile"` and `"line"`
  layouts, `flip = TRUE` swaps rows and columns (i.e., tiles are filled
  by column, and palettes are shown as vertical bands, from left to
  right). In `"pie"` and `"donut"` layouts, `flip = TRUE` reverses the
  direction of colors (i.e., counterclockwise). Default: `flip = FALSE`.

- col_bg:

  Color of plot background. Default: `col_bg = NULL` (i.e., the current
  background color, `par("bg")`).

- col_brd:

  Color of shape borders (i.e., of the color marks). When
  `col_brd = NULL` (the default), shapes are borderless, except that any
  shape whose fill color matches the background color `col_bg` gains a
  subtle `col_grid` border, so that it remains visible (unless
  `mark_bg_match = FALSE`). A vector `col_brd` assigns one border color
  per color (recycled to the number of colors, with `NA` elements
  leaving a mark borderless). A vector input is only supported for a
  single color palette in the `"tile"` and `"line"` layouts. Default:
  `col_brd = NULL`.

- lwd_brd:

  Line width of shape borders (i.e., of the color marks). Setting only
  `col_brd` uses `lwd_brd = 1`; setting only `lwd_brd` uses
  `col_brd = "grey50"`; an invalid `lwd_brd` (not a positive number) is
  ignored (each with a message, as in
  [`seecol`](https://hneth.github.io/unikn/dev/reference/seecol.md),
  `plot_swatch`, and
  [`plot_cube`](https://hneth.github.io/unikn/dev/reference/plot_cube.md)).
  A vector `lwd_brd` assigns one border width per color (recycled),
  under the same conditions as a vector input to `col_brd`. Default:
  `lwd_brd = NULL`.

- mark_bg_match:

  Border a color mark/shape whose fill color matches the background
  color `col_bg` with a subtle `col_grid` border, so that it remains
  visible? When `mark_bg_match = FALSE`, such a mark is left borderless
  (and thus blends into the background). Only affects marks without an
  explicit `col_brd` (which would take precedence). Default:
  `mark_bg_match = TRUE`.

- grid:

  Show a reference grid (drawn behind the color shapes/marks)? The grid
  fits each `layout`: Grid lines for a `"tile"` layout, short tick marks
  below each band of a `"line"`, and rings for `"pie"`/`"donut"` layouts
  with marks (but no grid for continuous sectors, i.e.,
  `shape = "none"`). Default: `grid = FALSE`.

- grid_position:

  Position of grid lines (if `grid = TRUE`): `"center"` (through the
  centers of the color marks, as in
  [`seecol`](https://hneth.github.io/unikn/dev/reference/seecol.md)) or
  `"boundary"` (along the boundaries between marks). Default:
  `grid_position = "center"`.

- col_grid:

  Color of grid lines. Default: `col_grid = grey(.50, .50)`.

- lwd_grid:

  Line width of grid lines. Default: `lwd_grid = .60`.

- main:

  Main plot title. Default: `main = NA` (i.e., no title; set a character
  string to show one).

- sub:

  Plot subtitle (on bottom). Default: `sub = NULL`.

- mar_note:

  Optional margin note (on bottom right). Default: `mar_note = NA`
  (i.e., no margin note).

- pal_names:

  Names of color palettes (as a character vector). Default:
  `pal_names = NA`.

- seed:

  Optional random seed (for `order = "shuffle"`). Default:
  `seed = NULL`.

- ...:

  Additional arguments passed to `plot.default`.

## Value

The plotted colors (in their plotted order), invisibly: A (named) vector
of colors for a single palette, or a named list of such vectors for
several palettes (as in
[`seecol`](https://hneth.github.io/unikn/dev/reference/seecol.md)).

## Details

`plot_swatch` provides the **swatch view** of colors, showing *how*
colors look together. It complements the **standard view** of
[`seecol`](https://hneth.github.io/unikn/dev/reference/seecol.md)
(showing *what* each color is: its name, HEX and RGB values, and
position) and the **cube view** of
[`plot_cube`](https://hneth.github.io/unikn/dev/reference/plot_cube.md)
(showing *where* colors lie relative to each other in 3D RGB space).
Like both, it accepts either a single palette or a list of palettes (for
comparison), and it can be reached via `seecol(pal, swatch = TRUE)`.

Two arguments control the display and are fully orthogonal: `shape` sets
how each color is *marked*, and `layout` sets *where* colors are placed.
Setting `shape = "none"` draws colors as continuous regions (seamless
cells, or solid pie/donut sectors) rather than as discrete marks.

The default (`layout = "tile"`, `shape = "square"`) fills the plotting
area with a lattice of color squares separated by thin gaps (a dense
field of color patches).

## See also

[`seecol`](https://hneth.github.io/unikn/dev/reference/seecol.md) for
the standard view (what each color is: names, HEX and RGB values);
[`plot_cube`](https://hneth.github.io/unikn/dev/reference/plot_cube.md)
for the cube view (where colors lie in 3D RGB space);
[`usecol`](https://hneth.github.io/unikn/dev/reference/usecol.md) for
using color palettes;
[`sortpal`](https://hneth.github.io/unikn/dev/reference/sortpal.md) for
sorting colors;
[`newpal`](https://hneth.github.io/unikn/dev/reference/newpal.md) for
defining new color palettes.

Other color functions:
[`ac()`](https://hneth.github.io/unikn/dev/reference/ac.md),
[`demopal()`](https://hneth.github.io/unikn/dev/reference/demopal.md),
[`grepal()`](https://hneth.github.io/unikn/dev/reference/grepal.md),
[`newpal()`](https://hneth.github.io/unikn/dev/reference/newpal.md),
[`plot_cube()`](https://hneth.github.io/unikn/dev/reference/plot_cube.md),
[`seecol()`](https://hneth.github.io/unikn/dev/reference/seecol.md),
[`shades_of()`](https://hneth.github.io/unikn/dev/reference/shades_of.md),
[`simcol()`](https://hneth.github.io/unikn/dev/reference/simcol.md),
[`sortpal()`](https://hneth.github.io/unikn/dev/reference/sortpal.md),
[`usecol()`](https://hneth.github.io/unikn/dev/reference/usecol.md)

## Examples

``` r
# Basics:
plot_swatch(pal_unikn_pref)                 # default: Tiles of squares (filling the canvas)

plot_swatch(pal_unikn_pref, labels = "name", asp = 1)                 # labeled square tiles

plot_swatch(pal_unikn_pref, labels = "nr", shape = "circle", asp = 1) # labeled circles


# Note two pragmatic defaults: 
# 1: A color matching the background color col_bg gains a border:
plot_swatch(pal_unikn, main = "Automatic shape borders")  

# 2: A small set of colors (< 5) are shown larger, with full labels:
plot_swatch(c(Seeblau, "deepskyblue", Pinky, "deeppink"),  # unikn vs. base R variants
            main = "A small set of (1 to 4) colors")  


# Tile variants:
set.seed(42)  # (sampling vivid R colors from colors():
vivcol <- grep("gray|grey|black|white", colors(), value = TRUE, invert = TRUE)
plot_swatch(sample(vivcol, 16), asp = 1)                    # 4x4 tiles (squares)

plot_swatch(sample(vivcol, 25), asp = 1, shape = "none")    # 5x5 seamless field

plot_swatch(sample(vivcol, 36), asp = 1, shape = "circle")  # 6x6 tiles of circles

plot_swatch(sample(vivcol, 49), asp = 1, shape = "square")  # 7x7 tiles of squares


# Pie and donut layouts:
plot_swatch(sample(vivcol, 10), layout = "pie", shape = NA)        # pie chart

plot_swatch(sample(vivcol, 10), layout = "pie", shape = "circle")  # ring of circles

plot_swatch(sample(vivcol, 10), layout = "donut", shape = NA)      # donut 

plot_swatch(sample(vivcol, 10), layout = "donut", shape = 23)      # donut of symbols


# Comparing palettes (as stacked lines / concentric rings):
plot_swatch(list(pal_seeblau, pal_pinky, pal_seegruen),  layout = "line")

plot_swatch(list(pal_seeblau, pal_bordeaux, pal_petrol), layout = "donut", shape = NA)


# Ordering colors (with "nr" referring to index in original/unsorted palette):
plot_swatch(sample(vivcol, 25), order = "hue", layout = "line")         # sort by hue

plot_swatch(sample(vivcol, 36), order = "lum", labels = "nr", asp = 1)  # sort by luminance


# Drawing order (layer for overlapping marks/shapes):
plot_swatch(pal_unikn_pref, size = 2, labels = "nr", layer = "rev")  # reverse default order

plot_swatch(pal_unikn_pref, shape = "circle", size = c(1, 2, 1.5),
            labels = "nr", layer = "size")             # larger marks first (smaller on top)

plot_swatch(pal_unikn_pref, size = 1.6, labels = "nr", 
            layer = c(1, 8, 2, 3, 9, 7, 4, 6, 5))      # draw in order (by rank)


# Adjusting/nudging positions (adj_x/adj_y, in cell/shape units):
plot_swatch(pal_unikn_pref, ncol = 3, gap = .1, asp = 1, 
            adj_x = c(-.05, 0, .05), adj_y = c(-.05, 0, .05))  # recycled

plot_swatch(pal_unikn_pref, layout = "line", shape = "circle", adj_y = c(-.1, 0, .1))


# Orienting layouts (flip and rotate):
plot_swatch(pal_unikn, layout = "line", rotate = -90)                     # vertical (top to bottom)

plot_swatch(list(pal_seeblau, pal_pinky, pal_seegruen), flip = TRUE)      # compare palette columns

plot_swatch(pal_unikn_pref, ncol = 3, labels = "nr", asp = 1, flip = TRUE)  # fill tiles by column

plot_swatch(pal_unikn_pref, layout = "pie", shape = NA, rotate = 45)      # rotate by any angle


# Rotating (angle for rect/square shapes):
plot_swatch(pal_unikn_pref, angle = 45, size = .8, asp = 1)         # constant value 

plot_swatch(pal_unikn_pref, angle = seq(0, 80, by = 10), asp = 1)   # an angle per color

plot_swatch(pal_unikn_pref, angle = c(0, -10, +10), asp = 1)        # recycling


# Reference grids (by layout):
plot_swatch(sample(vivcol, 16), asp = 1, grid = TRUE)                    # through mark centers

plot_swatch(sample(vivcol, 16), asp = 1, grid = TRUE, grid_position = "boundary")  # between marks

plot_swatch(list(pal_seeblau, pal_pinky, pal_petrol), grid = TRUE)       # ticks below bands

plot_swatch(list(pal_seeblau, pal_pinky, pal_petrol), layout = "pie",    # rings 
            shape = 23, grid = TRUE)      

```
