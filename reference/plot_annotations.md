# Plot uniquely annotated features

Plot uniquely annotated features

## Usage

``` r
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

- counts:

  One counts `data.table` element from
  [`count_annotations()`](https://vari-bbc.github.io/dapR/reference/count_annotations.md)
  output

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

  Vector of colors to use

- blank_color:

  Color to use for blanks

## Value

`ggplot` bar plot of protein and peptide counts colored by uniqueness
