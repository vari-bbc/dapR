# Plot PCA

PCA scatter plot with blanks and QC pool observations marked with a
border

## Usage

``` r
plot_pca(
  pca,
  x = "PC1",
  y = "PC2",
  color_by = c("Group", "Batch"),
  point_size = 3,
  point_alpha = 0.8,
  ellipse_alpha = 0.5,
  regex_label = NULL
)
```

## Arguments

- pca:

  The PCA and variance explained data from
  [`get_pca()`](https://vari-bbc.github.io/dapR/reference/get_pca.md)

- x, y:

  The principal components (prefixed with "PC") to plot on the X and Y
  axes

- color_by:

  The column (`"Group"` or `"Batch"`) by which to color the points
  (using `aes(fill = ...)`)

- point_size:

  The size of the
  [`ggplot2::geom_point()`](https://ggplot2.tidyverse.org/reference/geom_point.html)

- point_alpha:

  The transparency of the
  [`ggplot2::geom_point()`](https://ggplot2.tidyverse.org/reference/geom_point.html)

- ellipse_alpha:

  The transparency of the
  [`ggplot2::stat_ellipse()`](https://ggplot2.tidyverse.org/reference/stat_ellipse.html)

- regex_label:

  The regular expression used on the Sample column to produce labels for
  the points on the PCA plot. The default behaviour is to extract the
  Sample identifier from the Group label to the end of the string.

## Value

A named list where `pca` is the PCA data and `varex` which contains the
percent variance explained for each PC.
