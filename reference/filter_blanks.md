# Blank filter data by batch

Blank filter data by batch

## Usage

``` r
filter_blanks(input_data, re_blank, fc_threshold = 3)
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

## Value

inputData without the peptides that don't meet the threshold and without
the blanks used for filtering

## Details

For each peptide, a sample value must exceed the loudest process blank
in its own batch by at least `fc_threshold` fold; values that don't are
set to NA. The blanks are only used to decide what to drop – surviving
values keep their original intensities, they are not blank-subtracted.
Expects `input_data` peptide intensities to be log2 transformed, which
makes the fold change a simple subtraction.
