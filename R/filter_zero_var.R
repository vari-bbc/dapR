#' Identify and filter `EList` object for zero variance peptides
#'
#' Zero variance peptides include peptides with missing values across all
#' samples as well as those with zero variance in their intensities. Use
#' `get_zero_var_rows()` to identify such rows before filtering. NAs are
#' removed during row variance calculations and any NAs among the zero variance
#' row indices are treated as zero variance and dropped.
#'
#' @param elist EList object, usually post imputation with `limpa::dpcQuant()`
#' @param zero_var_rows Rows with zero variance. Can be specified if
#' `get_zero_var_rows()` was already run.
#'
#' @return EList with zero variance peptides removed
#' @export
filter_zero_var <- function(elist, zero_var_rows = NULL) {
  is_imputed <- all(c("dpc", "prior.mean", "prior.sd", "prior.logFC") %in% names(elist))
  if (is_imputed) {
    cli::cli_alert_info(c(
      "EList appears to be imputed with {.fun limpa::dpcQuant} so zero variance filtering may have no effect",
      "Zero variance filtering should be run after blank filtering"
    ))
  }

  zero_var_rows <- zero_var_rows %||% get_zero_var_rows(elist)
  if (anyNA(zero_var_rows)) {
    cli::cli_abort(c(
      "The provided zero variance row indices contain NAs and won't correctly filter the EList.",
      "i" = "Use `get_zero_var_rows()` to get the right zero variance indices."
    ))
  }
  elist[!zero_var_rows, ]
}

#' @rdname filter_zero_var
#'
#' @return Vector of row numbers with zero variance
#' @export
get_zero_var_rows <- function(elist) {
  zv_idx <- matrixStats::rowVars(elist$E, na.rm = TRUE) <= .Machine$double.eps
  # NA indices must be TRUE or their matrix rownames and $targets peptides/proteins become NA
  zv_idx[is.na(zv_idx)] <- TRUE
  cli::cli_alert_info("Identified {sum(zv_idx)} peptides with zero variance")
  zv_idx
}
