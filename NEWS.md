
# unikn 1.1.0.9020

<!-- This release of **unikn** (v1.x.0) adds functionality and fixes some bugs. [2026-12-xx] --> 

This is the development version of **unikn**, available at <https://github.com/hneth/unikn/>. 

<!-- Log of changes: --> 

Changes since last release: 


<!-- Major changes: --> 

## Major changes 

- Add `swatch = TRUE` option to `seecol()` to view a color palette or multiple palettes in a color swatch view (using `plot_swatch()`).

- Add `plot_swatch()` function to view one or more color palettes as a swatch (in various `layout`s, `shape`s, and with adjustment options). 

- Add `sortpal()` function to sort (a vector or palette of) colors `by` a criterion (e.g., luminance, HEX code, or color name). 


<!-- Minor changes: --> 

## Minor changes 

- Align `seecol()` function with the `plot_cube()` and `plot_swatch()` functions: 
   - All three accept individual colors, a color palette, or multiple color palettes (as a list, or as a keyword like `"grad"` in `seecol()` and `plot_swatch()`); 
   - All three also accept the names of **unikn** palettes (e.g., `"seeblau"` or `"pal_seeblau"`) as single names, in vectors (merged into one palette), and in lists (one palette per element). Thus, `seecol(list("seeblau", "peach"))` now shows two palettes, rather than one merged palette (as `seecol(c("seeblau", "peach"))` does); 
   - `seecol(pal, swatch = TRUE)` and `seecol(pal, cube = TRUE)` show the swatch and cube views of the same palette(s), and pass further arguments (as a list, e.g., `cube = list(type = "b")`) on to `plot_swatch()` and `plot_cube()`; 
   - `seecol(cube = TRUE)` now also shows multiple palettes (as paths in the cube), rather than falling back to the standard view; 
   - `seecol()` and `plot_swatch()` both return the plotted colors (invisibly) as a vector for a single palette, and as a list for multiple palettes; 
   - Shared options for a reference `grid` (passed on to swatches only when set explicitly, as default shows no grid), the plot background color (`col_bg`), and the color and width of borders (`col_brd`, `lwd_brd`). 
   
<!-- next: -->    

- Extend `plot_cube()` function: 
   - Add `col_bg` and `lwd_brd` arguments (`col_brd` now defaults to `NULL`, i.e., automatic); 
   - Accept a _list_ of color groups (via `x`), with per-group geometry set by `type` (`"l"`/`"p"`/`"plane"`, or `"auto"` by group size: 1 color = point, 2 = line, 3 = plane, 4+ = path of points and lines, e.g., for palettes); 
   - Add a `type = "box"` option to plot colors as 3D boxes in RGB space; 
   - Improve occlusion, so that boxes, points, and the cube frame overlap correctly.


<!-- next: --> 
    
- Extend `demopal()` function: Add a `"shapes"` plot type, plot several types at once (`type = "all"`, with 1 shared subtitle), and accept a palette by name (with a reproducible `seed`). 


<!-- next: --> 
   
- Revise `plot_shapes()` function: Arrange colors as auto-sized shapes that fill the plotting area, with options for the shape symbol (`pch`), number of shapes per color (`n`), `order`, and `labels` (`label_pos`). 


<!-- next: --> 

- Re-order the `pal_unikn_pair` palette: Its definition now starts with the seeblau and pinky pairs. The colors returned by `usecol()` and shown by `seecol()` are unchanged, but positional access (e.g., `pal_unikn_pair[[1]]`) now yields different colors.


<!-- Details:  --> 

## Details 

- Differentiate the three views of colors in documentation (and the "Colors and color functions" vignette): 
    1. the standard view of `seecol()` shows _what_ each color is; 
    2. the swatch view (`plot_swatch()`) _how_ colors look together;  
    3. the cube view (`plot_cube()`) _where_ colors lie relative to each other. 

<!-- next: --> 

- Revise border rules (in `seecol()`, `plot_cube()` and `plot_swatch()`): Setting only `col_brd` uses `lwd_brd = 1`, setting only `lwd_brd` uses `col_brd = "white"` (or automatic colors in `plot_cube()`), and invalid `lwd_brd` values are ignored, each with a message. 

- Improve error messages (in `usecol()`, `seecol()`, and `plot_swatch()`): Report missing values (`NA`) or invalid colors and their positions. (For instance, `hcl.colors(81, "Geyser")` contains a missing value, due to a rounding error.) 

- Bug fixes to `demopal()`: 
    - Bound the number of bar categories (in `plot_bar()`) so that a large `n` (e.g., from `type = "all"`) no longer overwhelms a bar plot;  
    - Truncate an over-long auto-generated `pal_name` so that it no longer overflows the plot subtitle; 
    - Several plot types (e.g., `type = "all"`) now start a new page, rather than drawing over the current plot. 

<!-- next: --> 

- Bug fix to `plot_text()` (and thus `mark()` and `post()`): Marking 3 or more labels with a numeric or `"left"` `x_layout` no longer throws an error (in R 4.3+). 

- Bug fixes to `usecol()`: 
    - Recognize reversed pre-defined palettes (e.g., `usecol(rev(pal_seeblau), n = 2)`), so that they yield the reversed selection of `n` colors (rather than interpolating between their end colors);  
    - Name the actual input when a palette or color does not exist (rather than reporting `Input "pal" does not exist`). 

<!-- next: --> 

- Add new color utility functions: 

    - `col_luminance()` provides the perceived luminance of colors;  
    - `is_col_match()` detects two matching colors by their RGBA values. 

<!-- next: --> 

- Reduce redundancies in README: 

    - Shorten the README to essential contents and refer to the vignettes for details.
    - Render the figures of the README and vignettes as smaller PNG images, move README figures to `man/figures/` (so that **pkgdown** includes them), and remove unused images from `inst/pix/`. 

<!-- next: --> 

- Reduce redundancies in vignettes: 

    - _Colors and color functions_ provides a guided tour (with a shorter overview and fewer figures); 
    - _Color recipes_ only contains task-specific recipes (and links to the guided tour); 
    - _Text boxes and decorations_ explains the `x_layout` options once (and drops unused code chunks); 
    - remove the _Resources_ tables (that duplicated the README). 

- Add a test suite (based on **testthat**) with code coverage beyond 90%. 

- Update documentation and examples.


<!-- Development version:  --> 

The current development version of **unikn** is available at <https://github.com/hneth/unikn/>. 


<!-- Published versions: --> 

---------- 


# unikn 1.1.0

This release of **unikn** (v1.1.0) adds functionality and fixes some bugs. [2026-11-11] 

<!-- This is the development version of **unikn**, available at <https://github.com/hneth/unikn/>. --> 

<!-- Log of changes: --> 

Changes since last release: 

<!-- Major changes: --> 

## Major changes 

- Add `cube = TRUE` option to `seecol()` to view a color palette in a 3D RGB color cube (using `plot_cube()`).
- Add `plot_cube()` for illustrating colors and color palettes as points, lines, and planes in a 3D RGB color cube. 
- Add `theme_bwkn()` and `theme_minikn()` as clean, light, and subtle **ggplot2** themes. 


<!-- Minor changes: --> 

## Minor changes 

- Tweak `theme_unikn()` and `theme_grau()` for consistency with new **ggplot2** themes. 
- Fix some bugs in themes for recent versions of **ggplot2** (e.g., replacing `size` by `linewidth` arguments). 


<!-- Details:  --> 

## Details 

- Package maintenance:
    - Add DOI [10.5281/zenodo.7096191](https://doi.org/10.5281/zenodo.7096191) to citation info  
    - Update references to **[unicol](https://CRAN.R-project.org/package=unicol)** R package


<!-- Older versions: --> 


---------- 

# unikn 1.0.0

This release of **unikn** (v1.0.0) mostly acknowledges the package's stable state. [2024-04-16] 

<!-- Log of changes: --> 

Changes since last release: 


<!-- Major changes: --> 

## Major changes 

- When `seecol()` compares a list of color palettes:  
   - Add a `scale_x` option to scale palettes to a fixed total width; 
   - Use list element names of the `pal` argument as default names.   


<!-- Minor changes: --> 

## Minor changes 

- `url_unikn()` prints an en-dash, rather than a figure dash (as the latter created issues on Fedora Linux systems).  
- `newpal()` provides `pattern` and `replacement` arguments (to allow for REGEX operations on color `names`).  

<!-- Details:  --> 

## Details 

- Add a new hexagon logo. 
- Deprecate `pal = "add"` keyword for `seecol()`. 
- Reduce number of examples and image sizes. 
- Update **[unicol](https://CRAN.R-project.org/package=unicol)** references [from GitHub](https://github.com/hneth/unicol/) [to CRAN](https://CRAN.R-project.org/package=unicol). 



---------- 

# unikn 0.9.0

This release of **unikn** (v0.9.0) reduces its functionality by migrating some color palettes to a new R\ package **[unicol](https://CRAN.R-project.org/package=unicol)**. [2023-08-09] 

<!-- Log of changes: --> 

<!-- This is the development version of **unikn**, which is available at <https://github.com/hneth/unikn/>. --> 

<!-- Log of changes: --> 


Changes since last release: 

<!-- Major changes: --> 

## Major changes 

- Migrated all color palettes from other institutions to a dedicated R\ package **[unicol](https://CRAN.R-project.org/package=unicol)**.  

<!-- Minor changes: --> 

## Minor changes 

- Add user feedback when `newpal()` uses `col` and `names` of different lengths. 

- Add `is_col_pal()` utility function.


<!-- Details:  --> 

## Details 

- Update status badges in `README`. 


<!-- Development version:  --> 

The current development version of **unikn** is available at <https://github.com/hneth/unikn/>. 


<!-- Previous versions: -->  

---------- 


# unikn 0.8.0

This release of **unikn** (v0.8.0) extends its functionality to additional color palettes. [2023-01-06] 

<!-- Log of changes: --> 

Changes since last release: 


## Major changes 

- Add color palettes of many academic institutions (migrated to R\ package **[unicol](https://CRAN.R-project.org/package=unicol)**).


<!-- Blank line.  --> 

## Minor changes 

- Updated color palettes (migrated to R\ package **[unicol](https://CRAN.R-project.org/package=unicol)**).

<!-- Blank line.  --> 


## Details 

- Replace use of **crayon** package by use of **cli** package.  
- Add utility functions `col_asif_alpha()` and `v_col_asif_alpha()`. 
- Revise vignettes. 
- Fix some bugs.


<!-- Previous versions: -->  

---------- 

# unikn 0.7.0

This release of **unikn** (v0.7.0) adds and improves functionality and fixes some bugs. [2022-11-10] 

<!-- Log of changes: --> 

Changes since last release: 

## Major changes 

- Add color palettes of additional institutions (evaluate `seecol("add")` for palettes). 
- Add a `type = 'curve'` option to `demopal()` for evaluating transparent color palettes. 

<!-- Blank line.  --> 


## Minor changes 

- Improve `demopal()` function: 
    - Align point colors for `type = "scatter"` to those of other options. 
    - Increase robustness by allowing alternative `type` inputs. 
    - Pass `...` to auxiliary functions. 

- Improve `newpal()` function: 
    - Enforce return of vectors when `as_df = FALSE`. 
    - Revise `names` to enable automatic naming and non-named palettes. 
    
- Bug fixes:
    - Handle `length(pal) == 1` case for all types of `demopal()`. 
    - Handle `alpha = NA` case in `demopal()`. 
    - Handle `pal = NA` case in `seecol()` and `usecol()`. 

<!-- Blank line.  --> 


## Details 

- Call for contributions of user-generated color palettes from other institutions (see [GitHub issue](https://github.com/hneth/unikn/issues/11)). 
- Fine-tune parameters of plotting HEX values with `seecol()`. 
- Reorganize files of utility functions. 
- Add Zenodo doi [10.5281/zenodo.7096191](https://doi.org/10.5281/zenodo.7096191) for citations. 
- Revise and update vignettes.


<!-- Previous versions: -->  

---------- 

# unikn 0.6.0

This release of **unikn** (v0.6.0) adds and revises functionality and fixes some bugs. [2022-09-20]  

Changes since last release: 

<!-- Blank line.  --> 


## Major changes 

- Add a `demopal()` function for illustrating color palettes. 
- In `xbox()`: Add a `use_x` argument for hiding or showing a cross in upper right corner (default `use_x = TRUE`). 
- In `seecol()`: Deprecate the `title` argument and replace by standard `main` and `sub` arguments. 

<!-- Blank line.  --> 


## Minor changes

- Enable probabilistic welcoming messages. 
- Enable **crayon** styles for console text. 

<!-- Blank line.  --> 


## Details 

- Add options to internal `col_distinct()` function. 
- Fix a bug in `grepal()` that caused an error when no color is found. 
- Maintenance: 
    - Rename utility functions `isCol()` and `isHexCol()` to `is_col()` and `is_hex_col()`. 
    - Distribute color functions into separate files. 


<!-- Previous versions: -->  

---------- 

# unikn 0.5.0

This release of **unikn** (v0.5.0) adds new functionality and fixes some bugs. [2022-08-15]  

Changes since last release: 

<!-- Blank line.  --> 

## Major changes 

- Add a `simcol()` function to find similar colors. 
- Add an `ac()` function as a flexible wrapper of `grDevices::adjustcolor()`. 
- Add a `shades_of()` function to conveniently get `n`\ shades of a color. 

<!-- Blank line.  --> 


## Minor changes

- Add a `plot` argument to `grepal()` and `simcol()` to visualize results.
- Add a `distinct` argument to `usecol()` and `simcol()` to remove visual duplicates. 
- Add utility functions for obtaining color transparency values (`get_alpha()`), 
quantifying color distance (`col_distance()`), and 
detecting and filtering visual duplicates (`col_distinct()`). 
- Add an `x_layout` argument to control horizontal positions of text labels (e.g., by numeric increments, centering, right-adjusted). 

<!-- Blank line.  --> 


## Details

- Fix some bugs in README and vignettes. 
- `slide()` now uses the `dim` argument. 


<!-- Previous version: --> 

---------- 

# unikn 0.4.0

This release of **unikn** (v0.4.0) adds new functionality, tweaks aesthetics, and fixes a bug. [2021-03-27]  

Changes since last release: 


## Major changes 

- Add a `grepal()` function to match patterns in the names of `colors()` or color palettes. 
- Change color sequence of `pal_unikn_pref` to increase contrast between adjacent colors. 

<!-- Blank line.  --> 


## Minor changes

- Add `mar_note` argument to `seecol()` for margin note option. 
- Add two new vignettes (on "Color recipes" and "Institutional colors"). 
- Fine-tune aesthetics of `theme_unikn()` and `theme_grau()` for use with **ggplot2**. 
- Add [Travis](https://www.travis-ci.com/) support for [GitHub](https://github.com/) builds. 

<!-- Blank line.  --> 


## Details 

- Adjust display of HEX codes in `seecol()`:  
Show HEX codes on two alternating lines (or with diagonal labels) when length of codes exceed line length(s). 


<!-- Previous version: --> 

---------- 

# unikn 0.3.0

This release of **unikn** (v0.3.0) adds functionality and fixes some bugs. [2020-08-24]  

Changes since last release:  

## Major changes 

- Add `theme_grau()` to provide an alternative **ggplot2** theme. 

## Minor changes

- Add `pal_names` argument to `seecol()` function to allow re-labeling color palettes and colors. 

## Details

- Bug fix: Use `seecol()` to flexibly plot color palettes provided by name or incomplete names. 
- Revise documentation of `seecol()` and `usecol()` functions.  
- Clean up and update online documentation.  


<!-- Previous version: --> 

---------- 

# unikn 0.2.0

This version of **unikn** (v0.2.0) is a maintenance release, adding some functionality, but primarily fixing bugs. [2019-09-25]

Changes since last release: 

## Major changes 

New functionality: 

- Add a `newpal()` function for defining new color palettes (as a named vector or data frame). 
- Add a `theme_unikn()` function to provide a basic **ggplot2** theme. 


## Minor changes

Changes in existing functionality: 

- Add a `col_bg` argument to the `seecol()` function to allow setting background color. 
- Add a `title` argument to the `seecol()` function to allow overwriting the default title (created when `title = NA`). 
- Add `lwd_brd` argument to the `seecol()` function to allow setting the linewidth of shapes (and setting sensible defaults in combination with `col_brd`). 


## Details 

- Bug fix: Correct an error in `seecol()` and `usecol()` that prevented use in other packages (by requiring list of palettes). 
- Bug fix: Prevent showing duplicate color names in `seecol()`, due to searching both the current set of color palettes and **base** R `colors()`. Different names for the same color are now separated by a forward slash (/), duplicates are removed before naming. 
- Bug fix: Allow `isHexCol()` to recognize hexadecimal color values starting with lowercase letters. 
- Cleanup: Remove packages not needed from list of suggested packages. 


<!-- Previous version: --> 

---------- 

# unikn 0.1.0

- Initial release of **unikn** (v0.1.0) on CRAN: <https://CRAN.R-project.org/package=unikn>. [2019-06-15] 


<!-- Footer:  --> 

---------- 

[File `NEWS.md` updated on 2026-12-31.]

<!-- eof. -->
