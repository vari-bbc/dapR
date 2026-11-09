#' Blank filter data by batch
#'
#' @details
#' For each peptide, a sample value must exceed the loudest process blank in
#' its own batch by at least `fc_threshold` fold; values that don't are set to
#' NA. The blanks are only used to decide what to drop -- surviving values keep
#' their original intensities, they are not blank-subtracted. Expects
#' `input_data` peptide intensities to be log2 transformed, which makes the
#' fold change a simple subtraction.
#'
#' @param input_data `data.table` from `read_data()` (or helpers `read_proteome_discover()`/`read_spectronaut()`)
#' @param re_blank Regular expression used to extract blank identifier
#' @param fc_threshold Fold change threshold comparted to blanks below which data are filtered out
#'
#' @returns inputData without the peptides that don't meet the threshold and
#' without the blanks used for filtering
#'
#' @importFrom collapse %=% .c dapply fselect fnunique
#'
#' @concept qc
#' @export
filter_blanks <- function(input_data, re_blank, fc_threshold = 5) {
  drop_table <- blanks <- n_samples <- n_peptides <- n_batches <- NULL

  # get list with values to drop and the blanks
  .c(drop_table, blanks) %=% get_blank_drop_table(input_data, re_blank, fc_threshold)
  if (is.null(drop_table)) {
    cli::cli_alert_info("No blanks were filtered. Returning input data")
    return(input_data)
  }
  .c(n_samples, n_peptides, n_batches) %=%
    dapply(
      fselect(drop_table, c("Sample", "EG.PrecursorId", "Batch")),
      fnunique
    )
  res <- drop_blank_filtered(input_data, drop_table, blanks)
  cli::cli_alert_info("Filtered {n_peptides} peptides across {n_samples} samples and {n_batches} batches")
  res
}

#' Identify data that falls under the provided threshold by batch across batches
#'
#' @inherit filter_blanks details
#'
#' @inheritParams filter_blanks
#'
#' @returns named list where `drop_table` is a data.table containing peptides
#' below the set threshold and `blanks` are the Sample names corresponding to
#' blank samples. This table does not contain any of the blanks or other
#' control sequences.
#'
#' @importFrom collapse fsubset funique
#' @importFrom data.table %like% %ilike% .SD
#'
#' @export
get_blank_drop_table <- function(input_data, re_blank, fc_threshold = 5) {
  Sample <- NULL

  cli::cli_progress_step("Identifying blank samples")
  blanks <- funique(fsubset(input_data, Sample %ilike% re_blank)[["Sample"]])
  cli::cli_progress_cleanup()

  if (length(blanks) == 0) {
    cli::cli_abort("No blanks were found in this dataset using the pattern: {.str {re_blank}}")
  }

  list(
    # split by Batch and blank filter on each batch data.table, referenced by .SD
    drop_table = input_data[, .get_batch_drop_table(.SD, blanks, log2(fc_threshold)), by = "Batch"],
    blanks = blanks
  )
}


#' Blank filter one batch
#'
#' @inheritParams filter_blanks fc_threshold
#' @param batch_data Data from a single batch
#' @param blanks Vector of blank samples
#'
#' @importFrom collapse fsubset fgroup_by fsummarize fmutate join
#'
#' @concept qc
#' @keywords internal
.get_batch_drop_table <- function(batch_data, blanks, fc_threshold) {
  Sample <- EG.TotalQuantity <- EG.PrecursorId <- max_blank <- NULL
  non_na_blanks <- fsubset(batch_data, Sample %in% blanks & !is.na(EG.TotalQuantity)) |>
    fgroup_by(EG.PrecursorId) |>
    fsummarize(max_blank = max(EG.TotalQuantity))
  fsubset(batch_data, Sample %notin% blanks) |>
    join(non_na_blanks, on = "EG.PrecursorId", verbose = 0) |>
    fmutate(diff = EG.TotalQuantity - max_blank) |>
    fsubset(diff < fc_threshold)
}

#' Drop data that fails to meet the blank fold change threshold as found by `get_blank_drop_table()`
#'
#' Performs a join on the table of value to be dropped and sets the value
#' column of the match to NA, returning only non-blank data
#'
#' @inheritParams filter_blanks input_data
#' @param blanks Vector of blank samples
#' @param drop_table `data.table` of data points that don't meet the blank fold threshold from `get_blank_drop_table()`
#'
#' @returns filtered `input_data` where values in `drop_table` are set to NA and
#' blank samples removed
#'
#' @importFrom collapse fsubset
#' @importFrom data.table copy :=
#'
#' @export
drop_blank_filtered <- function(input_data, drop_table, blanks) {
  EG.TotalQuantity <- Sample <- NULL
  copy(input_data)[drop_table, on = c("Sample", "EG.PrecursorId", "Batch"), EG.TotalQuantity := NA] |>
    fsubset(Sample %notin% blanks)
}
