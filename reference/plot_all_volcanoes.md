# Plot volcanoes for all input contrasts

Plot volcanoes for all input contrasts

## Usage

``` r
plot_all_volcanoes(
  top_table,
  contrasts,
  sig_det = c("fdr", "sgpv"),
  alpha_level = 0.05,
  ...
)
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

  Arguments passed on to
  [`plot_volcano`](https://vari-bbc.github.io/dapR/reference/plot_volcano.md)

  `contrast`

  :   Contrast to plot

## Value

A list of plots
