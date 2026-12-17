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
  plot = TRUE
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

## Value

Combined
[`limma::topTable`](https://rdrr.io/pkg/limma/man/toptable.html) for
each contrast
