# Get plot colors for experimental groups with a separate color for blanks

Get plot colors for experimental groups with a separate color for blanks

## Usage

``` r
get_annotation_colors(
  df,
  column = "Group",
  pal = pals::tol(),
  blank_color = "#666666",
  re_blank = "PB|Process_Blank|Process Blank"
)
```

## Arguments

- df:

  Input dataset

- column:

  Column to color by

- pal:

  Vector of colors to use. Must be at least as many as the number of
  non-blank groups in the data.

- blank_color:

  Color to use for blanks

- re_blank:

  Regular expression to identify blanks

## Value

A vector of colors named by the experimental group
