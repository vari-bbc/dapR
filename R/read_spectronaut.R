#' Read data from Spectronaut
#'
#' @param filename File path to Spectronaut CSV file
#' @param is_batched Whether there are batches in the data
#' @param re_condition Regex to extract the Condition label
#'
#' @importFrom data.table fread setcolorder
#' @importFrom collapse fmutate fselect
#'
#' @returns tidy `data.table` with
#' - "R.FileName": filename of the raw data used to uniquely identify a sample,
#' - "EG.PrecursorId": Precursor name,
#' - "PG.ProteinAccessions": Protein Accessions,
#' - "EG.Qvalue": Q value of the elution group,
#' - "EG.IsImputed": Whether the elution group data point is imputed,
#' - "Sample": Same as the FileName
#' - "Batch": Batch as
#'
#' @concept import
#' @export
read_spectronaut <- function(filename, is_batched, re_condition) {
  Sample <- EG.TotalQuantity <- R.FileName <- R.Condition <- NULL
  raw <- fread(filename, showProgress = TRUE) |>
    setnames(c("EG.TotalQuantity (Settings)"), c("EG.TotalQuantity")) |>
    fsubset(!is.na(`EG.TotalQuantity`))
  raw <- fmutate(
    raw,
    "Sample" = R.FileName,
    "Group" = stringi::stri_replace_all_fixed(R.Condition, "-", "_")
  )

  fselect(
    raw,
    c(
      "Sample",
      "Group",
      "EG.PrecursorId",
      "PG.ProteinAccessions",
      "PG.Genes",
      "EG.IsImputed",
      "EG.Qvalue",
      "EG.TotalQuantity"
    )
  )
}

pivot_elist_longer <- function(elist) {
  abundance <- as.data.table(elist$E, keep.rownames = "EG.PrecursorId") |>
    pivot(
      how = "longer",
      ids = "EG.PrecursorId",
      names = list(variable = "Sample", value = "EG.TotalQuantity")
    )
  proteins <- as.data.table(elist$genes, keep.rownames = "EG.PrecursorId")
  joined <- join(abundance, proteins, on = "EG.PrecursorId", verbose = 0)
  res <- join(
    joined,
    as.data.table(elist$targets, keep.rownames = "Sample"),
    on = "Sample",
    verbose = 0
  ) |>
    setnames(c("R.Condition"), c("Group"))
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
}
