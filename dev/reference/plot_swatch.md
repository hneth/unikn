# Plot colors as a swatch (in various layouts and shapes)

`plot_swatch` shows one or more color palettes as a traditional color
swatch: each color is drawn as a shape (square, rectangle, circle, or
`pch` symbol) and the colors are arranged in a `layout` (as a grid,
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
  ncol = NULL,
  nrow = NULL,
  asp = NULL,
  col_bg = NULL,
  col_brd = NULL,
  lwd_brd = NULL,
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
  [`seecol`](https://hneth.github.io/unikn/dev/reference/seecol.md).
  Default: `pal = "unikn_all"`.

- n:

  Number of colors to use (per palette). Default: `n = "all"` (i.e., use
  all colors).

- alpha:

  Opacity (in `[0, 1]`). Default: `alpha = NA` (i.e., no transparency).

- layout:

  Arrangement of colors: `"grid"` (a 2D lattice filling the plotting
  area), `"line"` (one row per palette), `"donut"` (a ring, with a
  central hole), or `"pie"` (a disc, reaching the center). Default:
  `layout = "auto"` (i.e., `"grid"` for a single palette, `"line"` for
  multiple palettes).

- shape:

  How each color is marked: `"square"` (default), `"rect"`, `"circle"`,
  or a fillable `pch` symbol (21:25) — drawn as discrete marks; or
  `"none"` (i.e., `NA`) for continuous regions (seamless cells, or solid
  pie/donut sectors). Default: `shape = "square"`.

- labels:

  Which per-color labels to show: any of `"nr"` (the color's index in
  the original, unsorted palette — so it tracks each color when `order`
  re-arranges them), `"name"`, `"hex"`, `"rgb"` (as a combination),
  `"all"` (a shortcut for `"nr"`, `"name"`, `"hex"`, and `"rgb"`), a
  custom character vector, or `NA`/`"no"` (for none). Placement adapts
  to the layout: centered inside the marks of a `"grid"`, or on the
  sectors/marks of a `"pie"`/`"donut"` ring (with a contrasting text
  color); below each band in a `"line"` layout (rotated 45 degrees when
  bands become too thin). Default: `labels = NULL` (i.e., context-aware:
  none in a `"grid"`; names in a `"line"`, `"donut"`, or continuous
  `"pie"`; color indices in a packed `"pie"`). As a special case, a
  `"grid"` of only a few colors (up to 4) shows each color large with
  its full labels (nr/name/hex/rgb) below.

- label_pos:

  Where to place labels (relative to each color mark): `"center"`
  (inside the mark, with contrasting text), `"below"` (in a strip
  beneath the mark), or `"outside"` (radially outside, for
  `"pie"`/`"donut"` rings). Positions that do not apply to a layout fall
  back to its default. Default: `label_pos = "auto"` (i.e., per layout:
  centered in a `"grid"`, below each band in a `"line"`, on the ring for
  `"pie"`/`"donut"`).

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

- ncol, nrow:

  Number of columns/rows (for `layout = "grid"`). Default: `NULL` (i.e.,
  derived to fill the plotting area).

- asp:

  Aspect ratio of the plot. Default: `asp = NULL` (i.e., fill the
  plotting area for grids/lines; `asp = 1` is enforced for
  `"pie"`/`"donut"` and can be set to `1` for a square grid).

- col_bg:

  Background color. Default: `col_bg = NULL`.

- col_brd:

  Border color of color marks. Default: `col_brd = NULL`.

- lwd_brd:

  Line width of mark borders. Default: `lwd_brd = NULL`.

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

The resolved palette(s), invisibly (as a named list).

## Details

`plot_swatch` is a swatch-oriented sibling of
[`seecol`](https://hneth.github.io/unikn/dev/reference/seecol.md) (which
views and compares palettes as rows of boxes) and
[`plot_cube`](https://hneth.github.io/unikn/dev/reference/plot_cube.md)
(which views colors in a 3D RGB cube). Like both, it accepts either a
single palette or a list of palettes (for comparison), and it can be
reached via `seecol(pal, swatch = TRUE)`.

Two arguments control the display and are fully orthogonal: `shape` sets
how each color is *marked*, and `layout` sets *where* colors are placed.
Setting `shape = "none"` draws colors as continuous regions (seamless
cells, or solid pie/donut sectors) rather than as discrete marks.

The default (`layout = "grid"`, `shape = "square"`) fills the plotting
area with a lattice of color squares separated by thin gaps (a dense
field of color patches).

## See also

[`seecol`](https://hneth.github.io/unikn/dev/reference/seecol.md) for
viewing and comparing color palettes;
[`plot_cube`](https://hneth.github.io/unikn/dev/reference/plot_cube.md)
for viewing colors in a 3D RGB cube;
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
plot_swatch(pal_unikn_pref)                    # default: A grid of squares (filling the canvas)

plot_swatch(pal_unikn_pref, asp = 1)           # grid of squares

plot_swatch(pal_unikn_pref, shape = "circle")  # grid of circles

plot_swatch(pal_seeblau, layout = "line", labels = c("name", "rgb"))  # line (with labels)


# Special case: A few colors (up to 4) are shown large, with full labels:
plot_swatch(c(Seeblau, "deepskyblue", Pinky, "deeppink"))  # unikn vs. base R variants


# Grid variants:
set.seed(42)  # (sampling vivid R colors from colors():
vivcol <- grep("gray|grey|black|white", colors(), value = TRUE, invert = TRUE)
plot_swatch(sample(vivcol, 16), asp = 1)                    # 4x4 grid (squares)

plot_swatch(sample(vivcol, 25), asp = 1, shape = "none")    # 5x5 seamless field

plot_swatch(sample(vivcol, 36), asp = 1, shape = "circle")  # 6x6 grid of circles

plot_swatch(sample(vivcol, 49), asp = 1, shape = "square")  # 7x7 grid of squares


# Pie and donut layouts:
plot_swatch(sample(vivcol, 10), layout = "pie", shape = NA)          # pie chart

plot_swatch(sample(vivcol, 10), layout = "pie", shape = "circle")    # ring of circles

plot_swatch(sample(vivcol, 10), layout = "donut", shape = NA)        # donut 

plot_swatch(sample(vivcol, 10), layout = "donut", shape = "square")  # donut of squares


# Comparing palettes (as concentric rings / stacked lines):
plot_swatch(list(pal_seeblau, pal_pinky, pal_seegruen), layout = "line")

plot_swatch(list(pal_seeblau, pal_bordeaux, pal_petrol), layout = "donut", shape = NA)


# Ordering colors (with "nr" referring to index in original/unsorted palette):
plot_swatch(sample(vivcol, 25), order = "hue", layout = "line")         # sort by hue

plot_swatch(sample(vivcol, 36), order = "lum", labels = "nr", asp = 1)  # sort by luminance

```
