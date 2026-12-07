# Verify contrast formatting and group existence in data

Dashes can only be between groups to indicate the contrast. A_1 - B_1
not A-1 - B-1. The contrast dashes should be surrounded by a space
character.

## Usage

``` r
verify_contrasts(contrasts, data_groups)
```

## Arguments

- contrasts:

  A vector of contrast strings

- data_groups:

  The set of Groups or conditions in the data, e.g.
  elist\$targets\$Groups

## Value

contrasts, same as input if it doesn't have any '-', else with '-' in
group names replaced with '\_'
