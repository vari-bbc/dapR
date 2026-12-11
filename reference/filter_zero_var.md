# Identify and filter `EList` object for zero variance peptides

Zero variance peptides include peptides with missing values across all
samples as well as those with zero variance in their intensities. Use
`get_zero_var_rows()` to identify such rows before filtering. NAs are
removed during row variance calculations and any NAs among the zero
variance row indices are treated as zero variance and dropped.

## Usage

``` r
filter_zero_var(elist, zero_var_rows = NULL)

get_zero_var_rows(elist)
```

## Arguments

- elist:

  EList object, usually post imputation with
  [`limpa::dpcQuant()`](https://rdrr.io/pkg/limpa/man/dpcQuant.html)

- zero_var_rows:

  Rows with zero variance. Can be specified if `get_zero_var_rows()` was
  already run.

## Value

EList with zero variance peptides removed

Vector of row numbers with zero variance
