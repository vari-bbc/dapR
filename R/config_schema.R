#' Config field specification
#'
#' One record for each field. `required` is `TRUE` or `FALSE`. Requirement can
#' be conditional on another field specied by a `dep` `list` where the `key`
#' field is the other field and the `value` is the value the other field would
#' have to equal for the requirement condition to be met. E.g.:
#' `sample_parsing.re_condition` is required if `project.processor` ==
#' "Proteome Discoverer"`. `type` specifies the type that the input field must
#' be to be considered valid. The `err` element is an error message used for
#' required fields if they're not provided.
#'
#' @keywords internal
#' @export
CONFIG_SCHEMA <- list(
  list(field = "project.name", required = TRUE, type = "character", err = "Project name is necesary"),
  list(field = "project.processor", required = TRUE, type = "character", err = "Data processor not specified"),
  list(field = "project.seed", required = FALSE, type = "integer"),
  list(field = "paths.data.raw_file", required = TRUE, type = "character", err = "Must specify raw data file path"),
  list(
    field = "experiment.batched",
    required = TRUE,
    type = "logical",
    err = "Must specify whether experiment is batched"
  ),
  list(
    field = "experiment.paired",
    required = TRUE,
    type = "logical",
    err = "Must specify whether experiment is paired"
  ),
  list(field = "sample_parsing.re_sample_id", required = FALSE, type = "character"),
  list(
    field = "sample_parsing.re_blank",
    required = TRUE,
    type = "character",
    err = "Must specify a blank parsing regex"
  ),
  list(
    field = "sample_parsing.re_condition",
    required = TRUE,
    dep = list(
      key = 'project.processor',
      value = "Proteome Discoverer"
    ),
    type = "character",
    err = "{.field project.processor} == {.val Proteome Discoverer} which requires condition parsing regex"
  ),
  list(
    field = "sample_parsing.re_batch",
    required = TRUE,
    dep = list(key = "experiment.batched", value = TRUE),
    type = "character",
    err = "Batched experiments must have a batch parsing regex"
  ),
  list(
    field = "sample_parsing.re_pair",
    required = TRUE,
    dep = list(key = 'experiment.paired', value = TRUE),
    type = "character",
    err = "Paired experiments must have a pair parsing regex"
  ),
  list(field = "sample_parsing.excluded_samples", required = FALSE, type = "character"),
  list(
    field = "analysis.protein_level",
    required = TRUE,
    type = "logical",
    err = "Must specify whether analysis is at protein level"
  ),
  list(field = "analysis.contrasts", required = TRUE, type = "character", err = "Must specify non-empty contrasts"),
  list(field = "analysis.custom_plotting_order", required = FALSE, type = "character"),
  list(
    field = "analysis.blank_fold_change_threshold",
    required = TRUE,
    type = "numeric",
    err = "Must specify a blank fold change threshold for blank filtering"
  ),
  list(
    field = "analysis.treat_fold_change_threshold",
    required = TRUE,
    type = "numeric",
    err = "Must specify a treat fold change threshold for computing 2nd-generation p-values"
  ),
  list(
    field = "analysis.annotate_genes",
    required = TRUE,
    type = "logical",
    err = "Must specify whether to annotate genes"
  ),
  list(
    field = "analysis.organism_annotation_package",
    required = TRUE,
    dep = list(key = 'analysis.annotate_genes', value = TRUE),
    type = "character",
    err = "Must specify an annotation package when {.field annotate_genes} is TRUE"
  ),
  list(
    field = "analysis.organism_keytype",
    required = TRUE,
    type = "character",
    err = "Must specify organism keytype for database lookup"
  )
)
