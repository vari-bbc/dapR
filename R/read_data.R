#' Import proteomics data
#'
#' Handles import from Spectronaut and Proteome Discover. Dispatches the
#' required reader function to read data and adds batch identifiers if present.
#' Can also format the condition and sample names and set the levels of the
#' `Group` column that get carried into the downsteram analysis and
#' visualization. Identifies dashes in the Group or Condition names and
#' replaces with underscores.
#'
#' @param filename File path to Spectronaut or Proteome Discover data
#' @param type The proteomics software used to produce the input data
#' `"Spectronaut"` or `"Proteome Discover"`
#' @param is_batched Whether there are batches in the data
#' @param re_batch Regular expression used to extract batch identifier
#' @param re_condition Regular expression used to extract condition identifier
#' from proteome discover into a `Group` column. With Spectronaut, it formats
#' the `R.Condition` column.
#' @param re_sample_id Regular expression used to extract Sample IDs to replace
#' the default `Sample` values
#' @param group_order Levels to set the `Group` column for downstream plotting
#' @param exclude Samples to exclude from the dataset
#'
#' @importFrom collapse funique get_vars
#' @importFrom data.table setcolorder
#'
#' @concept import
#' @export
read_data <- function(
  filename,
  type = c("Spectronaut", "Proteome Discoverer"),
  is_batched = NULL,
  re_batch = NULL,
  re_condition = NULL,
  re_sample_id = NULL,
  group_order = NULL,
  exclude = NULL
) {
  type <- tolower(match.arg(type))

  stopifnot(
    "Please specify whether data contains batches with `is_batched`" = !is.null(is_batched) & is.logical(is_batched)
  )
  if (is_batched && is.null(re_batch)) {
    cli::cli_abort("Please specify batch regex with `re_batch`")
  }

  res <- switch(
    type,
    "spectronaut" = read_spectronaut(filename, re_condition),
    "proteome discoverer" = {
      stopifnot(
        "Please specify condition or group regex with `re_condition`" = !is.null(re_condition)
      )
      read_proteome_discover(filename, re_condition)
    }
  )

  # EXCLUSIONS
  if (!is.null(exclude)) {
    res <- fsubset(res, Sample %notin% exclude)
  }

  # CLEAN UP '-' with '_'
  unique_groups <- funique(res[["Group"]])
  dashed <- grepl("-", unique_groups, fixed = TRUE)
  if (any(dashed)) {
    cli::cli_alert_danger(c("Found '-' in Group names: {.val {unique_groups[dashed]}}"))
    get_vars(res, "Group") <- gsub("-", "_", res[["Group"]], fixed = TRUE)
    unique_groups <- funique(res[["Group"]])
    cli::cli_alert_info("Replaced {.val -} characters with {.val _}")
  }

  # BATCHES
  if (is_batched) {
    res$Batch <- stringi::stri_extract_first_regex(res$Sample, re_batch)
    if (all(is.na(res$Batch))) {
      cli::cli_warn("The {.val Batch} column is all NA: the batch regex may have failed")
    }
    setcolorder(res, "Batch", after = "Group")
  } else {
    cli::cli_alert_info("`is_batched` is set to FALSE: batch column will not be populated")
  }

  # ORDER GROUP FACTOR
  if (!is.null(group_order)) {
    group_presence <- unique_groups %in% group_order
    if (!all(group_presence)) {
      cli::cli_alert_danger("Groups in dataset not in `group_order`:")
      cli::cli_ul(unique_groups[!group_presence])
      cli::cli_abort("`group_order` does not contain all groups in dataset")
    }
    res$Group <- factor(res$Group, levels = group_order)
  }

  # PROCESS SAMPLE ID
  if (!is.null(re_sample_id)) {
    res$SampleID <- stringi::stri_extract_first_regex(res$Sample, re_sample_id)
  }
  res
}
