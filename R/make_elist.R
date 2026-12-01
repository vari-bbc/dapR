#' Create an EList object from tidy proteomics data
#'
#' @param input_data `data.table` from `read_data()` (or helpers `read_proteome_discover()`/`read_spectronaut()`)
#'
#' @importFrom collapse funique get_vars pivot settransform
#' @importFrom data.table setDF
#' @importFrom methods new
#' @importClassesFrom limma EList
#'
#' @concept import
#' @export
make_elist <- function(input_data) {
  mat_long <- get_vars(
    input_data,
    c("Sample", "EG.PrecursorId", "EG.TotalQuantity")
  ) |>
    funique()

  mat <- pivot(
    mat_long,
    how = "wider",
    ids = "EG.PrecursorId",
    names = "Sample"
  ) |>
    as.matrix(rownames = "EG.PrecursorId")

  genes_cols <- c("EG.PrecursorId", "PG.ProteinAccessions")
  if ("PG.Genes" %in% colnames(input_data)) {
    genes_cols <- c(genes_cols, "PG.Genes")
  }
  genes <- get_vars(input_data, genes_cols) |> funique()
  setDF(genes, rownames = as.character(genes$EG.PrecursorId))
  genes[["EG.PrecursorId"]] <- NULL
  stopifnot(
    "The rownames of EList$E don't match with those of EList$genes. This is a bug that needs fixing." = identical(
      rownames(mat),
      rownames(genes)
    )
  )

  extra_cols <- c("Batch", "SampleID")
  extra_present <- extra_cols %in% colnames(input_data)
  target_cols <- c(c("Sample", "Group"), extra_cols[extra_present])
  targets <- get_vars(input_data, target_cols) |> funique()
  setDF(targets, rownames = as.character(targets$Sample))
  targets[["Sample"]] <- NULL
  new("EList", list(E = mat, genes = genes, targets = targets))
}
