# Helper to annotate change direction and significance for FDR and SGPV

Helper to annotate change direction and significance for FDR and SGPV

## Usage

``` r
annotate_sig(logFC, p_val, fdr_threshold, sig_det = c("fdr", "sgpv"))
```

## Arguments

- logFC:

  vector of log2 fold changes

- p_val:

  vector of FDR or second-generation p-values

- fdr_threshold:

  Significance threshold for FDR significance

- sig_det:

  The method to use to determine significance: p-value \< `alpha_level`
  with FDR (`"fdr"`) or second-generation p-value == 0 (`"sgpv"`)

## Value

Vector of "Up-" and "Down-regulated", or "NS"
