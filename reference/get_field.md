# Check that a config field including child fields are present

Check that a config field including child fields are present

## Usage

``` r
get_field(field, config)

field_checker(current_subfield, key)
```

## Arguments

- field:

  a full config field such as `project.name` or `paths.data.raw_file`.
  All child fields are checked.

- config:

  The user config as loaded yaml list

- current_subfield:

  a field element from the config. With `paths.data.raw_file` it can be
  the full config object, the `paths` list, or the `data` list.

- key:

  The key of the `current_subfield` to check and return

## Value

The value of the lowest level field

## Details

Given a config field, it starts at the full config checking that each of
the fields levels are present. For example, with
`get_field('paths.data.raw_file', cfg)`, where `cfg` is the loaded user
config, it checks that `paths` is present in config, `data` is present
under `paths` and that `raw_file` is present under `data`, ensuring that
each field level is present. This nested call is done with
[`Reduce()`](https://rdrr.io/r/base/funprog.html) and is equivalent to
`field_checker(cfg, 'paths') |> field_checker('data') |> field_checker('raw_file')`.

## Examples

``` r
cfg_file <- list.files(file.path(system.file(package = "dapR"), "extdata"), pattern = "config.yml", full.names = TRUE)
cfg <- yaml::yaml.load_file(cfg_file)
dapR:::get_field('project.name', cfg)
#> [1] "Project_Name-VBCS-0000"
dapR:::get_field('paths.data', cfg) # gets the `data` list
#> $raw_file
#> [1] "inst/extdata/spectronaut.tsv"
#> 
dapR:::get_field('paths.data.raw_file', cfg)
#> [1] "inst/extdata/spectronaut.tsv"
```
