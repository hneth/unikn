# Sort colors by a criterion

`sortpal` sorts (a vector or palette of) colors `x` by some criterion
`by`.

## Usage

``` r
sortpal(x, by = "lum", decreasing = TRUE, plot = FALSE)
```

## Arguments

- x:

  A vector of R color names or HEX codes, or a color palette (e.g., a
  named color vector or data frame of colors).

- by:

  Criterion for sorting colors (as a character string). Options include:

  - `"lum"`: perceived luminance (brightness), the default;

  - `"rgb"` (or `"rbg"`, `"grb"`, `"gbr"`, `"brg"`, `"bgr"`): RGB
    coordinates, sorted by the 3 color channels in the order of the
    letters;

  - `"hue"`, `"sat"`, `"val"`: HSV coordinates;

  - `"alpha"`: color transparency;

  - `"name"`: color name (alphabetically);

  - `"hex"`: HEX code (alphabetically).

  Default: `by = "lum"`.

- decreasing:

  Boolean: Sort in decreasing order? Note: For `"name"` and `"hex"` the
  natural default is ascending (A to Z), so `decreasing` is inverted for
  these two criteria. Default: `decreasing = TRUE`.

- plot:

  Boolean: Plot the output (using
  [`seecol`](https://hneth.github.io/unikn/dev/reference/seecol.md))?
  Default: `plot = FALSE`.

## Details

The default criterion `by = "lum"` sorts colors by their perceived
luminance (i.e., brightness, from light to dark).

Alternative criteria sort colors by their RGB coordinates (in a
precedence order specified as `"rgb"`, `"rbg"`, `"grb"`, `"gbr"`,
`"brg"`, or `"bgr"`), their HSV coordinates (`"hue"`, `"sat"`, or
`"val"`), their transparency (`"alpha"`), or alphabetically by color
name (`"name"`) or HEX code (`"hex"`).

By default, numeric criteria sort from high to low (e.g., luminance from
light to dark), whereas `"name"` and `"hex"` sort alphabetically (A to
Z); setting `decreasing = FALSE` reverses either default order.

If `plot = TRUE`, `sortpal` also visualizes the sorted colors (by
passing its result to
[`seecol`](https://hneth.github.io/unikn/dev/reference/seecol.md), as a
side-effect).

## See also

[`seecol`](https://hneth.github.io/unikn/dev/reference/seecol.md) for
viewing and comparing color palettes;
[`usecol`](https://hneth.github.io/unikn/dev/reference/usecol.md) for
using color palettes;
[`simcol`](https://hneth.github.io/unikn/dev/reference/simcol.md) for
finding similar colors;
[`grepal`](https://hneth.github.io/unikn/dev/reference/grepal.md) for
finding colors by name;
[`shades_of`](https://hneth.github.io/unikn/dev/reference/shades_of.md)
for defining shades of a given color;
[`ac`](https://hneth.github.io/unikn/dev/reference/ac.md) for adjusting
color transparency;
[`pal_unikn`](https://hneth.github.io/unikn/dev/reference/pal_unikn.md)
for the default uni.kn color palette.

Other color functions:
[`ac()`](https://hneth.github.io/unikn/dev/reference/ac.md),
[`demopal()`](https://hneth.github.io/unikn/dev/reference/demopal.md),
[`grepal()`](https://hneth.github.io/unikn/dev/reference/grepal.md),
[`newpal()`](https://hneth.github.io/unikn/dev/reference/newpal.md),
[`plot_cube()`](https://hneth.github.io/unikn/dev/reference/plot_cube.md),
[`seecol()`](https://hneth.github.io/unikn/dev/reference/seecol.md),
[`shades_of()`](https://hneth.github.io/unikn/dev/reference/shades_of.md),
[`simcol()`](https://hneth.github.io/unikn/dev/reference/simcol.md),
[`usecol()`](https://hneth.github.io/unikn/dev/reference/usecol.md)

## Examples

``` r
sortpal(c("white", "black", "gold", "steelblue"))  # by luminance (default)
#> [1] "white"     "gold"      "steelblue" "black"    
sortpal(pal_unikn, by = "hue")                      # by hue (HSV)
#>  [1] "#008ECE" "#59C7EB" "#00A9E0" "#CCEEF9" "#A6E1F4" "#FFFFFF" "#E5E5E5"
#>  [8] "#CCCCCC" "#999999" "#666666" "#000000"
sortpal(pal_unikn, by = "lum", decreasing = FALSE)  # by luminance (dark to light)
#>  [1] "#000000" "#666666" "#008ECE" "#00A9E0" "#999999" "#59C7EB" "#CCCCCC"
#>  [8] "#A6E1F4" "#E5E5E5" "#CCEEF9" "#FFFFFF"

# Sort by RGB coordinates (with precedence order):
sortpal(pal_unikn_pref, by = "gbr")
#> [1] "#EFDC60" "#59C7EB" "#9AA0A7" "#FEA090" "#0A9086" "#077187" "#E0607E"
#> [8] "#3E5496" "#8E2043"

# Visualize a sorted palette:
sortpal(pal_unikn, by = "lum", plot = TRUE)

#>  [1] "#FFFFFF" "#CCEEF9" "#E5E5E5" "#A6E1F4" "#CCCCCC" "#59C7EB" "#999999"
#>  [8] "#00A9E0" "#008ECE" "#666666" "#000000"
```
