# Get the Detection Probability Curve, with a progress indicator

Just a wrapper for
[`limpa::dpc()`](https://rdrr.io/pkg/limpa/man/dpc.html) that shows a
spinner as feedback. Uses a background process to run the function. To
use additional arguments, run
[`limpa::dpc()`](https://rdrr.io/pkg/limpa/man/dpc.html) directly.

## Usage

``` r
get_dpc(elist)
```

## Arguments

- elist:

  EList object

## Value

limpa DPC
