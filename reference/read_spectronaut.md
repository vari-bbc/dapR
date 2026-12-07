# Read data from Spectronaut

Reads data using
[`limpa::readSpectronaut`](https://rdrr.io/pkg/limpa/man/readSpectronaut.html)
and then tidies the resulting `EList` object for QC and filtering

## Usage

``` r
read_spectronaut(filename, re_condition = NULL)
```

## Arguments

- filename:

  File path to Spectronaut CSV file

- re_condition:

  Regex to extract the Condition label. If specified, this runs on top
  of what
  [`limpa::readSpectronaut()`](https://rdrr.io/pkg/limpa/man/readSpectronaut.html)
  populates using the `R.Condition` column.

## Value

tidy `data.table` with

- "Sample": filename of the raw data used to uniquely identify a sample
  (from `R.FileName`)

- "Group": The `R.Condition` column

- "EG.PrecursorId"

- "PG.Genes"

- "PG.ProteinAccessions": Protein Accessions,

- "EG.TotalQuantity": intensities
