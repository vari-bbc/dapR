#' Filter elist object for zero variance peptides
#'
#' @param elist EList object, usually post imputation with `limpa::dpcQuant()`
#' @param zero_var_rows Rows with zero variance. Can be specified if
#' `get_zero_var_rows()` was already run.
#'
#' @return EList with zero variance peptides removed
#' @export
filter_zero_var <- function(elist, zero_var_rows = NULL) {
  is_imputed <- all(c("dpc", "prior.mean", "prior.sd", "prior.logFC") %in% names(elist))
  if (!is_imputed) {
    cli::cli_alert_info("EList does not appear to be imputed with `limpa::dpcQuant")
    cli::cli_alert_info("Ignoring NA's in the EList when computing row variance")
  }
  zero_var_rows <- zero_var_rows %||% get_zero_var_rows(elist, !is_imputed)
  elist[!zero_var_rows, ]
}

#' Identify rows with zero variance
#'
#' @param elist EList object
#' @param na.rm Whether to drop NAs when computing variance.
#'
#' @return Vector of row numbers with zero variance
#' @export
get_zero_var_rows <- function(elist, na.rm = TRUE) {
  matrixStats::rowVars(elist$E, na.rm = na.rm) == 0
}
