# Identify and filter intensities below blank levels

For each peptide, a sample value must exceed the loudest process blank
in its own batch by at least `fc_threshold` fold; values that don't are
set to NA. The blanks are only used to decide what to drop - surviving
values keep their original intensities, they are not blank-subtracted.
Expects `input_data` peptide intensities to be log2 transformed, which
makes the fold change a simple subtraction. `filter_blanks()` identifies
the data to remove using `get_batch_drop_table()`.
`drop_blank_filtered()` drops that data by joining `input_data` on
`drop_table`, setting the value column of the match to NA and returning
only non-blank samples.

## Usage

``` r
filter_blanks(input_data, re_blank, fc_threshold = 3)

get_blank_drop_table(
  input_data,
  re_blank,
  fc_threshold = 5,
  is_batched = NULL,
  .solo = TRUE
)

drop_blank_filtered(input_data, drop_table, blanks, is_batched)
```

## Arguments

- input_data:

  `data.table` from
  [`read_data()`](https://vari-bbc.github.io/dapR/reference/read_data.md)
  (or helpers
  [`read_proteome_discover()`](https://vari-bbc.github.io/dapR/reference/read_data.md)/[`read_spectronaut()`](https://vari-bbc.github.io/dapR/reference/read_data.md))

- re_blank:

  Regular expression used to extract blank identifier

- fc_threshold:

  Fold change threshold comparted to blanks below which data are
  filtered out

- is_batched:

  Whether the data contains batches

- .solo:

  Whether `get_blank_drop_table()` was called directly (`TRUE`) or
  through `filter_blanks()` (`FALSE`). Internally used for formatting
  alerts.

- drop_table:

  `data.table` of data points that don't meet the blank fold threshold
  from `get_blank_drop_table()`

- blanks:

  Vector of blank samples

## Value

`filter_blanks()`: inputData without the peptides that don't meet the
threshold and without the blanks used for filtering

`get_blank_drop_table()`: named list where `drop_table` is a data.table
containing peptides below the set threshold and `blanks` are the Sample
names corresponding to blank samples. The `blanks` are provided because
`drop_table` does not contain any of the blanks or other control
sequences that need to be dropped so it can be used to examine the
non-blank data that gets removed.

`drop_blank_filtered()`: filtered `input_data` where values in
`drop_table` are set to NA and blank samples removed
