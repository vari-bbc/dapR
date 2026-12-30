#' Identify and filter intensities below blank levels
#'
#' For each peptide, a sample value must exceed the loudest process blank in
#' its own batch by at least `fc_threshold` fold; values that don't are set to
#' NA. The blanks are only used to decide what to drop - surviving values keep
#' their original intensities, they are not blank-subtracted. Expects
#' `input_data` peptide intensities to be log2 transformed, which makes the
#' fold change a simple subtraction. `filter_blanks()` identifies the data to
#' remove using `get_batch_drop_table()`. `drop_blank_filtered()` drops that
#' data by joining `input_data` on `drop_table`, setting the value column of
#' the match to NA and returning only non-blank samples.
#'
#' @details
#' The subtraction between the sample intensity and max blank has a tolerance
#' equal to `sqrt(.Machine$double.eps)` as in `all.equal()` to ensure
#' comparison accuracy, allowing a difference to fall below the threshold up to
#' a tolerance. Without it an effectively equal difference between sample and
#' blank may be flagged as failing to meet the blank threshold:
#'
#' ```{r}
#' val <- 15 + log2(3)
#' max_blank <- 15
#' fc_threshold <- log2(3)
#' diff <- val - max_blank
#' diff < fc_threshold # should be FALSE but is not
#' diff - fc_threshold # because the difference is a small value under standard tolerance
#' (tolerance <- sqrt(.Machine$double.eps))
#' diff < (fc_threshold - tolerance)
#' ```
#'
#' @param input_data `data.table` from `read_data()` (or helpers
#' `read_proteome_discover()`/`read_spectronaut()`)
#' @param re_blank Regular expression used to extract blank identifier
#' @param fc_threshold Fold change threshold comparted to blanks below which
#' data are filtered out
#'
#' @returns `filter_blanks()`: inputData without the peptides that don't meet
#' the threshold and without the blanks used for filtering
#'
#' @importFrom collapse %=% .c fselect fnunique
#'
#' @concept qc
#' @export
filter_blanks <- function(input_data, re_blank, fc_threshold = 3) {
  drop_table <- blanks <- NULL
  is_batched <- "Batch" %in% colnames(input_data)

  # get list with values to drop and the blanks
  .c(drop_table, blanks) %=% get_blank_drop_table(input_data, re_blank, fc_threshold, .solo = FALSE)
  if (nrow(drop_table) == 0) {
    cli::cli_alert_info("No blanks were filtered. Returning input data")
    return(input_data)
  }
  res <- drop_blank_filtered(input_data, drop_table, blanks, is_batched)
  .count_blanks(drop_table, is_batched, .solo = FALSE)
  res
}

# Informs user about the number of peptides, samples and batches that contain
# data below the blank fold-change threshold
#' @importFrom collapse dapply fselect fnunique
.count_blanks <- function(drop_table, is_batched, .solo) {
  count_cols <- c("Sample", "EG.PrecursorId", if (is_batched) "Batch" else NULL)
  counts <- dapply(fselect(drop_table, count_cols), fnunique)

  verb <- ifelse(.solo, "Identified", "Filtered")
  batch_msg <- ifelse(
    is_batched,
    glue::glue("and {counts['Batch']} batches"),
    "and the full dataset as no batches were found"
  )
  msg <- "{verb} {counts['EG.PrecursorId']} peptide{?s} across {counts['Sample']} samples {batch_msg}"
  cli::cli_alert_info(msg)
}

#' @rdname filter_blanks
#'
#' @param .solo Whether `get_blank_drop_table()` was called directly (`TRUE`)
#' or through `filter_blanks()` (`FALSE`). Internally used for formatting alerts.
#'
#' @returns `get_blank_drop_table()`: named list where `drop_table` is a
#' data.table containing peptides below the set threshold and `blanks` are the
#' Sample names corresponding to blank samples. The `blanks` are provided
#' because `drop_table` does not contain any of the blanks or other control
#' sequences that need to be dropped so it can be used to examine the non-blank
#' data that gets removed.
#'
#' @importFrom collapse dapply fsubset fselect fnunique funique
#' @importFrom data.table %like% %ilike% .SD
#'
#' @export
get_blank_drop_table <- function(input_data, re_blank, fc_threshold = 3, .solo = TRUE) {
  Sample <- NULL
  is_batched <- "Batch" %in% colnames(input_data)

  cli::cli_progress_step("Identifying blank samples", msg_done = "Identified blank samples")
  blanks <- funique(fsubset(input_data, Sample %ilike% re_blank)[["Sample"]])
  cli::cli_progress_cleanup()

  if (length(blanks) == 0) {
    cli::cli_abort("No blanks were found in this dataset using the pattern: {.str {re_blank}}")
  }

  if (is_batched) {
    drop_table <- input_data[, .get_batch_drop_table(.SD, blanks, log2(fc_threshold)), by = "Batch"]
  } else {
    drop_table <- input_data[, .get_batch_drop_table(.SD, blanks, log2(fc_threshold))]
  }

  if (nrow(drop_table) == 0) {
    cli::cli_alert_info("No intensities found below a fold-change threshold of {fc_threshold}.")
  } else if (.solo) {
    .count_blanks(drop_table, is_batched, .solo = TRUE)
  }
  list(
    drop_table = drop_table,
    blanks = blanks
  )
}


#' Blank filter one batch
#'
#' @inheritParams filter_blanks fc_threshold
#' @param batch_data Data from a single batch
#' @param blanks Vector of blank samples
#'
#' @importFrom collapse fsubset fgroup_by fsummarize fmax fmutate join
#'
#' @concept qc
#' @keywords internal
.get_batch_drop_table <- function(batch_data, blanks, fc_threshold) {
  Sample <- EG.TotalQuantity <- EG.PrecursorId <- max_blank <- NULL
  tolerance <- sqrt(.Machine$double.eps)
  non_na_blanks <- fsubset(batch_data, Sample %in% blanks & !is.na(EG.TotalQuantity)) |>
    fgroup_by(EG.PrecursorId) |>
    fsummarize(max_blank = fmax(EG.TotalQuantity))
  fsubset(batch_data, Sample %notin% blanks) |>
    join(non_na_blanks, on = "EG.PrecursorId", verbose = 0) |>
    fmutate(diff = EG.TotalQuantity - max_blank) |>
    fsubset(diff < (fc_threshold - tolerance))
}

#' @rdname filter_blanks
#'
#' @param blanks Vector of blank samples
#' @param drop_table `data.table` of data points that don't meet the blank fold
#' threshold from `get_blank_drop_table()`
#' @param is_batched Whether the data contains batches
#'
#' @returns `drop_blank_filtered()`: filtered `input_data` where values in
#' `drop_table` are set to NA and blank samples removed
#'
#' @importFrom collapse fsubset
#' @importFrom data.table copy :=
#'
#' @export
drop_blank_filtered <- function(input_data, drop_table, blanks, is_batched) {
  EG.TotalQuantity <- Sample <- NULL
  drop_cols <- c("Sample", "EG.PrecursorId", if (is_batched) "Batch" else NULL)

  copy(input_data)[drop_table, on = drop_cols, EG.TotalQuantity := NA] |>
    fsubset(Sample %notin% blanks)
}
