# Plot volcano for a single contrast

Uses the annotated gene columns as point labels. If unavailable it falls
back and looks for genes ("PG.Genes") or protein labels
("PG.ProteinAccessions") from the raw data.

## Usage

``` r
plot_volcano(
  top_table,
  contrast,
  sig_det = c("fdr", "sgpv"),
  alpha_level = 0.05,
  ...
)
```

## Arguments

- top_table:

  The `topTable` results from `pAdjustData()`

- contrast:

  Contrast to plot

- sig_det:

  The method to use to determine significance: p-value \< `alpha_level`
  with FDR (`"fdr"`) or second-generation p-value == 0 (`"sgpv"`)

- alpha_level:

  Significance cutoff level

- ...:

  Geom aesthetics passed to
  [`volcano_plotter()`](https://vari-bbc.github.io/dapR/reference/volcano_plotter.md).

## Value

Volcano ggplot
