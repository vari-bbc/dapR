# Count and plot uniquely annotated proteins and peptides

`count_annotations()` counts peptides and proteins by Sample and by
their uniqueness, defined by the presence of a `;` character in the
protein accessions. `plot_annotations()` visualizes these counts by
their kind, whether protein or peptide, coloring by Group or uniqueness.
To show the counts table in a report, use `get_annotation_table()` which
pivots the tidy counts by uniqueness wider making individual columns for
unique and non-unique peptides and proteins.

## Usage

``` r
count_annotations(input_data)

get_annotation_table(counts)

plot_annotations(
  counts,
  kind = c("peptide", "protein"),
  color_by = c("Group", "is_unique"),
  label_counts = FALSE,
  facet_batch = FALSE,
  re_blank = "PB|Process_Blank|Process Blank",
  pal = pals::tol(),
  blank_color = "#666666"
)
```

## Arguments

- input_data:

  Input dataset

- counts:

  Annotation counts list object from `count_annotations()` containing
  `$n_by_unique` and `$n_by_group`.

- kind:

  Whether to plot `"peptides"` or `"proteins"`

- color_by:

  Whether to color annotations at the `"Group"` level or based on
  whether the annotation `"is_unique"` at the Sample level

- label_counts:

  Whether to add the counts as labels above the bars

- facet_batch:

  Whether to add faceting if batches are present

- re_blank:

  Regular expression to identify blanks

- pal:

  Vector of colors to use. Must be at least as many as the number of
  non-blank groups in the data.

- blank_color:

  Color to use for blanks

## Value

`count_annotations()`: `list` of `data.tables`:

- `n_by_unique`: peptide and protein counts by Sample, Group and
  uniqueness, specified by the `is_unique` column

- `n_by_group`: peptide and protein counts by Sample and Group, a
  summary by Sample of `n_by_unique`

`get_annotation_table()`: a `data.table` with unique and non-unique
counts of both peptides and proteins

`plot_annotations()`: `ggplot` bar plot of protein and peptide counts
colored by uniqueness
