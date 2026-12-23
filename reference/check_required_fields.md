# Check that provided config meets presence and type requirements

Check that provided config meets presence and type requirements

## Usage

``` r
check_required_fields(config, schema)
```

## Arguments

- config:

  The loaded config as a nested list, e.g. from
  [`yaml::read_yaml()`](https://yaml.r-lib.org/reference/read_yaml.html)

- schema:

  A config schema list (`CONFIG_SCHEMA`), each with `field`, `required`,
  `type`, and optionally `dep` and `err`

## Value

Invisibly `NULL` if no fields are flagged. Otherwise aborts listing
every flagged field and its associated error.

## Details

Runs
[`is_field_missing()`](https://vari-bbc.github.io/dapR/reference/is_field_missing.md)
on every required field from `CONFIG_SCHEMA` and collects the missing or
wrong type fields. The boolean vector of missing status is named with
the field name and the error message for that field from the config.
