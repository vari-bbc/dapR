#' Read and validate the config file
#'
#' @details
#' Supported config fields described below. They must appear in the config YAML
#' with the same nested structure as seen in this guide.
#'
#'  - `project`:
#'    - `name`: **REQUIRED**, project name and ID number
#'    - `processor`: **REQUIRED**, the tool used to produce the raw data ("Spectronaut" or "Proteome Discoverer")
#'    - `seed`: optional, store a seed to set across the project
#'
#'  - `paths`: File paths that must exist if specified
#'    - `data`: Parent that may contain paths to any data files
#'    - `data.raw_file`: **REQUIRED**, path to the raw data file used in analysis
#'    - `metadata`: optional, parent field that may contain additional metadata
#'    file fields like `project.metadata.sample_form`
#'    - `results`: optional, parent field that may contain paths to store intermediate results
#'
#'  - `experiment`: Experiment configuration
#'    - `batched`: **REQUIRED**, whether the experiment contained batches
#'    - `paired`: **REQUIRED**, whether the experiment was paired
#'
#'  - `sample_parsing`: each is **REQUIRED** unless specified as optional. Regular
#'  expressions to extract identifiers from sample names. Given `S1_A_B1`
#'    - `re_sample_id`: optional, Sample ID to get `S1` (`stringi::stri_extract_first_regex()`)
#'    - `re_condition`: condition/Group to get `A`. **REQUIRED IF** Proteome
#'    Discoverer. Optional for Spectronaut data as this should come from the
#'    `R.Condition` column. Any regex specified here will be applied on top of
#'    the identifier in this column. Uses `stringi::stri_extract_first_regex()`).
#'    - `re_blank`: **REQUIRED**, if this pattern is present in a sample name,
#'    it is considered a blank for blank filtering and setting blank colors in
#'    plots. If blank samples have the string "PB" identifying them, set to
#'    `"PB"` to correctly call a sample like `S1_PB_B1`.
#'    - `re_batch`: **REQUIRED IF** data have batches to get `B1`
#'    - `re_pair`: pair identifier, **REQUIRED IF** data are paired
#'    - `excluded_samples`: Full sample names of samples to exclude. **Not** a regular expression.
#'
#'  - `analysis`: Analysis configuration
#'    - `protein_level`: **REQUIRED**, whether this analysis is at the protein level instead of the peptide level
#'    - `custom_plotting_order`: An array containing all the Groups or
#'    condition labels in the order they should be factored for plotting. Use
#'    "R.Condition" to identify group labels over "R.FileName" with Spectronaut
#'    data.
#'    - `contrasts`: **REQUIRED**, specify the contrasts of interest here in
#'    the form `"A - B"` where a dash specifies the comparison. For Spectronaut
#'    data use the "R.Condition" column instead of the "R.FileName" to identify
#'    group labels. Group identifiers may not have dashes in them like `"A-1 -
#'    B-1"`. Dashes in Group identifiers in the data are converted to `_` when
#'    imported so substitute dashes with `_` here even if the raw data contain
#'    `-`. Multiple dashes are accepted only for delta-delta contrasts: `"(A -
#'    C) - (B - D)"`.
#'    - `blank_fold_change_threshold`: **REQUIRED**, absolute fold-change
#'    threshold between an experimental sample's intensity and a blank's
#'    intensity below which that data point is dropped.
#'    - `treat_fold_change_threshold`: **REQUIRED**, the absolute fold-change
#'    threshold used to define second-generation p-values
#'    - `annotate_genes`: **REQUIRED**, Whether to add gene annotation using the `organism_annotation_package` database
#'    - `organism_annotation_package`: **REQUIRED IF** `annotate_genes` is
#'    `TRUE`, genome-wide annotation for the species e.g. "org.Hs.eg.db" for
#'    Human.
#'    - `organism_keytype`, `organism_column`: The keytypes used to query the
#'    annotation package. See `?annotate_results()`
#'
#' @param yaml_file Path to the yaml config file
#'
#' @return yaml list object if validated, error if not
#' @export
read_config <- function(yaml_file) {
  config <- yaml::read_yaml(yaml_file)
  check_required_fields(config, CONFIG_SCHEMA)
  validate_config(config)
}

#' Check whether a schema field is missing or of the wrong type
#'
#' @details
#' Evaluates a single record from a config schema (see `CONFIG_SCHEMA`) against
#' a loaded yaml config. The value is looked up with `get_field()`, so a dotted
#' `field` such as `paths.data.raw_file` traverses the nested config list.
#'
#' A value counts as empty if it is `NULL`, has length zero, or is a character
#' vector containing an empty string (`""`); `FALSE` and `0` are valid
#' values, not indications of empty ones.
#'
#' The field is flagged as missing with `TRUE` when:
#' - it's present but its class does not match the record's `type`, checked
#'   with `is()`, regardless of whether the field is required.
#' - it is empty and unconditionally required (`required = TRUE` with no
#'   `dep`); or
#' - it is empty, `required = TRUE`, and its `dep` condition is met, i.e.
#'   `get_field(dep$key, config)` is `identical()` to `dep$value`.
#'
#' The field is marked as not missing with `FALSE` for optional fields,
#' non-missing fields, and empty fields whose dependency condition is not met.
#'
#' @param x One config schema list element containing:
#'   * `field`: full field name with levels delineated by dots, e.g. `project.name`
#'   * `required`: `TRUE` or `FALSE`
#'   * `type`: expected class, one of `"character"`, `"integer"`, `"numeric"`,
#'     or `"logical"` (checked with `is()`)
#'   * `dep` (optional): a list with `key` (dotted field name) and `value`
#'     (the value that field must have for this field to be required)
#'   * `err`: message used in the return value's name when the field is flagged
#' @param config The loaded config as a nested list, e.g. from `yaml::yaml.load_file()`
#'
#' @return A named logical of length one. `TRUE` if the field should be
#'   flagged, `FALSE` otherwise. The name is the field name when not flagged,
#'   or a `cli` message of the form `"{.val <field>}: <err>"` (or
#'   `"<field>: expected <type>, got <class>"` for a type mismatch) when
#'   flagged, so callers such as `check_required_fields()` can report all
#'   problems together.
#'
#' @keywords internal
is_field_missing <- function(x, config) {
  val <- get_field(x$field, config)
  # `""` (and empty vectors) count as missing, not present
  is_empty <- is.null(val) || length(val) == 0L || (is.character(val) && any(!nzchar(val)))
  if (!is_empty && !is(val, x$type)) {
    msg <- sprintf("{.val %s}: expected %s, got %s", x$field, x$type, class(val)[1])
    return(setNames(TRUE, msg))
  }

  # not required or not missing -> NOT missing
  if (!isTRUE(x$required) || !is_empty) {
    return(setNames(FALSE, x$field))
  }

  # missing with no dependency clause -> IS missing
  if (is.null(x$dep)) {
    return(setNames(TRUE, sprintf("{.val %s}: %s", x$field, x$err)))
  }

  # missing with unmet dependency clause -> IS missing
  condition_met <- identical(get_field(x$dep[["key"]], config), x$dep[["value"]])
  if (!condition_met) {
    return(setNames(FALSE, x$field))
  }
  setNames(TRUE, sprintf("{.val %s}: %s", x$field, x$err))
}

#' Check that a config field including child fields are present
#'
#' @details
#' Given a config field, it starts at the full config checking that each of the
#' fields levels are present. For example, with
#' `get_field('paths.data.raw_file', cfg)`, where `cfg` is the loaded user
#' config, it checks that `paths` is present in config, `data` is present under
#' `paths` and that `raw_file` is present under `data`, ensuring that each
#' field level is present. This nested call is done with `Reduce()` and is
#' equivalent to
#' `field_checker(cfg, 'paths') |> field_checker('data') |> field_checker('raw_file')`.
#'
#' @param field a full config field such as `project.name` or
#' `paths.data.raw_file`. All child fields are checked.
#' @param config The user config as loaded yaml list
#' @return The value of the lowest level field
#'
#' @keywords internal
#' @examples
#' cfg_file <- list.files(file.path(system.file(package = "dapR"), "extdata"), pattern = "config.yml", full.names = TRUE)
#' cfg <- yaml::yaml.load_file(cfg_file)
#' dapR:::get_field('project.name', cfg)
#' dapR:::get_field('paths.data', cfg) # gets the `data` list
#' dapR:::get_field('paths.data.raw_file', cfg)
get_field <- function(field, config) {
  field_elements <- strsplit(field, ".", fixed = TRUE)[[1]]
  Reduce(field_checker, field_elements, init = config)
}

#' @rdname get_field
#' @param current_subfield a field element from the config. With `paths.data.raw_file`
#' it can be the full config object, the `paths` list, or the `data` list.
#' @param key The key of the `current_subfield` to check and return
field_checker <- function(current_subfield, key) {
  if (is.list(current_subfield) && key %in% names(current_subfield)) {
    current_subfield[[key]]
  } else {
    NULL
  }
}


#' Check that provided config meets presence and type requirements
#'
#' @details
#' Runs `is_field_missing()` on every required field from `CONFIG_SCHEMA` and
#' collects the missing or wrong type fields. The boolean vector of missing
#' status is named with the field name and the error message for that field
#' from the config.
#'
#' @param config The loaded config as a nested list, e.g. from `yaml::read_yaml()`
#' @param schema A config schema list (`CONFIG_SCHEMA`), each with
#' `field`, `required`, `type`, and optionally `dep` and `err`
#'
#' @return Invisibly `NULL` if no fields are flagged. Otherwise aborts listing
#' every flagged field and its associated error.
#'
#' @keywords internal
check_required_fields <- function(config, schema) {
  if (length(config) == 0 || length(schema) == 0) {
    cli::cli_abort("Neither {.val config} nor {.val schema} should be empty")
  }
  is_missing <- sapply(schema, is_field_missing, config = config)
  if (!any(is_missing)) {
    return(invisible(NULL))
  }
  missing_fields <- setNames(
    names(is_missing)[which(is_missing)],
    rep("x", sum(is_missing))
  )
  cli::cli_abort(c("Required fields found missing:", missing_fields))
}

#' @rdname read_config
#'
#' @param config Named list config from `yaml::read_yaml()`
#' @export
validate_config <- function(config) {
  info <- cli::cli_alert_info
  warn <- cli::cli_alert_warning
  h1 <- \(x) cli::cli_h1(cli::col_magenta(x))
  h2 <- \(x) cli::cli_h2(cli::col_blue(x))
  h3 <- \(x) cli::cli_h3(cli::col_cyan(x))

  h1(config$project$name)

  supported_processors <- c("Spectronaut", "Proteome Discoverer")
  supported_error <- "Should be {.or {supported_processors}}"
  processor <- config$project$processor
  if (processor %notin% supported_processors) {
    cli::cli_abort(c("{.str {processor}} is not supported", supported_error))
  }

  info("Data generated by {.strong {config$project$processor}}")
  info("Seed set to {.val {config$project$seed}}")

  h2("Paths")
  data_path <- config$paths$data
  check_data_paths(data_path)

  h2("Experiment")
  analysis <- config$experiment
  info("Data is {.strong {ifelse(analysis$batched, '', 'not ')}batched}")
  info("Data is {.strong {ifelse(analysis$paired, '', 'not ')}paired}")
  if (analysis$batched && analysis$paired) {
    cli::cli_abort(
      "This workflow does not support both batched and paired design"
    )
  }

  h2("Samples")
  exclude <- config$sample_parsing$excluded_samples
  if (is.null(exclude)) {
    info("Not excluding any samples")
  } else {
    info("Excluding the following samples")
    cli::cli_ul(exclude)
  }

  h2("Analysis")

  h3("Filtering thresholds")
  analysis <- config$analysis
  thresholds <- analysis[c(
    "blank_fold_change_threshold",
    "treat_fold_change_threshold"
  )]
  check_values(thresholds, "Threshold")
  info("Using a blank fold change threshold of {.val {thresholds[[1]]}}")
  info("Using a treat fold change threshold of {.val {thresholds[[2]]}}")

  h3("Contrasts")
  check_contrasts(analysis$contrasts)

  h3("Annotation")
  annot_pkg <- analysis$organism_annotation_package
  pkg_reason <- "for gene annotations"
  if (rlang::is_installed(annot_pkg)) {
    info("Using {.pkg {analysis$organism_annotation_package}} {pkg_reason}")
  } else {
    rlang::check_installed(annot_pkg, reason = pkg_reason)
  }

  config
}


#' Check that data paths were specified and exist
#'
#' Checks that inputs are not null or empty strings
#'
#' @param data_path File path to check
#'
#' @return None, provides errors and messages
#' @keywords internal
check_data_paths <- function(data_path) {
  null_paths <- vapply(
    data_path,
    \(x) is.null(x) || !nzchar(x),
    FUN.VALUE = logical(1)
  )

  if (any(null_paths)) {
    cli::cli_abort(c(
      "Required data paths not provided:",
      "x" = "{.val {names(data_path)[null_paths]}}"
    ))
  }

  cli::cli_alert_info("Input data paths:")
  cli::cli_ul(glue::glue("{{.file {data_path}}}"))

  missing_paths <- Filter(Negate(file.exists), data_path)
  if (length(missing_paths)) {
    cli::cli_abort(c(
      "Specified data paths do not exist:",
      "x" = "{.val {missing_paths}}"
    ))
  }
}


#' Check contrast formatting and inform about delta-deltas
#'
#' @param contrasts A vector of contrasts strings in the form `A - B`
#'
#' @return None, provides errors and messages
#' @keywords internal
check_contrasts <- function(contrasts, print = TRUE) {
  end_dash <- vapply(contrasts, \(x) endsWith(trimws(x), "-"), FUN.VALUE = logical(1), USE.NAMES = FALSE)
  parts <- strsplit(contrasts, " - ", fixed = TRUE)
  empty_or_dashed <- vapply(parts, \(p) length(p) <= 1 || any(!nzchar(trimws(p))), FUN.VALUE = logical(1))
  # Each group name may contain only letters, digits and underscores,
  # with optional parentheses for delta-delta contrasts. Matches for just
  # alphanumerics from start to end of the string once split by " - "
  bad_parts <- vapply(
    parts,
    \(p) any(!grepl("^\\(?[A-Za-z0-9_]+\\)?$", trimws(p))),
    FUN.VALUE = logical(1),
    USE.NAMES = FALSE
  )

  bad_contrasts <- empty_or_dashed | end_dash | bad_parts
  if (any(bad_contrasts)) {
    cli::cli_abort(c(
      "Got badly formatted contrasts with a single group, an empty group, or invalid characters in group names:",
      "x" = "{.val {contrasts[bad_contrasts]}}",
      "x" = "Dashes may be present only between groups to compare and must be flanked by one space",
      "i" = "Contrasts must be in the form 'A - B'",
      "i" = "Replace all dashes in contrast group names to underscore '_', leaving dashes only to represent a contrast",
      "i" = "{.fun read_data} will replace these dashes and commas with underscores, depending on the {.field sample_parsing} regular expressions provided"
    ))
  }

  # FOR CHECKING IN MODELLING STEP
  if (!print) {
    return(invisible(NULL))
  }

  del_del <- unlist(Map(
    \(x) length(x) > 2,
    strsplit(contrasts, " - ", fixed = TRUE)
  ))

  # print delta-delta ask greek symbols with ascii code
  contrasts[del_del] <- paste(
    contrasts[del_del],
    cli::col_yellow("\u0394-\u0394")
  )
  cli::cli_ul(contrasts)
  cli::cat_line()
}

#' Check that input list elements not null
#'
#' @param values A named list of config fields
#' @param config_field The field name used in the error message
#'
#' @return None, provides errors if null
#' @keywords internal
check_values <- function(values, config_field) {
  missing <- vapply(values, is.null, FUN.VALUE = logical(1), USE.NAMES = TRUE)
  if (any(missing)) {
    cli::cli_abort(c(
      "{.field {config_field}} not specifed: {.val {names(values[missing])}}"
    ))
  }
}
