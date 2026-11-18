#' Read proteomics data
#'
#' @param filename File path to Spectronaut or Proteome Discover data
#' @param type The proteomics software used to produce the input data
#' @param is_batched Whether there are batches in the data
#' @param re_batch Regular expression used to extract batch identifier
#' @param re_condition Regular expression used to extract condition identifier
#' from proteome discover into a `Group` column. With Spectronaut, it uses the
#' `R.Condition` column.
#' @param group_order Levels to set the `Group` column for downstream plotting
#'
#' @importFrom collapse funique
#'
#' @concept import
#' @export
read_data <- function(
  filename,
  type = c(
    "spectronaut",
    "pd",
    "proteome discover"
  ),
  is_batched = NULL,
  re_batch = NULL,
  re_condition = NULL,
  group_order = NULL
) {
  Sample <- EG.TotalQuantity <- NULL
  type <- tolower(match.arg(type))

  stopifnot(
    "Please specify whether data contains batches with `is_batched`" = !is.null(is_batched) & is.logical(is_batched)
  )
  stopifnot("Please specify batch regex with `re_batch`" = !is.null(re_batch))
  stopifnot("Please specify condition or group regex with `re_condition`" = !is.null(re_condition))

  reader_fun <- switch(
    type,
    "spectronaut" = read_spectronaut,
    "pd" = read_proteome_discover,
    "proteome discover" = read_proteome_discover
  )
  res <- reader_fun(
    filename = filename,
    is_batched = is_batched,
    re_condition = re_condition
  )

  if (is_batched) {
    res <- fmutate(
      res,
      "Batch" = stringi::stri_extract_first_regex(Sample, re_batch)
    )
  } else {
    cli::cli_alert_info("`is_batched` is set to FALSE: batch column will not be populated")
  }
  settransform(res, "EG.TotalQuantity" = log2(EG.TotalQuantity))

  setcolorder(res, "Batch", after = "Group")

  if (!is.null(group_order)) {
    unique_groups <- funique(res$Group)
    group_presence <- unique_groups %in% group_order
    if (!all(group_presence)) {
      cli::cli_alert_danger("Groups in dataset not in `group_order`:")
      cli::cli_ul(unique_groups[!group_presence])
      stop("`group_order` does not contain all groups in dataset")
    }
    res$Group <- factor(res$Group, levels = group_order)
  }
  res
}
