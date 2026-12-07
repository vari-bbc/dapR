# Get abundances by condition and peptide or protein

Get abundances by condition and peptide or protein

## Usage

``` r
get_median_by_condition(
  input_data,
  group_by = c("Group", "Batch"),
  level = c("peptide", "protein")
)
```

## Arguments

- input_data:

  tidy proteome dataset, `data.table`

- group_by:

  Whether to compute medians by `"Group"` or `"Batch"`

- level:

  Whether to compute medians by `"peptide"` or `"protein"`

## Value

`data.table` of median abundances by condition
