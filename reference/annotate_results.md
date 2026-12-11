# Annotate the differentially abundant proteins with their gene names, fold change, and 2nd-gen p-values

Only singular proteins are annotated. If there are mutliple accessions,
the `gene` column value is `NA` to avoid inaccurate annotations.

## Usage

``` r
annotate_results(
  top_table,
  db = NULL,
  treat_fc_threshold = 1.25,
  annotate_genes = TRUE,
  column = "SYMBOL",
  keytype = "UNIPROT",
  multiVals = "first"
)
```

## Arguments

- top_table:

  Output of
  [`limma::topTable`](https://rdrr.io/pkg/limma/man/toptable.html)

- db:

  The annotation database to use such as org.Hs.eg.db. This package must
  be installed or the function will prompt for its installation when run
  interactively.

- treat_fc_threshold:

  The fold-change threshold used to define second-generation p-values

- annotate_genes:

  Whether to query the `db` to add gene annotations

- column:

  the column to search on (for `mapIds`). Different from `columns` in
  that it can only have a single element for the value

- keytype:

  the keytype that matches the keys used. For the `select` methods, this
  is used to indicate the kind of ID being used with the keys argument.
  For the `keys` method this is used to indicate which kind of keys are
  desired from `keys`

- multiVals:

  What should `mapIds` do when there are multiple values that could be
  returned? Options include:

  first:

  :   This value means that when there are multiple matches only the 1st
      thing that comes back will be returned. This is the default
      behavior

  list:

  :   This will just returns a list object to the end user

  filter:

  :   This will remove all elements that contain multiple matches and
      will therefore return a shorter vector than what came in whenever
      some of the keys match more than one value

  asNA:

  :   This will return an NA value whenever there are multiple matches

  CharacterList:

  :   This just returns a SimpleCharacterList object

  FUN:

  :   You can also supply a function to the `multiVals` argument for
      custom behaviors. The function must take a single argument and
      return a single value. This function will be applied to all the
      elements and will serve a 'rule' that for which thing to keep when
      there is more than one element. So for example this example
      function will always grab the last element in each result:
      ` last <- function(x){x[[length(x)]]} `

## Value

The `top_table` with a gene column corresponding to the protein
accessions
