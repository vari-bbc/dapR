# Count uniquely annotated proteins and peptides

Count uniquely annotated proteins and peptides

## Usage

``` r
count_annotations(input_data)
```

## Arguments

- input_data:

  Input dataset

## Value

`list` of `data.tables`:

- `n_peptides_by_unique`: peptide and protein counts by Sample, Group
  and uniqueness, specified by the `is_unique` column

- `n_peptides_by_group`: peptide counts by Sample and Group

- `n_proteins_by_group`: protein counts by Sample and Group
