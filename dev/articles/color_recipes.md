# Color recipes

[![unikn::](../inst/pix/unikn.png)](https://CRAN.R-project.org/package=unikn)

This vignette shows how various color-related tasks can be solved by the
tools provided by **unikn**. (For a general introduction of the
**unikn** colors, color palettes, and color functions, see the vignette
on [Colors and color
functions](https://hneth.github.io/unikn/dev/articles/color_functions.md).
The vignette on
[text](https://hneth.github.io/unikn/dev/articles/text_decorations.md)
provides information on creating text boxes and decorations.)

The following recipes illustrate how plotting functions in R can use the
colors and color palettes provided by the **unikn** package. Additional
examples show how we can use the
[`seecol()`](https://hneth.github.io/unikn/dev/reference/seecol.md),
[`simcol()`](https://hneth.github.io/unikn/dev/reference/simcol.md),
[`grepal()`](https://hneth.github.io/unikn/dev/reference/grepal.md),
[`sortpal()`](https://hneth.github.io/unikn/dev/reference/sortpal.md),
and
[`shades_of()`](https://hneth.github.io/unikn/dev/reference/shades_of.md)
functions for solving color-related tasks.

Please install and/or load the **unikn** package to get started:

``` r

# install.packages('unikn')  # install unikn from CRAN client
library('unikn')             # loads the package
```

The following overview lists the tasks addressed by the recipes below
(with links to the corresponding sections) and the main **unikn**
functions used:

| Nr. | Task | Recipe | Functions |
|---:|:---|:---|:---|
| 1 | Use **unikn** colors in **base** R graphics | [Using colors in base R](#using-colors-in-base-r) | [`usecol()`](https://hneth.github.io/unikn/dev/reference/usecol.md) |
| 2 | Use **unikn** colors in **ggplot2** graphics | [Using colors in ggplot2](#using-colors-in-ggplot2) | [`usecol()`](https://hneth.github.io/unikn/dev/reference/usecol.md) |
| 3 | Inspect a color palette, or compare several palettes | [Viewing and comparing color palettes](#viewing-and-comparing-color-palettes) | [`seecol()`](https://hneth.github.io/unikn/dev/reference/seecol.md) |
| 4 | Find colors that are similar to a given color | [Finding similar colors](#finding-similar-colors) | [`simcol()`](https://hneth.github.io/unikn/dev/reference/simcol.md) |
| 5 | Find colors by their names (matching a pattern) | [Finding colors by name](#finding-colors-by-name) | [`grepal()`](https://hneth.github.io/unikn/dev/reference/grepal.md) |
| 6 | Sort colors by some criterion (e.g., luminance or hue) | [Sorting color palettes](#sorting-color-palettes) | [`sortpal()`](https://hneth.github.io/unikn/dev/reference/sortpal.md) |
| 7 | Create color gradients (shades of a color, or mixing several colors) | [Creating color gradients](#creating-color-gradients) | [`usecol()`](https://hneth.github.io/unikn/dev/reference/usecol.md), [`shades_of()`](https://hneth.github.io/unikn/dev/reference/shades_of.md) |
| 8 | Create a new color palette (with color names) | [Creating new color palettes](https://hneth.github.io/unikn/dev/articles/inst_colors.html#creating-new-color-palettes) (in [Institutional colors](https://hneth.github.io/unikn/dev/articles/inst_colors.md)) | [`newpal()`](https://hneth.github.io/unikn/dev/reference/newpal.md) |

## Using colors in **base** R

**Task:** Using **unikn** colors in visualizations created by **base** R
graphics.

When creating **base** R visualizations (e.g., using
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) for creating a
scatterplot), use the
[`usecol()`](https://hneth.github.io/unikn/dev/reference/usecol.md)
function in combination with any color palette (e.g., `pal_unikn`) as
the `col` argument:

``` r

my_col <- usecol(pal_unikn, alpha = .50)  # with transparency

plot(x = runif(99), y = runif(99), type = "p", 
     pch = 16, cex = 4,
     col = my_col,
     main = "99 transparent dots", axes = FALSE, xlab = NA, ylab = NA)
```

![](color_recipes_files/figure-html/demo-scatterplot-1.png)

## Using colors in **ggplot2**

**Task:** Using **unikn** colors in visualizations created by the
**ggplot2** package.

When using the
[`ggplot()`](https://ggplot2.tidyverse.org/reference/ggplot.html)
function of **ggplot2** (e.g., for creating an area plot), use the
[`usecol()`](https://hneth.github.io/unikn/dev/reference/usecol.md)
function for defining a color palette (of the desired length and
transparency) that is then provided as the `values` of the
[`scale_color_manual()`](https://ggplot2.tidyverse.org/reference/scale_manual.html)
or
[`scale_fill_manual()`](https://ggplot2.tidyverse.org/reference/scale_manual.html)
functions:

1.  Wrap the desired color palette in the
    [`usecol()`](https://hneth.github.io/unikn/dev/reference/usecol.md)
    function of **unikn**.

2.  Provide this palette as the `values` of the **ggplot2** functions
    [`scale_color_manual()`](https://ggplot2.tidyverse.org/reference/scale_manual.html)
    or
    [`scale_fill_manual()`](https://ggplot2.tidyverse.org/reference/scale_manual.html).

``` r

# 0. Create data: ---- 

# Example based on https://www.r-graph-gallery.com/137-spring-shapes-data-art/
n <- 50
groups <- 1:n
df <- data.frame()

set.seed(3)

for (i in seq(1:30)){
  data = data.frame(matrix(0, n, 3))
  data[, 1] <- i
  data[, 2] <- sample(groups, nrow(data))
  data[, 3] <- prop.table(sample(c(rep(0, 100), c(1:n)), nrow(data)))
  df = rbind(df, data)}

names(df) <- c("X","Group","Y")
df$Group <- as.factor(df$Group)  
df <- df[c(2, 1, 3)]
df <- df[order(df$X, df$Group) , ]
rownames(df) <- NULL

my_data <- df

# 1. Colors: ---- 

# A. using RColorBrewer: 
# library(RColorBrewer)

# cur_col <- brewer.pal(11, "Paired") 
# cur_col <- colorRampPalette(cur_col)(n)
# cur_col <- cur_col[sample(c(1:length(cur_col)), size = length(cur_col))]  # randomize

# B. using unikn colors:
library(unikn)

# Mix a color gradient: 
cur_col <- usecol(c(Bordeaux, "white", Petrol), n = n)
# cur_col <- cur_col[sample(c(1:length(cur_col)), size = length(cur_col))]  # randomize

# 2. Plotting: ---- 

library(ggplot2)

ggplot(my_data, aes(x = X, y = Y, fill = Group)) + 
  geom_area() +
  scale_fill_manual(values = cur_col) +
  theme_void() +
  theme(legend.position = "none")
```

![](color_recipes_files/figure-html/use-pal-ggplot2-1.png)

## Viewing and comparing color palettes

**Task:** Inspect (the colors and details of) a color palette.

For easily viewing an individual color palette (e.g., provided by the
new HCL color palettes
[`hcl.pals()`](https://rdrr.io/r/grDevices/palettes.html) of R), use the
palette as the `pal` argument of the
[`seecol()`](https://hneth.github.io/unikn/dev/reference/seecol.md)
function (see [Colors and color
functions](https://hneth.github.io/unikn/dev/articles/color_functions.html#viewing-colors-and-color-palettes-with-seecol)
for the details shown):

``` r

col_pal <- hcl.colors(10, "Vik")  # some color palette

seecol(col_pal)  # see its colors and details 
```

Note that the other arguments of the
[`seecol()`](https://hneth.github.io/unikn/dev/reference/seecol.md)
function — especially `n` and `alpha` — can modify the palette (in the
same ways as the
[`usecol()`](https://hneth.github.io/unikn/dev/reference/usecol.md)
function).

**Task:** Compare (the colors and range of) multiple color palettes.

For comparing multiple color palettes (e.g., 20 random color palettes of
[`hcl.pals()`](https://rdrr.io/r/grDevices/palettes.html)), provide them
as a list in the `pal` argument of the
[`seecol()`](https://hneth.github.io/unikn/dev/reference/seecol.md) function.

For instance, let’s create and compare a set of 20 random HCL palettes:

- Generate random HCL palettes (and save them as a list):

``` r

# Parameters:
n_col <-  8   # colors in each palette
n_pal <- 20   # length(hcl.pals())
ptype <- NULL # c("diverging", "divergingx", "qualitative", "sequential")[4] 

s_pal <- sample(x = hcl.pals(type = ptype), size = n_pal, replace = FALSE)
s_pal <- sort(s_pal)

# Initialize:
t_lbl <- paste0("See ", n_pal, " random HCL color palettes (n = ", n_col, ")") 
l_pal <- vector("list", n_pal)  # lists of palettes

# Loop:
for (i in 1:n_pal){
  
  l_pal[[i]] <- hcl.colors(n = n_col, palette = s_pal[i])
  
}
```

- Use
  [`seecol()`](https://hneth.github.io/unikn/dev/reference/seecol.md)
  for comparing multiple color palettes:

``` r

seecol(pal = l_pal, 
       pal_names = s_pal,
       col_brd = "white", lwd_brd = 1,
       main = t_lbl)
```

![](color_recipes_files/figure-html/seecol-example-2b-1.png)

## Finding similar colors

**Task:** Find a color that is similar to some given color.

Use the
[`simcol()`](https://hneth.github.io/unikn/dev/reference/simcol.md)
function for finding (and plotting/seeing) similar colors (see [Colors
and color
functions](https://hneth.github.io/unikn/dev/articles/color_functions.html#finding-similar-colors-with-simcol)
for its basic use). Color similarity is defined in terms of the colors’
pair-wise distances in RGB values. Specifying a vector of three `tol`
values compares RGB dimensions in the order of their rank. This allows
for more fine-grained similarity searches:

``` r

simcol(col_target = Seeblau, tol = c(20, 20, 80))
#>         Seeblau    lightskyblue   lightskyblue2         skyblue        skyblue1 
#>       "#59C7EB"  "lightskyblue" "lightskyblue2"       "skyblue"      "skyblue1" 
#>        skyblue2      steelblue1 
#>      "skyblue2"    "steelblue1"
```

![](color_recipes_files/figure-html/simcol-example-03-1.png)

## Finding colors by name

**Task:** Find colors by matching their names to a pattern (as a regular
expression).

The [`grepal()`](https://hneth.github.io/unikn/dev/reference/grepal.md)
function finds colors by their names (see [Colors and color
functions](https://hneth.github.io/unikn/dev/articles/color_functions.html#finding-color-names-with-grepal)
for its basic use). Its `pattern` argument can use regular expressions,
and its `x` argument works with vectors or data frames (e.g., the
**unikn** color palettes).

Let’s compare different types of “blue”, “orange”, and “purple or
violet” provided by the **grDevices** vector of named
[`colors()`](https://rdrr.io/r/grDevices/colors.html) with various
shades of “blau”, “pink”, “peach” and “bordeaux” provided by **unikn**
color palettes:

``` r

# Search colors() with specific patterns (in their names): 
blues    <- grepal("blue$", plot = FALSE)   # ending on "blue"
oranges  <- grepal("orange", plot = FALSE)  # containing "orange"
purpviol <- grepal("purple|violet", plot = FALSE)  # containing "purple" or "violet"

# Search unikn palettes for color names: 
blaus_1 <- grepal("blau", pal_unikn, plot = FALSE)
blaus_2 <- grepal("blau", pal_karpfenblau, plot = FALSE)
pinks <- grepal("pink", pal_pinky, plot = FALSE)
peach <- grepal("peach", pal_peach, plot = FALSE)
baux  <- grepal("bordeaux", pal_bordeaux, plot = FALSE)

# See multiple color palettes: 
seecol(list(blues, oranges, purpviol, 
            c(blaus_1, blaus_2, pinks, peach, baux)),
       pal_names = c("blues", "oranges", "purpviol", "unikn colors"),
       main ="Comparing custom color palettes")
```

![](color_recipes_files/figure-html/grepal-example-3-1.png)

## Sorting color palettes

**Task:** Sort colors or color palettes by some criterion.

The
[`sortpal()`](https://hneth.github.io/unikn/dev/reference/sortpal.md)
function allows sorting color collections by various criteria (e.g., by
luminance, hue, name, etc.).  
Its `x` argument accepts a vector of colors (as R color names or HEX
codes) or a color palette, and its `by` argument specifies the sorting
criterion:

- `"lum"` sorts by perceived luminance (i.e., brightness, default);
- `"hue"`, `"sat"`, and `"val"` sort by the coordinates of the HSV color
  model (hue, saturation, and value);
- `"rgb"` sorts by the colors’ RGB coordinates (and its permutations
  `"rbg"`, `"grb"`, `"gbr"`, `"brg"`, and `"bgr"` set the precedence of
  the 3 color channels);
- `"alpha"` sorts by transparency;
- `"name"` and `"hex"` sort alphabetically by color name or HEX code.

By default, numeric criteria sort from high to low (e.g., luminance from
light to dark), whereas names and HEX codes sort from A to Z. Setting
`decreasing = FALSE` reverses either order, and `plot = TRUE` shows the
sorted colors (using
[`seecol()`](https://hneth.github.io/unikn/dev/reference/seecol.md)).

The following example first samples some vivid colors, sorts them, and
displays the result (using the `swatch` view of the
[`seecol()`](https://hneth.github.io/unikn/dev/reference/seecol.md)
function):

``` r

set.seed(2)  # Sampling vivid R colors from colors():
vivcol <- grep("gray|grey|black|white", colors(), value = TRUE, invert = TRUE)
col_36 <- sample(vivcol, 36)

seecol(sortpal(col_36, by = "lum"),            # sort by luminance
       swatch = TRUE, labels = "nr", asp = 1,  # use swatch view of seecol()
       main = "Sorting colors (by perceived luminance)")
```

![](color_recipes_files/figure-html/sortpal-example-1.png)

As different criteria arrange the same colors in very different ways,
the comparison view of
[`seecol()`](https://hneth.github.io/unikn/dev/reference/seecol.md)
allows contrasting several sorting criteria:

``` r

set.seed(1)  # Sampling vivid R colors from colors():
col_25 <- sample(vivcol, 25)

seecol(list(col_25, 
            sortpal(col_25, by = "lum"), 
            sortpal(col_25, by = "hue"), 
            sortpal(col_25, by = "sat")), 
       pal_names = c("unsorted", "luminance", "hue", "saturation"), 
       main = "Sorting colors by different criteria")
```

![](color_recipes_files/figure-html/sortpal-compare-1.png)

## Creating color gradients

**Task:** Create a color gradient (e.g., shades of a color, or a mix of
several colors).

The
[`shades_of()`](https://hneth.github.io/unikn/dev/reference/shades_of.md)
function returns a vector of `n` colors that are shades (i.e., typically
lighter or darker versions) of an initial color `col_1`, ranging to a
final color `col_n` (with a default of `"white"`). Using `alpha` in the
range $`[0; 1]`$ allows adjusting the transparency of the color
gradient:

``` r

wine_gold <- shades_of(4, Seeblau, col_n = "gold", alpha = .75)
seecol(wine_gold, main = "4 transparent shades from Seeblau to gold")
```

![](color_recipes_files/figure-html/shades-of-example-3-1.png)

The
[`shades_of()`](https://hneth.github.io/unikn/dev/reference/shades_of.md)
function is merely a convenient wrapper for the
[`usecol()`](https://hneth.github.io/unikn/dev/reference/usecol.md)
function. Using the `pal` argument of
[`usecol()`](https://hneth.github.io/unikn/dev/reference/usecol.md)
allows defining more complex color gradients (e.g., by specifying more
than two colors). For instance, to create a bi-polar (divergent) color
palette, we could mix two main colors with “white” and then remove the
middle color:

``` r

# Create a bi-polar color gradient:
divergent_gradient <- usecol(pal = c("firebrick", "white", "steelblue"), n = 7)

seecol(divergent_gradient, main = "A bi-polar color palette")
```

![](color_recipes_files/figure-html/gradient-example-1-1.png)

See the vignette on [Institutional
colors](https://hneth.github.io/unikn/dev/articles/inst_colors.md) for
creating new color palettes (with
[`newpal()`](https://hneth.github.io/unikn/dev/reference/newpal.md)).

## Vignettes

The following vignettes provide instructions and examples for using the
**unikn** colors, color palettes, and functions (see
<https://hneth.github.io/unikn/> for the online documentation):

[![unikn::](../inst/pix/unikn.png)](https://CRAN.R-project.org/package=unikn)

| Nr. | Vignette | Content |
|---:|:---|:---|
| 1\. | [Colors](https://hneth.github.io/unikn/dev/articles/color_functions.md) | Colors and color functions |
| 2\. | [Color recipes](https://hneth.github.io/unikn/dev/articles/color_recipes.md) | Recipes for color-related tasks |
| 3\. | [Institutional colors](https://hneth.github.io/unikn/dev/articles/inst_colors.md) | Creating color palettes for other institutions |
| 4\. | [Text](https://hneth.github.io/unikn/dev/articles/text_decorations.md) | Text boxes and decorations |
