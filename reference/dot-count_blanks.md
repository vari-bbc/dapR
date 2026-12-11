# Inform user about the number of peptides, samples and batches that contain data below the blank fold-change threshold

Inform user about the number of peptides, samples and batches that
contain data below the blank fold-change threshold

## Usage

``` r
.count_blanks(drop_table, is_batched, .solo)
```

## Arguments

- drop_table:

  a `data.table` containing data falling below the fold-change threshold

- is_batched:

  Whether the data contains batches

- .solo:

  Whether
  [`get_blank_drop_table()`](https://vari-bbc.github.io/dapR/reference/filter_blanks.md)
  was called directly (`TRUE`) or through
  [`filter_blanks()`](https://vari-bbc.github.io/dapR/reference/filter_blanks.md)
  (`FALSE`). Internally used for formatting alerts.

## Value

NONE, prints an alert with counts of peptides, samples and batches
