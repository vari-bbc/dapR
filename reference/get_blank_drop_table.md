# Identify data that falls under the provided threshold by batch across batches

Identify data that falls under the provided threshold by batch across
batches

## Usage

``` r
get_blank_drop_table(
  input_data,
  re_blank,
  fc_threshold = 5,
  is_batched = NULL,
  .solo = TRUE
)
```

## Arguments

- input_data:

  `data.table` from
  [`read_data()`](https://vari-bbc.github.io/dapR/reference/read_data.md)
  (or helpers
  [`read_proteome_discover()`](https://vari-bbc.github.io/dapR/reference/read_proteome_discover.md)/[`read_spectronaut()`](https://vari-bbc.github.io/dapR/reference/read_spectronaut.md))

- re_blank:

  Regular expression used to extract blank identifier

- fc_threshold:

  Fold change threshold comparted to blanks below which data are
  filtered out

- is_batched:

  Whether the data contains batches

- .solo:

  Whether `get_blank_drop_table()` was called directly (`TRUE`) or
  through
  [`filter_blanks()`](https://vari-bbc.github.io/dapR/reference/filter_blanks.md)
  (`FALSE`). Used for formatting alerts.

## Value

named list where `drop_table` is a data.table containing peptides below
the set threshold and `blanks` are the Sample names corresponding to
blank samples. This table does not contain any of the blanks or other
control sequences.

## Details

For each peptide, a sample value must exceed the loudest process blank
in its own batch by at least `fc_threshold` fold; values that don't are
set to NA. The blanks are only used to decide what to drop – surviving
values keep their original intensities, they are not blank-subtracted.
Expects `input_data` peptide intensities to be log2 transformed, which
makes the fold change a simple subtraction.
