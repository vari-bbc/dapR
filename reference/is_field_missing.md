# Check whether a schema field is missing or of the wrong type

Check whether a schema field is missing or of the wrong type

## Usage

``` r
is_field_missing(x, config)
```

## Arguments

- x:

  One config schema list element containing:

  - `field`: full field name with levels delineated by dots, e.g.
    `project.name`

  - `required`: `TRUE` or `FALSE`

  - `type`: expected class, one of `"character"`, `"integer"`,
    `"numeric"`, or `"logical"` (checked with `is()`)

  - `dep` (optional): a list with `key` (dotted field name) and `value`
    (the value that field must have for this field to be required)

  - `err`: message used in the return value's name when the field is
    flagged

- config:

  The loaded config as a nested list, e.g. from
  [`yaml::yaml.load_file()`](https://yaml.r-lib.org/reference/yaml.load.html)

## Value

A named logical of length one. `TRUE` if the field should be flagged,
`FALSE` otherwise. The name is the field name when not flagged, or a
`cli` message of the form `"{.val <field>}: <err>"` (or
`"<field>: expected <type>, got <class>"` for a type mismatch) when
flagged, so callers such as
[`check_required_fields()`](https://vari-bbc.github.io/dapR/reference/check_required_fields.md)
can report all problems together.

## Details

Evaluates a single record from a config schema (see `CONFIG_SCHEMA`)
against a loaded yaml config. The value is looked up with
[`get_field()`](https://vari-bbc.github.io/dapR/reference/get_field.md),
so a dotted `field` such as `paths.data.raw_file` traverses the nested
config list.

A value counts as empty if it is `NULL`, has length zero, or is a
character vector containing an empty string (`""`); `FALSE` and `0` are
valid values, not indications of empty ones.

The field is flagged as missing with `TRUE` when:

- it's present but its class does not match the record's `type`, checked
  with `is()`, regardless of whether the field is required.

- it is empty and unconditionally required (`required = TRUE` with no
  `dep`); or

- it is empty, `required = TRUE`, and its `dep` condition is met, i.e.
  `get_field(dep$key, config)` is
  [`identical()`](https://rdrr.io/r/base/identical.html) to `dep$value`.

The field is marked as not missing with `FALSE` for optional fields,
non-missing fields, and empty fields whose dependency condition is not
met.
