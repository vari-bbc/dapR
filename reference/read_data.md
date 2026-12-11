# Import proteomics data from Spectronaut and Proteome Discoverer

Handles import from Spectronaut and Proteome Discover. Dispatches the
required reader function to read data and adds batch identifiers if
present. Then can format the condition and sample names and set the
levels of the `Group` column that get carried into the downsteram
analysis and visualization. Identifies dashes in the Group or Condition
names and replaces with underscores. `read_spectronaut()` reads with
[`limpa::readSpectronaut()`](https://rdrr.io/pkg/limpa/man/readSpectronaut.html)
and then tidies the resulting `EList` object for QC and filtering.

## Usage

``` r
read_data(
  filename,
  type = c("Spectronaut", "Proteome Discoverer"),
  is_batched = NULL,
  re_batch = NULL,
  re_condition = NULL,
  re_sample_id = NULL,
  group_order = NULL,
  exclude = NULL
)

read_proteome_discover(filename, re_condition)

read_spectronaut(filename, re_condition = NULL)
```

## Arguments

- filename:

  File path to Spectronaut (TSV) or Proteome Discover data (Excel file)

- type:

  The proteomics software used to produce the input data `"Spectronaut"`
  or `"Proteome Discover"`

- is_batched:

  Whether there are batches in the data

- re_batch:

  Regular expression used to extract batch identifier

- re_condition:

  Regular expression used to extract condition identifier. With
  Spectronaut, it formats the `R.Condition` column on top of what
  [`limpa::readSpectronaut()`](https://rdrr.io/pkg/limpa/man/readSpectronaut.html)
  populates using the `R.Condition` column.

- re_sample_id:

  Regular expression used to extract Sample IDs to replace the default
  `Sample` values

- group_order:

  Levels to set the `Group` column for downstream plotting. These factor
  levels are preserved through subsequent analysis steps.

- exclude:

  Samples to exclude from the dataset

## Value

`read_data()`: tidy `data.table` with

- "Sample",

- "EG.PrecursorId",

- "PG.ProteinAccessions",

- "EG.Qvalue",

- "SampleID"

- "Batch"

`read_proteome_discover()`: tidy `data.table` with

- "R.FileName",

- "EG.PrecursorId",

- "PG.ProteinAccessions",

- "EG.Qvalue",

- "Sample"

- "Batch"

`read_spectronaut()`: tidy `data.table` with

- "Sample": filename of the raw data used to uniquely identify a sample
  (from `R.FileName`)

- "Group": The `R.Condition` column

- "EG.PrecursorId"

- "PG.Genes"

- "PG.ProteinAccessions": Protein Accessions,

- "EG.TotalQuantity": intensities
