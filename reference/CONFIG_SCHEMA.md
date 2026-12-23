# Config field specification

One record for each field. `required` is `TRUE` or `FALSE`. Requirement
can be conditional on another field specied by a `dep` `list` where the
`key` field is the other field and the `value` is the value the other
field would have to equal for the requirement condition to be met. E.g.:
`sample_parsing.re_condition` is required if `project.processor` ==
"Proteome
Discoverer"`. `type`specifies the type that the input field must be to be considered valid. The`err\`
element is an error message used for required fields if they're not
provided.

## Usage

``` r
CONFIG_SCHEMA
```
