# Get and plot abundances by condition and peptide or protein

Get and plot abundances by condition and peptide or protein

## Usage

``` r
get_median_by_condition(
  input_data,
  group_by = c("Group", "Batch"),
  level = c("peptide", "protein")
)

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

  tidy proteome dataset, `data.table`

- group_by:

  Whether to compute medians by `"Group"` or `"Batch"`

- level:

  Whether to compute medians by `"peptide"` or `"protein"`

- re_blank:

  Regular expression to identify blanks

- pal:

  Vector of colors to use. Must be at least as many as the number of
  non-blank groups in the data.

- blank_color:

  Color to use for blanks

## Value

`get_median_by_condition()`: `data.table` of median abundances by
condition

`plot_median_by_condition()`: `ggplot` of abundances by condition and
group
