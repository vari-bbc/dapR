#' @rdname read_data
#'
#' @importFrom data.table setcolorder setnames
#'
#' @returns `read_spectronaut()`: tidy `data.table` with
#' - "Sample": filename of the raw data used to uniquely identify a sample (from `R.FileName`)
#' - "Group": The `R.Condition` column
#' - "EG.PrecursorId"
#' - "PG.Genes"
#' - "PG.ProteinAccessions": Protein Accessions,
#' - "EG.TotalQuantity": intensities
#'
#' @concept import
#' @export
read_spectronaut <- function(filename, re_condition = NULL) {
  raw_data <- limpa::readSpectronaut(
    filename,
    feature.column = "EG.PrecursorId",
    log = TRUE
  )

  # convert EList to tidy
  mat <- as.data.table(raw_data$E, keep.rownames = "EG.PrecursorId") |>
    pivot(
      how = "longer",
      ids = "EG.PrecursorId",
      names = list(variable = "Sample", value = "EG.TotalQuantity")
    )
  genes <- as.data.table(raw_data$genes, keep.rownames = "EG.PrecursorId")
  groups <- as.data.table(raw_data$targets, keep.rownames = "Sample")
  res <- join(mat, genes, on = "EG.PrecursorId", verbose = 0) |> join(groups, on = "Sample", verbose = 0)

  setnames(res, "R.Condition", "Group")

  if (!is.null(re_condition)) {
    res$Group <- stringi::stri_extract_first_regex(res$Group, re_condition)
    if (anyNA(res$Group)) {
      cli::cli_abort(c(
        "Found NAs when extracting {.val {re_condition}} from the {.val R.Condition} column.",
        "i" = "{.field re_condition} may not be correctly specifiying all available groups.",
        "i" = "{.field re_condition} is not necessary unless you want additional string extraction on the {.val R.condition} column."
      ))
    }
  }

  setcolorder(
    res,
    c(
      "Sample",
      "Group",
      "EG.PrecursorId",
      "PG.ProteinAccessions",
      "PG.Genes",
      "EG.TotalQuantity"
    )
  )
  res
}
