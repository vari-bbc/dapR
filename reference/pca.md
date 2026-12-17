# Get and plot PCA of the dataset

For visualization purposes only. Replaces all the NA's with 0, which on
the log_2 scale is a intensity of 1, and may cause some data distortions
with the artificially low value of 0.

## Usage

``` r
get_pca(elist)

plot_pca(
  pca,
  x = "PC1",
  y = "PC2",
  color_by = c("Group", "Batch"),
  label_by = c("Group", "Batch"),
  point_size = 3,
  point_alpha = 0.8,
  ellipse = TRUE,
  ellipse_alpha = 0.5,
  regex_label = NULL
)
```

## Arguments

- elist:

  EList object

- pca:

  The PCA and variance explained data from `get_pca()`

- x, y:

  The principal components (prefixed with "PC") to plot on the X and Y
  axes

- color_by:

  The column (`"Group"` or `"Batch"`) by which to color the points
  (using `aes(fill = ...)`)

- label_by:

  The column (`"Group"` or `"Batch"`) by which to label the points

- point_size:

  The size of the
  [`ggplot2::geom_point()`](https://ggplot2.tidyverse.org/reference/geom_point.html)

- point_alpha:

  The transparency of the
  [`ggplot2::geom_point()`](https://ggplot2.tidyverse.org/reference/geom_point.html)

- ellipse:

  Whether to draw an ellipse with
  [`ggplot2::stat_ellipse()`](https://ggplot2.tidyverse.org/reference/stat_ellipse.html)

- ellipse_alpha:

  The transparency of the
  [`ggplot2::stat_ellipse()`](https://ggplot2.tidyverse.org/reference/stat_ellipse.html)

- regex_label:

  A regular expression used on the Sample column with
  [`stringi::stri_extract_first_regex()`](https://rdrr.io/pkg/stringi/man/stri_extract.html)
  to produce labels for the points on the PCA plot as an alternative to
  whats specified by `label_by`.

## Value

List containing PCA object and the variance explained

A named list where `pca` is the PCA data and `varex` which contains the
percent variance explained for each PC.
