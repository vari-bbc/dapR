# Produce volcano plot data for a single contrast

Produce volcano plot data for a single contrast

## Usage

``` r
get_volcano_data(
  top_table,
  contrast,
  sig_det = c("fdr", "sgpv"),
  alpha_level = 0.05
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

## Value

data.table ready for plotting with
[`volcano_plotter()`](https://vari-bbc.github.io/dapR/reference/volcano_plotter.md)
