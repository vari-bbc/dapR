# Read and validate the config file

Read and validate the config file

## Usage

``` r
read_config(yaml_file)

validate_config(config)
```

## Arguments

- yaml_file:

  Path to the yaml config file

- config:

  Named list config from
  [`yaml::read_yaml()`](https://yaml.r-lib.org/reference/read_yaml.html)

## Value

yaml list object if validated, error if not
