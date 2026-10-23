#' Read proteomics data
#'
#' @param filename File path to Spectronaut or Proteome Discover data
#' @param type The proteomics software used to produce the input data
#' @param is_batched Whether there are batches in the data
#' @param re_batch Regular expression used to extract batch identifier
#' @param re_condition Regular expression used to extract condition identifier
#' from proteome discover into a `Group` column. With Spectronaut, it uses the
#' `R.Condition` column.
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
  re_condition = NULL
) {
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
  input_data <- reader_fun(
    filename = filename,
    is_batched = is_batched,
    re_batch = re_batch,
    re_condition = re_condition
  )
}
