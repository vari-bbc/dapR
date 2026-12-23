# Read and validate the config file

Read and validate the config file

## Usage

``` r
read_config(yaml_file)

validate_config(config)
```

## Arguments

- yaml_file:

  Path to the yaml config file

- config:

  Named list config from
  [`yaml::read_yaml()`](https://yaml.r-lib.org/reference/read_yaml.html)

## Value

yaml list object if validated, error if not

## Details

Supported config fields described below. They must appear in the config
YAML with the same nested structure as seen in this guide.

- `project`:

  - `name`: **REQUIRED**, project name and ID number

  - `processor`: **REQUIRED**, the tool used to produce the raw data
    ("Spectronaut" or "Proteome Discoverer")

  - `seed`: optional, store a seed to set across the project

- `paths`: File paths that must exist if specified

  - `data`: Parent that may contain paths to any data files

  - `data.raw_file`: **REQUIRED**, path to the raw data file used in
    analysis

  - `metadata`: optional, parent field that may contain additional
    metadata file fields like `project.metadata.sample_form`

  - `results`: optional, parent field that may contain paths to store
    intermediate results

- `experiment`: Experiment configuration

  - `batched`: **REQUIRED**, whether the experiment contained batches

  - `paired`: **REQUIRED**, whether the experiment was paired

- `sample_parsing`: each is **REQUIRED** unless specified as optional.
  Regular expressions to extract identifiers from sample names. Given
  `S1_A_B1`

  - `re_sample_id`: optional, Sample ID to get `S1`
    ([`stringi::stri_extract_first_regex()`](https://rdrr.io/pkg/stringi/man/stri_extract.html))

  - `re_condition`: condition/Group to get `A`. **REQUIRED IF** Proteome
    Discoverer. Optional for Spectronaut data as this should come from
    the `R.Condition` column. Any regex specified here will be applied
    on top of the identifier in this column. Uses
    [`stringi::stri_extract_first_regex()`](https://rdrr.io/pkg/stringi/man/stri_extract.html)).

  - `re_blank`: **REQUIRED**, if this pattern is present in a sample
    name, it is considered a blank for blank filtering and setting blank
    colors in plots. If blank samples have the string "PB" identifying
    them, set to `"PB"` to correctly call a sample like `S1_PB_B1`.

  - `re_batch`: **REQUIRED IF** data have batches to get `B1`

  - `re_pair`: pair identifier, **REQUIRED IF** data are paired

  - `excluded_samples`: Full sample names of samples to exclude. **Not**
    a regular expression.

- `analysis`: Analysis configuration

  - `protein_level`: **REQUIRED**, whether this analysis is at the
    protein level instead of the peptide level

  - `custom_plotting_order`: An array containing all the Groups or
    condition labels in the order they should be factored for plotting.
    Use "R.Condition" to identify group labels over "R.FileName" with
    Spectronaut data.

  - `contrasts`: **REQUIRED**, specify the contrasts of interest here in
    the form `"A - B"` where a dash specifies the comparison. For
    Spectronaut data use the "R.Condition" column instead of the
    "R.FileName" to identify group labels. Group identifiers may not
    have dashes in them like `"A-1 - B-1"`. Dashes in Group identifiers
    in the data are converted to `_` when imported so substitute dashes
    with `_` here even if the raw data contain `-`. Multiple dashes are
    accepted only for delta-delta contrasts: `"(A - C) - (B - D)"`.

  - `blank_fold_change_threshold`: **REQUIRED**, absolute fold-change
    threshold between an experimental sample's intensity and a blank's
    intensity below which that data point is dropped.

  - `treat_fold_change_threshold`: **REQUIRED**, the absolute
    fold-change threshold used to define second-generation p-values

  - `annotate_genes`: **REQUIRED**, Whether to add gene annotation using
    the `organism_annotation_package` database

  - `organism_annotation_package`: **REQUIRED IF** `annotate_genes` is
    `TRUE`, genome-wide annotation for the species e.g. "org.Hs.eg.db"
    for Human.

  - `organism_keytype`, `organism_column`: The keytypes used to query
    the annotation package. See `?annotate_results()`
