# Get differentially abundant proteins

See also
[`?limma::contrasts.fit`](https://rdrr.io/pkg/limma/man/contrasts.fit.html)
and [`?limma::eBayes`](https://rdrr.io/pkg/limma/man/ebayes.html)

## Usage

``` r
get_diff_abundance(
  elist,
  contrasts,
  is_protein_level,
  is_batched,
  is_paired,
  re_pair = NULL,
  plot = TRUE,
  trend = TRUE,
  robust = TRUE
)
```

## Arguments

- elist:

  protein-level EList produced by dpcQuant().

- contrasts:

  Character vector of contrasts of interest (`A - B`) used to build the
  design matrix

- is_protein_level:

  Whether this analysis is at the protein-level and not at the peptide
  level

- is_batched:

  Whether the data contains batches

- is_paired:

  Whether the data is paired

- re_pair:

  Regular expression to identify pairs from the `Sample` name

- plot:

  should the variance trend be plotted?

- trend:

  logical, should an intensity-dependent trend be allowed for the prior
  variance? If `FALSE` then the prior variance is constant.
  Alternatively, `trend` can be a row-wise numeric vector, which will be
  used as the covariate for the prior variance.

- robust:

  logical, should the estimation of `df.prior` and `var.prior` be
  robustified against outlier sample variances?

## Value

Combined
[`limma::topTable`](https://rdrr.io/pkg/limma/man/toptable.html) for
each contrast
