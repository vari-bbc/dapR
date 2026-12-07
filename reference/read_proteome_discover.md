# Read data from Proteome Discover

Read data from Proteome Discover

## Usage

``` r
read_proteome_discover(filename, re_condition)
```

## Arguments

- filename:

  File path to Proteome Discover `.xlsx` file

- re_condition:

  Regex to extract the Condition label

## Value

tidy `data.table` with

- "R.FileName",

- "EG.PrecursorId",

- "PG.ProteinAccessions",

- "EG.Qvalue",

- "Sample"

- "Batch"
