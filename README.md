
<!-- README.md is generated from README.Rmd. Please edit THIS (Rmd) file. -->

<!-- Devel badges start: -->

[![CRAN
status](https://www.r-pkg.org/badges/version/unikn)](https://CRAN.R-project.org/package=unikn)
[![R-CMD-check](https://github.com/hneth/unikn/actions/workflows/check-standard.yaml/badge.svg)](https://github.com/hneth/unikn/actions/workflows/check-standard.yaml)
[![Downloads/month](https://cranlogs.r-pkg.org/badges/unikn?color=%2200a9e0%22)](https://www.r-pkg.org/pkg/unikn)
[![Total
downloads](https://cranlogs.r-pkg.org/badges/grand-total/unikn)](https://www.r-pkg.org/pkg/unikn)
[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.7096191.svg)](https://doi.org/10.5281/zenodo.7096191)
<!-- Devel badges end. -->

<!-- Release badges start: -->

<!-- [![CRAN status](https://www.r-pkg.org/badges/version/unikn)](https://CRAN.R-project.org/package=unikn) -->

<!-- [![Total downloads](https://cranlogs.r-pkg.org/badges/grand-total/unikn)](https://www.r-pkg.org/pkg/unikn) -->

<!-- [![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.7096191.svg)](https://doi.org/10.5281/zenodo.7096191) -->

<!-- Release badges end. -->

<!-- ALL status badges: 
[![CRAN status](http://www.r-pkg.org/badges/version/unikn)](https://CRAN.R-project.org/package=unikn) 
[![R-CMD-check](https://github.com/hneth/unikn/actions/workflows/check-standard.yaml/badge.svg)](https://github.com/hneth/unikn/actions/workflows/check-standard.yaml) 
[![Build status](https://travis-ci.org/hneth/unikn.svg?branch=master)](https://travis-ci.org/hneth/unikn/)
[![Downloads/month](https://cranlogs.r-pkg.org/badges/unikn?color="00a9e0")](https://www.r-pkg.org/pkg/unikn)
[![Total downloads](https://cranlogs.r-pkg.org/badges/grand-total/unikn?color="e0607e")](https://www.r-pkg.org/pkg/unikn)
[![Rdoc](https://www.rdocumentation.org/badges/version/unikn/)](https://www.rdocumentation.org/packages/unikn/)
-->

# unikn 1.1.0.9020 <img src = "./logo.png" align = "right" alt = "unikn" width = "160" />

<!-- unikn pkg logo and link (to CRAN): -->

<!-- <a href = "https://CRAN.R-project.org/package=unikn"> -->

<!-- <img src = "./inst/pix/unikn.png" alt = "unikn::" align = "right" width = "150px" style = "width: 150px; float: right; border:20;"/> -->

<!-- </a> -->

<!-- Slogan: -->

## Enabling corporate design elements in R

<!-- The **unikn** package enables corporate design elements in\ R. It... -->

The **unikn** package provides useful color functionality — by defining
dedicated colors and color palettes, and functions for finding,
changing, viewing, and using them — and styled text elements (e.g., for
marking, underlining, or plotting colored titles)
in [R](https://www.r-project.org/). The package’s pre-defined range of
colors and text decoration functions is based on the corporate design of
the [University of Konstanz](https://www.uni-konstanz.de/) (see
[link](https://www.uni-konstanz.de/en/university/news-and-media/create-online-and-print-media/corporate-design/)
for details), but can easily be adapted and extended to other purposes
or institutions.

### Overview

Many institutions devise corporate designs (CDs) to maintain a
consistent look in presentations and publications. Even when writing an
article or thesis, it makes sense to define some graphical elements
(e.g., a color scheme) and use them consistently throughout a project.

The **unikn** package provides:

1.  Pre-defined **colors** and **color palettes** of the [University of
    Konstanz](https://www.uni-konstanz.de/) (e.g., `Seeblau` and
    `pal_unikn`);

2.  Functions for **viewing** (`seecol()`), **using and changing**
    (`usecol()`), and **demonstrating** (`demopal()`) colors and color
    palettes;

3.  Functions for **creating** (`newpal()`), **sorting** (`sortpal()`),
    and **finding** colors (`simcol()` and `grepal()`), plus auxiliary
    color functions (`ac()` and `shades_of()`);

4.  Functions for **plotting graphical objects** (e.g., boxes, frames,
    swatches, and color cubes);

5.  Functions for **plotting styled text** elements (e.g., highlighting
    and underlining text).

Essentially, the **unikn** package began by defining some colors, but
has now grown into a toolbox for addressing color- and plotting-related
tasks in R. As we had fun creating it, we hope that you enjoy using it
as well!

### Installation

The latest release of **unikn** is available from
[CRAN](https://CRAN.R-project.org/) at
<https://CRAN.R-project.org/package=unikn>:

``` r
install.packages('unikn')  # install from CRAN client
library('unikn')           # load the package
```

The current development version can be installed from its
[GitHub](https://github.com) repository at
<https://github.com/hneth/unikn/>:

``` r
# install.packages('devtools')  # install pkg
devtools::install_github('hneth/unikn')
```

## Colors and color palettes

The **unikn** package provides 16 color palettes that implement the
colors of the [University of Konstanz](https://www.uni-konstanz.de/)’s
corporate design. Its key color is `Seeblau`, and each of its distinct
hues is exported as a named color (e.g., `Pinky`) and a corresponding
gradient palette (e.g., `pal_pinky`). Over 270 color palettes of more
than 110 other institutions are provided by the
**[unicol](https://CRAN.R-project.org/package=unicol)** package (see the
vignette on [Institutional
colors](https://hneth.github.io/unikn/articles/inst_colors.html)).

## Color functions

### Seeing colors with `seecol()`

The `seecol()` function shows either the details of a single color
palette or a comparison of multiple color palettes.

#### Viewing a color palette

``` r
seecol(pal_unikn)
```

<img src="man/figures/README-seecol-pal-unikn-1.png" alt="" width="500px" style="display: block; margin: auto;" />

#### Comparing color palettes

``` r
seecol("unikn_all")
```

<img src="man/figures/README-seecol-unikn-all-1.png" alt="" width="500px" style="display: block; margin: auto;" />

### Using colors with `usecol()`

The `usecol()` function mixes, scales, and returns colors for use in
**base** R and other R packages (e.g., **ggplot2**):

``` r
my_pal <- usecol(c(Seeblau, "white", Pinky), n = 9)  # mix colors into a new palette
barplot(1/sqrt(1:9), col = my_pal)                   # use the palette
```

<img src="man/figures/README-usecol-barplot-1.png" alt="" width="500px" style="display: block; margin: auto;" />

### Creating and demonstrating color palettes

The `newpal()` function defines a new color palette (with optional color
names), and `demopal()` illustrates a color palette in various plot
types:

``` r
pal_sunset <- newpal(col = c("#1F3B5A", "#3E7CB1", "goldenrod1", "sienna1", "orchid3"),
                     names = c("nightblue", "lakeblue", "goldensky", "redsky", "purplesky"))

demopal(pal_sunset, type = "all", seed = 1)
```

<img src="man/figures/README-newpal-demopal-1.png" alt="" width="525px" style="display: block; margin: auto;" />

The `plot_swatch()` function allows creating many color swatch options:

``` r
set.seed(1)
my_pal <- usecol(pal_sunset, n = 49)

plot_swatch(sample(my_pal), layout = "tile",  shape = "square", asp = 1)
```

<img src="man/figures/README-plot-swatch-1.png" alt="" width="400px" style="display: block; margin: auto;" />

``` r
plot_swatch(sample(my_pal), layout = "donut", shape = NA, asp = 1, labels = NA)
```

<img src="man/figures/README-plot-swatch-2.png" alt="" width="400px" style="display: block; margin: auto;" />

### More color functions

Additional color manipulation functions change, sort, and find colors
(shown here without plots):

1.  Adjust transparency (by the `ac()` function):

``` r
ac(c(Seeblau, Pinky), alpha = .50)  # adjust transparency
#> Seeblau_0.5   Pinky_0.5 
#> "#59C7EB80" "#E0607E80"
```

2.  Create a color gradient (by the `shades_of()` function):

``` r
shades_of(5, col_1 = Petrol)  # create a color gradient
#> [1] "#077187" "#4594A5" "#83B8C3" "#C1DBE1" "#FFFFFF"
```

3.  Sort colors by some criterion (by the `sortpal()` function):

``` r
sortpal(pal_unikn_pref, by = "lum")  # sort colors (by luminance)
#>      Signal       Peach     Seeblau        Grau       Pinky    Seegruen 
#>   "#EFDC60"   "#FEA090"   "#59C7EB"   "#9AA0A7"   "#E0607E"   "#0A9086" 
#> Karpfenblau      Petrol    Bordeaux 
#>   "#3E5496"   "#077187"   "#8E2043"
```

4.  Find similar colors (by the `simcol()` function):

``` r
simcol(Peach, tol = 30, plot = FALSE)  # find similar colors
#>            Peach       darksalmon       lightpink2      lightsalmon 
#>        "#FEA090"     "darksalmon"     "lightpink2"    "lightsalmon" 
#>     lightsalmon2   palevioletred1 
#>   "lightsalmon2" "palevioletred1"
```

5.  Find colors by name (by the `grepal()` function):

``` r
grepal("olive", plot = FALSE)  # find colors by name
#>  [1] "darkolivegreen"  "darkolivegreen1" "darkolivegreen2" "darkolivegreen3"
#>  [5] "darkolivegreen4" "olivedrab"       "olivedrab1"      "olivedrab2"     
#>  [9] "olivedrab3"      "olivedrab4"
```

See the vignettes on [Colors and color
functions](https://hneth.github.io/unikn/articles/color_functions.html)
and [Color
recipes](https://hneth.github.io/unikn/articles/color_recipes.html) for
details and additional examples.

## Text decorations

Beyond colors, **unikn** provides functions for plotting styled text
elements. For instance, `mark()` emphasizes text with a colored
background (to provide the functionality of “Markieren”):

``` r
mark(labels = c("Markieren", "ist ein Bestandteil", "von Studieren."), 
     x = 0, y = .8, y_layout = .03, cex = 1.5, new_plot = "slide")
```

<img src="man/figures/README-mark-new-plot-1.png" alt="" width="250px" style="display: block; margin: auto;" />

The `heading()` function is a convenient wrapper around `mark()`:

``` r
heading(labels = c("pa-", "ra-", "die-", "sisch"))
```

<img src="man/figures/README-heading-demo-1.png" alt="" width="200px" style="display: block; margin: auto;" />

Additional functions underline text (`uline()`), add text to boxes
(`post()` and `xbox()`), and format URLs (`url_unikn()`). See the
vignette on [Text boxes and
decorations](https://hneth.github.io/unikn/articles/text_decorations.html)
for instructions, examples, and caveats.

## Resources

The following versions of **unikn** and corresponding resources are
currently available:

| Type: | Version: | URL: |
|:---|:---|:---|
| A. **unikn** (R package): | [Release version](https://CRAN.R-project.org/package=unikn) | <https://CRAN.R-project.org/package=unikn> |
|   | [Development version](https://github.com/hneth/unikn/) | <https://github.com/hneth/unikn/> |
| B. Online documentation: | [Release version](https://hneth.github.io/unikn/) | <https://hneth.github.io/unikn/> |
|   | [Development version](https://hneth.github.io/unikn/dev/) | <https://hneth.github.io/unikn/dev/> |

## Contact

Please note and report any **unikn**-related issues at
<https://github.com/hneth/unikn/issues>. We are looking forward to your
feedback, comments, or questions.

## Copyrights

<!-- uni.kn logo and link: -->

<!-- ![](./inst/pix/logo.svg) -->

<a href = "https://www.uni-konstanz.de/">
<img src = "./inst/pix/logo_unikn.png" alt = "uni.kn" width = "280px" align = "right" style = "width: 280px; float: right; border:12;"/>
</a>

The [University of Konstanz’s Corporate
Design](https://www.uni-konstanz.de/en/university/news-and-media/create-online-and-print-media/corporate-design/) (CD)
was created by [Strichpunkt GmbH](https://sp.design/) and the
[University of Konstanz](https://www.uni-konstanz.de/) in 2014. The
**unikn** package authors are members of the research group [Social
Psychology and Decision Sciences](https://spds.uni-konstanz.de/) (SPDS)
at the [University of Konstanz](https://www.uni-konstanz.de/). We
facilitate access to CD elements for fellow users of R (e.g., for
creating scientific visualizations), but all copyrights on the design
remain with the original copyright holders.

We aim for an authentic representation of the corporate design, but
allow for some liberties:

- enabling finer color gradients and arbitrary combinations of color
  palettes (by applying the `seecol()` and `usecol()` functions to color
  palettes);  
- providing a designated `Signal` color (from `pal_signal`);  
- using the spelling “color” (rather than “colour”) throughout the
  **unikn** package.

### License

<!-- License: CC BY-SA 4.0 (also in Description) -->

<!-- Image with link: -->

<a rel="license" href="https://creativecommons.org/licenses/by-sa/4.0/"><img alt="Creative Commons License" style="border-width:0" src="https://i.creativecommons.org/l/by-sa/4.0/88x31.png" /></a>

<!-- Text with links: -->

<span xmlns:dct="https://purl.org/dc/terms/"
property="dct:title"><strong>unikn</strong></span> (created by
<a xmlns:cc="https://creativecommons.org/ns#" href="https://github.com/hneth/unikn" property="cc:attributionName" rel="cc:attributionURL">Hansjörg
Neth and Nico Gradwohl</a>) is licensed under a
<a rel="license" href="https://creativecommons.org/licenses/by-sa/4.0/">Creative
Commons Attribution-ShareAlike 4.0 International License</a>. (Based on
a work at
<a xmlns:dct="https://purl.org/dc/terms/" href="https://github.com/hneth/unikn" rel="dct:source">https://github.com/hneth/unikn</a>).

### Citation and References

<!-- unikn pkg logo and link: -->

<a href = "https://CRAN.R-project.org/package=unikn">
<img src = "./inst/pix/unikn.png" alt = "unikn::" align = "right" width = "150px" style = "width: 150px; float: right; border:10;"/>
</a>

To support our efforts, please cite the **unikn** package in derivations
or publications:

<!-- Citation / reference (in APA format): -->

- Neth, H., & Gradwohl, N., (2026). unikn: Graphical elements of the
  University of Konstanz’s corporate design. Social Psychology and
  Decision Sciences, University of Konstanz, Germany. Computer software
  (R package version 1.1.0, November 11, 2026).  
  Retrieved from <https://CRAN.R-project.org/package=unikn>.  
  <https://doi.org/10.5281/zenodo.7096191>

<!-- BibTeX:  -->

A BibTeX entry for LaTeX users is:

    @Manual{,
      title = {unikn: Graphical elements of the University of Konstanz's corporate design},
      author = {Hansjörg Neth and Nico Gradwohl},
      year = {2026},
      organization = {Social Psychology and Decision Sciences, University of Konstanz},
      address = {Konstanz, Germany},
      note = {R package (version 1.1.0, November 11, 2026)},
      url = {https://CRAN.R-project.org/package=unikn},
      doi = {10.5281/zenodo.7096191},
    }

<!-- Copyrights of designs: -->

The copyrights to all [uni.kn](https://www.uni-konstanz.de/) designs
remain with their original creators:

- [The University of Konstanz’s corporate
  design](https://www.uni-konstanz.de/universitaet/aktuelles-und-medien/online-und-print-medien-gestalten/corporate-design/)
  (Version 1.6, September 2015)
- [Colours for complex
  graphics](https://www.uni-konstanz.de/en/university/news-and-media/create-online-and-print-media/corporate-design/colours-for-complex-graphics/)
- Strichpunkt GmbH, [– sp.design](https://sp.design/)

------------------------------------------------------------------------

<!-- Footer: -->

\[File `README.md` updated on 2026-12-31.\]

<!-- eof. -->
