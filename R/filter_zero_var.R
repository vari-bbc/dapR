#' Filter elist object for zero variance peptides
#'
#' @param elist EList object, usually post imputation with `limpa::dpcQuant()`
#'
#' @return
#' @export
filter_zero_var <- function(elist) {
  is_imputed <- all(c("dpc", "prior.mean", "prior.sd", "prior.logFC") %in% names(elist))
  if (!is_imputed) {
    cli::cli_alert_info("EList does not appear to be imputed with `limpa::dpcQuant")
    cli::cli_alert_info("Ignoring NA's in the EList when computing row variance")
  }
  keep <- matrixStats::rowVars(elist$E, na.rm = !is_imputed) > 0
  elist[keep, ]
}
