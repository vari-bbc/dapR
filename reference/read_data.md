# Import proteomics data

Handles import from Spectronaut and Proteome Discover. Dispatches the
required reader function to read data and adds batch identifiers if
present. Can also format the condition and sample names and set the
levels of the `Group` column that get carried into the downsteram
analysis and visualization. Identifies dashes in the Group or Condition
names and replaces with underscores.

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
```

## Arguments

- filename:

  File path to Spectronaut or Proteome Discover data

- type:

  The proteomics software used to produce the input data `"Spectronaut"`
  or `"Proteome Discover"`

- is_batched:

  Whether there are batches in the data

- re_batch:

  Regular expression used to extract batch identifier

- re_condition:

  Regular expression used to extract condition identifier from proteome
  discover into a `Group` column. With Spectronaut, it formats the
  `R.Condition` column.

- re_sample_id:

  Regular expression used to extract Sample IDs to replace the default
  `Sample` values

- group_order:

  Levels to set the `Group` column for downstream plotting

- exclude:

  Samples to exclude from the dataset
