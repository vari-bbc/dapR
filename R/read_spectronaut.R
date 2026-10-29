#' Read data from Spectronaut
#'
#' @param filename File path to Proteome Discover `.xlsx` file
#' @param is_batched Whether there are batches in the data
#' @param re_batch,re_condition Regex to extract the Batch and Condition labels
#'
#' @importFrom data.table fread setcolorder
#' @importFrom collapse get_vars
#'
#' @returns tidy `data.table` with
#' - "R.FileName": filename of the raw data used to uniquely identify a sample,
#' - "EG.PrecursorId": Precursor name,
#' - "PG.ProteinAccessions": Protein Accessions,
#' - "EG.Qvalue": Q value of the elution group,
#' - "EG.IsImputed": Whether the elution group data point is imputed,
#' - "EG.TotalQuantity (Settings)": Total detected peptide quantity in elution group,
#' - "Sample": Same as the FileName
#' - "Batch": Batch as
#'
#' @concept import
#' @export
read_spectronaut <- function(filename, is_batched, re_batch, re_condition) {
  Sample <- EG.TotalQuantity <- NULL
  raw <- fread(filename, showProgress = TRUE) |>
    setnames(
      c("EG.TotalQuantity (Settings)"),
      c("EG.TotalQuantity")
    ) |>
    fsubset(!is.na(`EG.TotalQuantity`))
  raw <- fmutate(
    raw,
    "Sample" = R.FileName,
    "Group" = stringi::stri_replace_all_fixed(R.Condition, "-", "_"),
    "Batch" = ifelse(
      is_batched,
      stringi::stri_extract_first_regex(Sample, re_batch),
      NA
    ),
    "EG.TotalQuantity" <- log2(EG.TotalQuantity)
  )
  select_cols <- c(
    "R.FileName",
    "Sample",
    "Group",
    "Batch",
    "EG.PrecursorId",
    "PG.ProteinAccessions",
    "PG.Genes",
    "EG.IsImputed",
    "EG.Qvalue",
    "EG.TotalQuantity"
  )
  tidy <- get_vars(raw, select_cols)
  setcolorder(tidy, select_cols)
  tidy
}
