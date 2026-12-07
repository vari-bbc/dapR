# Filter elist object for zero variance peptides

Filter elist object for zero variance peptides

## Usage

``` r
filter_zero_var(elist, zero_var_rows = NULL)
```

## Arguments

- elist:

  EList object, usually post imputation with
  [`limpa::dpcQuant()`](https://rdrr.io/pkg/limpa/man/dpcQuant.html)

- zero_var_rows:

  Rows with zero variance. Can be specified if
  [`get_zero_var_rows()`](https://vari-bbc.github.io/dapR/reference/get_zero_var_rows.md)
  was already run.

## Value

EList with zero variance peptides removed
