#' Read data from Proteome Discover
#'
#' @param filename File path to Proteome Discover `.xlsx` file
#' @param is_batched Whether there are batches in the data
#' @param re_batch,re_condition Regex to extract the Batch and Condition labels
#'
#' @importFrom data.table setcolorder setDT setnames
#' @importFrom collapse fmutate fselect
#'
#' @returns tidy `data.table` with
#' - "R.FileName",
#' - "EG.PrecursorId",
#' - "PG.ProteinAccessions",
#' - "EG.Qvalue",
#' - "EG.IsImputed",
#' - "EG.TotalQuantity (Settings)",
#' - "Sample"
#' - "Batch"
#'
#' @export
#' @concept import
read_proteome_discover <- function(filename, is_batched, re_batch, re_condition) {
  Sample <- EG.TotalQuantity <- R.FileName <- NULL
  raw <- setDT(readxl::read_excel(filename)) |>
    setnames(
      c("Annotated Sequence", "Protein Accessions", "q-Value"),
      c("EG.PrecursorId", "PG.ProteinAccessions", "EG.Qvalue")
    )

  tidy <- .pivot_pd_longer(raw) |>
    fmutate(
      "EG.IsImputed" = FALSE,
      "Sample" = R.FileName,
      "Batch" = ifelse(
        is_batched,
        stringi::stri_extract_first_regex(Sample, re_batch),
        NA
      ),
      "Group" = stringi::stri_replace_all_regex(
        stringi::stri_extract_first_regex(Sample, re_condition),
        "[^A-Za-z1-9]+",
        "_"
      ),
      "EG.TotalQuantity" = log2(EG.TotalQuantity)
    )

  fselect(
    tidy,
    c(
      "Sample",
      "Group",
      "Batch",
      "EG.PrecursorId",
      "PG.ProteinAccessions",
      "EG.IsImputed",
      "EG.Qvalue",
      "EG.TotalQuantity"
    )
  )
}

#' Pivot Proteome Discover data to long form
#' @importFrom collapse get_vars pivot
#' @keywords internal
.pivot_pd_longer <- function(DT) {
  pivot(
    DT,
    how = "longer",
    ids = c("EG.PrecursorId", "PG.ProteinAccessions", "EG.Qvalue"),
    values = get_vars(DT, "Abundance.*", regex = TRUE, return = "names"),
    names = list(variable = "R.FileName", value = "EG.TotalQuantity")
  )
}
