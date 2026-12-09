# Volcano plotter

Volcano plotter

## Usage

``` r
volcano_plotter(
  pd,
  alpha_level,
  sig_det = c("fdr", "sgpv"),
  point_colors = c(`Up regulated` = "#276419", `Down regulated` = "#8E0152", NS = "grey"),
  point_size = 2,
  label_size = 1.5,
  point_alpha = 0.7,
  interactive = FALSE
)
```

## Arguments

- pd:

  Plot data produced by `volcano_data()`

- alpha_level:

  Significance cutoff level

- sig_det:

  P-value adjustment to determine significance: `"fdr"` or second
  generation p-value (`"sgpv"`)

- point_colors:

  Named vector of colors for `"Up regulated"`, `"Down regulated"`, and
  `"NS"` points

- point_size:

  Size of the
  [`ggplot2::geom_point()`](https://ggplot2.tidyverse.org/reference/geom_point.html)

- label_size:

  Size of the
  [`ggrepel::geom_text_repel()`](https://ggrepel.slowkow.com/reference/geom_text_repel.html)

- point_alpha:

  The transparency of the
  [`ggplot2::geom_point()`](https://ggplot2.tidyverse.org/reference/geom_point.html)

- interactive:

  Whether to plot as interactive with
  `ggiraph::geom_point_interactive()`

## Value

Volcano ggplot
