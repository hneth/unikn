# Sort colors by a criterion

`sortpal` sorts (a vector or palette of) colors `x` by some criterion
`by`.

## Usage

``` r
sortpal(x, by = "lum", decreasing = TRUE, plot = FALSE, index = FALSE)
```

## Arguments

- x:

  A vector of R color names or HEX codes, or a color palette (e.g., a
  named color vector or data frame of colors).

- by:

  Criterion for sorting colors (as a character string). Options:

  - `"lum"`: perceived luminance / brightness (default);

  - `"rgb"` (or `"rbg"`, `"grb"`, `"gbr"`, `"brg"`, `"bgr"`): RGB
    coordinates, sorted by the 3 color channels (in the order of the
    letters);

  - `"hue"`, `"sat"`, `"val"`: HSV coordinates;

  - `"alpha"`: Color transparency;

  - `"name"`: Color name (alphabetically);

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

- index:

  Boolean: Return the sorting index (a permutation of `seq_along(x)`
  into the original `x`) rather than the sorted colors? Default:
  `index = FALSE`.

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
[`plot_swatch()`](https://hneth.github.io/unikn/dev/reference/plot_swatch.md),
[`seecol()`](https://hneth.github.io/unikn/dev/reference/seecol.md),
[`shades_of()`](https://hneth.github.io/unikn/dev/reference/shades_of.md),
[`simcol()`](https://hneth.github.io/unikn/dev/reference/simcol.md),
[`usecol()`](https://hneth.github.io/unikn/dev/reference/usecol.md)

## Examples

``` r
sortpal(c("white", "black", "gold", "steelblue"))   # by luminance (default)
#> [1] "white"     "gold"      "steelblue" "black"    
sortpal(pal_unikn, by = "hue")                      # by hue (HSV)
#>  seeblau5  seeblau3  seeblau4  seeblau1  seeblau2     white  seegrau1  seegrau2 
#> "#008ECE" "#59C7EB" "#00A9E0" "#CCEEF9" "#A6E1F4" "#FFFFFF" "#E5E5E5" "#CCCCCC" 
#>  seegrau3  seegrau4     black 
#> "#999999" "#666666" "#000000" 
sortpal(pal_unikn, by = "lum", decreasing = FALSE)  # by luminance (dark to light)
#>     black  seegrau4  seeblau5  seeblau4  seegrau3  seeblau3  seegrau2  seeblau2 
#> "#000000" "#666666" "#008ECE" "#00A9E0" "#999999" "#59C7EB" "#CCCCCC" "#A6E1F4" 
#>  seegrau1  seeblau1     white 
#> "#E5E5E5" "#CCEEF9" "#FFFFFF" 

# Sort by RGB coordinates (with precedence order):
sortpal(c("red", "green", "blue", "firebrick", "green3", "navy"), by = "rgb", plot = TRUE)

#> [1] "red"       "firebrick" "green"     "green3"    "blue"      "navy"     

# Visualize a sorted palette:
sortpal(pal_unikn_pref, by = "lum", plot = TRUE)

#>      Signal       Peach     Seeblau        Grau       Pinky    Seegruen 
#>   "#EFDC60"   "#FEA090"   "#59C7EB"   "#9AA0A7"   "#E0607E"   "#0A9086" 
#> Karpfenblau      Petrol    Bordeaux 
#>   "#3E5496"   "#077187"   "#8E2043" 
```
