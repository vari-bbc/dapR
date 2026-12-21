#' Identify and filter `EList` object for zero variance and sparse peptides
#'
#' Zero variance peptides include peptides with missing values across all
#' samples as well as those with zero variance in their intensities. Use
#' `get_zero_var_rows()` to identify such rows before filtering. NAs are
#' removed during row variance calculations and any NAs among the zero variance
#' row indices are treated as zero variance and dropped. Sparse peptides have
#' fewer non-missing intensities than the smallest number of samples in any
#' Group: with 10 total samples split into 4 and 6 samples across two groups, a
#' peptide must have at least 4 intensities to be preserved. Sparse rows
#' usually include the zero variance rows unless non-sparse peptides have
#' identical intensities. Identify these with` get_sparse_rows()`. Both
#' `get_sparse_rows()` and `get_zero_var_rows()` return a named boolean vector
#' where `TRUE` indicates sparsity or zero-variance.
#'
#' @details
#' See \url{https://support.bioconductor.org/p/9164089/} for discussion on
#' inclusion of peptides/proteins with missing values during DPC fitting.
#'
#' @param elist EList object
#' @param zero_var_rows,sparse_rows Rows with zero variance or sparse peptide
#' intensities. Can be specified if `get_zero_var_rows()` or
#' `get_sparse_rows()` were already run.
#'
#' @return `filter_zv_sparse`: EList object without the sparse and zero variance peptides
#' @export
filter_zv_sparse <- function(elist, zero_var_rows = NULL, sparse_rows = NULL) {
  check_if_imputed(elist)
  sp_idx <- sparse_rows %||% get_sparse_rows(elist)
  validate_row_indices(elist, sp_idx, "sparse")
  zv_idx <- zero_var_rows %||% get_zero_var_rows(elist)
  validate_row_indices(elist, zv_idx, "zero variance")
  elist[!(sp_idx | zv_idx), ]
}

#' @rdname filter_zv_sparse
#'
#' @return `get_zero_var_rows`: Boolean vector with `TRUE` indicating zero variance rows
#' @export
get_zero_var_rows <- function(elist) {
  zv_idx <- matrixStats::rowVars(elist$E, na.rm = TRUE) <= .Machine$double.eps
  # NA indices must be TRUE or their matrix rownames and $targets peptides/proteins become NA
  zv_idx[is.na(zv_idx)] <- TRUE
  cli::cli_alert_info("Identified {sum(zv_idx)} peptides with zero variance")
  zv_idx
}

#' @rdname filter_zv_sparse
#'
#' @return `filter_zero_var`: EList with zero variance peptides removed
#' @export
filter_zero_var <- function(elist, zero_var_rows = NULL) {
  check_if_imputed(elist)
  zero_var_rows <- zero_var_rows %||% get_zero_var_rows(elist)
  validate_row_indices(elist, zero_var_rows, "zero variance")
  elist[!zero_var_rows, ]
}

#' @rdname filter_zv_sparse
#' @returns `get_sparse_rows`: Boolean vector with `TRUE` indicating sparse rows
#'
#' @importFrom collapse fmin fndistinct
#' @importFrom data.table as.data.table
#'
#' @export
get_sparse_rows <- function(elist) {
  targets <- as.data.table(elist$targets, keep.rownames = "Sample")
  min_samples_per_group <- fmin(fndistinct(targets$Sample, as.character(targets$Group)))
  sp_idx <- ncol(elist) - matrixStats::rowCounts(elist$E, value = NA) < min_samples_per_group
  cli::cli_alert_info(
    "Identified {sum(sp_idx)} sparse peptides with fewer than {.val {min_samples_per_group}} non-missing intensities"
  )
  sp_idx
}

#' @rdname filter_zv_sparse
#' @returns `filter_sparse`: Elist with sparse peptides removed
#' @export
filter_sparse <- function(elist, sparse_rows = NULL) {
  check_if_imputed(elist)
  sparse_rows <- sparse_rows %||% get_sparse_rows(elist)
  validate_row_indices(elist, sparse_rows, "sparse")
  elist[!sparse_rows, ]
}

# Warns (does not error) if the EList looks like it has already been imputed
# with limpa::dpcQuant(), in which case these filters may have no effect.
check_if_imputed <- function(elist) {
  is_imputed <- all(c("dpc", "prior.mean", "prior.sd", "prior.logFC") %in% names(elist))
  if (is_imputed) {
    cli::cli_alert_info(c(
      "EList appears to be imputed with {.fun limpa::dpcQuant} so zero variance and sparsity filtering may have no effect",
      "These filters should be run after blank filtering"
    ))
  }
}

# Validates user-supplied row-index vectors before filtering: the vector must
# be logical, its length must match nrow(elist$E), and it must contain no NAs,
# since any of these would silently produce a wrongly filtered EList. `kind`
# selects the error hint.
validate_row_indices <- function(elist, row_idx, kind = c("sparse", "zero variance")) {
  kind <- match.arg(kind)
  getter <- c(sparse = "get_sparse_rows", "zero variance" = "get_zero_var_rows")[[kind]]
  n <- nrow(elist$E)
  suggest <- "Use {.fun {getter}} to get the right {kind} indices."

  if (!is.logical(row_idx)) {
    cli::cli_abort(c(
      "The provided {kind} row indices must be a logical vector, not {.type {row_idx}}.",
      "i" = suggest
    ))
  }

  if (length(row_idx) != n) {
    cli::cli_abort(c(
      "The provided {kind} row indices have length {.val {length(row_idx)}} but the EList has {.val {n}} rows.",
      "i" = suggest
    ))
  }
  if (anyNA(row_idx)) {
    cli::cli_abort(c(
      "The provided {kind} row indices contain NAs and will not correctly filter the EList.",
      "i" = suggest
    ))
  }
}
