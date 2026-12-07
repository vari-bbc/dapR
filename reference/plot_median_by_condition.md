# Plot abundances by condition and peptide or protein

Plot abundances by condition and peptide or protein

## Usage

``` r
plot_median_by_condition(
  input_data,
  group_by = c("Group", "Batch"),
  level = c("peptide", "protein"),
  re_blank = "PB|Process_Blank|Process Blank",
  pal = pals::tol(),
  blank_color = "#666666"
)
```

## Arguments

- input_data:

  Median abundances by peptide or protein

- group_by:

  Whether to compute medians by `"Group"` or `"Batch"`

- level:

  Whether to compute medians by `"peptide"` or `"protein"`

- re_blank:

  Regular expression to identify blanks

- pal:

  Vector of colors to use

- blank_color:

  Color to use for blanks

## Value

ggplot of abundances by condition and group
