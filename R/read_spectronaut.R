#' Read data from Spectronaut
#'
#' Reads data using `limpa::readSpectronaut` and then tidies the resulting
#' `EList` object for QC and filtering
#'
#' @param filename File path to Spectronaut CSV file
#' @param re_condition Regex to extract the Condition label. If specified, this
#' runs on top of what `limpa::readSpectronaut()` populates using the
#' `R.Condition` column.
#'
#' @importFrom data.table setcolorder setnames
#'
#' @returns tidy `data.table` with
#' - "Sample": filename of the raw data used to uniquely identify a sample (from `R.FileName`)
#' - "Group": The `R.Condition` column
#' - "EG.PrecursorId"
#' - "PG.ProteinAccessions"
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
