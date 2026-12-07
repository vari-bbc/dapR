# Drop data that fails to meet the blank fold change threshold as found by `get_blank_drop_table()`

Performs a join on the table of value to be dropped and sets the value
column of the match to NA, returning only non-blank data

## Usage

``` r
drop_blank_filtered(input_data, drop_table, blanks, is_batched)
```

## Arguments

- input_data:

  `data.table` from
  [`read_data()`](https://vari-bbc.github.io/dapR/reference/read_data.md)
  (or helpers
  [`read_proteome_discover()`](https://vari-bbc.github.io/dapR/reference/read_proteome_discover.md)/[`read_spectronaut()`](https://vari-bbc.github.io/dapR/reference/read_spectronaut.md))

- drop_table:

  `data.table` of data points that don't meet the blank fold threshold
  from
  [`get_blank_drop_table()`](https://vari-bbc.github.io/dapR/reference/get_blank_drop_table.md)

- blanks:

  Vector of blank samples

- is_batched:

  Whether the data contains batches

## Value

filtered `input_data` where values in `drop_table` are set to NA and
blank samples removed
