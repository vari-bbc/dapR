# Identify and filter `EList` object for zero variance and sparse peptides

Zero variance peptides include peptides with missing values across all
samples as well as those with zero variance in their intensities. Use
`get_zero_var_rows()` to identify such rows before filtering. NAs are
removed during row variance calculations and any NAs among the zero
variance row indices are treated as zero variance and dropped. Sparse
peptides have fewer non-missing intensities than the smallest number of
samples in any Group: with 10 total samples split into 4 and 6 samples
across two groups, a peptide must have at least 4 intensities to be
preserved. Sparse rows usually include the zero variance rows unless
non-sparse peptides have identical intensities. Identify these
with` get_sparse_rows()`. Both `get_sparse_rows()` and
`get_zero_var_rows()` return a named boolean vector where `TRUE`
indicates sparsity or zero-variance.

## Usage

``` r
filter_zv_sparse(elist, zero_var_rows = NULL, sparse_rows = NULL)

get_zero_var_rows(elist)

filter_zero_var(elist, zero_var_rows = NULL)

get_sparse_rows(elist)

filter_sparse(elist, sparse_rows = NULL)
```

## Arguments

- elist:

  EList object

- zero_var_rows, sparse_rows:

  Rows with zero variance or sparse peptide intensities. Can be
  specified if `get_zero_var_rows()` or `get_sparse_rows()` were already
  run.

## Value

`filter_zv_sparse`: EList object without the sparse and zero variance
peptides

`get_zero_var_rows`: Boolean vector with `TRUE` indicating zero variance
rows

`filter_zero_var`: EList with zero variance peptides removed

`get_sparse_rows`: Boolean vector with `TRUE` indicating sparse rows

`filter_sparse`: Elist with sparse peptides removed

## Details

See <https://support.bioconductor.org/p/9164089/> for discussion on
inclusion of peptides/proteins with missing values during DPC fitting.
