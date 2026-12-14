# Plot differential abundance volcanoes

This set of functions are used to produce volcano plot data and make the
visualizations. Volcano plots show unadjusted P-value by log fold
change, colored by whether a data point is significant or not. The top
user-level function is `plot_volcano()` which supports plotting multiple
contrasts. It calls `get_volcano_data()` for each contrast to get and
format the data and `volcano_plotter()` to make the plot. Plots can use
significance cutoffs based on FDR or second-generation P-values,
computed with `annotate_sig()`.

## Usage

``` r
plot_volcano(
  top_table,
  contrasts,
  sig_det = c("fdr", "sgpv"),
  alpha_level = 0.05,
  ...
)

volcano_plotter(
  pd,
  alpha_level,
  sig_det = c("fdr", "sgpv"),
  point_colors = c(`Up regulated` = "#276419", `Down regulated` = "#8E0152", NS = "grey"),
  point_size = 2,
  label_size = 1.5,
  point_alpha = 0.7
)

get_volcano_data(
  top_table,
  contrast,
  sig_det = c("fdr", "sgpv"),
  alpha_level = 0.05
)

annotate_sig(logFC, p_val, fdr_threshold, sig_det = c("fdr", "sgpv"))
```

## Arguments

- top_table:

  The `topTable` results from `pAdjustData()`

- contrasts:

  Vector of contrasts to plot

- sig_det:

  The method to use to determine significance: p-value \< `alpha_level`
  with FDR (`"fdr"`) or second-generation p-value == 0 (`"sgpv"`)

- alpha_level:

  Significance cutoff level

- ...:

  Geom aesthetics passed to `volcano_plotter()`.

- pd:

  Plot data produced by `volcano_data()`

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

- logFC:

  vector of log2 fold changes

- p_val:

  vector of FDR or second-generation p-values

- fdr_threshold:

  Significance threshold for FDR significance

## Value

`plot_volcano()`: A list of ggplots named according to the contrast

`volcano_plotter()`: Single contrast volcano ggplot

`get_volcano_data()`: data.table ready for plotting with
`volcano_plotter()`

`annotate_sig()`: Vector of "Up-" and "Down-regulated", or "NS"

## Details

`plot_volcano()` uses the annotated gene columns produced by
[`annotate_results()`](https://vari-bbc.github.io/dapR/reference/annotate_results.md)
as point labels. If this column is missing it falls back and looks for
genes ("PG.Genes") or protein labels ("PG.ProteinAccessions") provided
in the raw data.
