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
    c("R.FileName", "EG.PrecursorId", "EG.TotalQuantity")
  ) |>
    funique()
  settransform(mat_long, "EG.TotalQuantity" = log2(`EG.TotalQuantity`))

  mat <- pivot(
    mat_long,
    how = "wider",
    ids = "EG.PrecursorId",
    names = "R.FileName"
  ) |>
    as.matrix(rownames = "EG.PrecursorId")

  genes_cols <- c("EG.PrecursorId", "PG.ProteinAccessions")
  if ("PG.Genes" %in% colnames(input_data)) {
    genes_cols <- c(genes_cols, "PG.Genes")
  }
  genes <- get_vars(input_data, genes_cols) |> funique()
  setDF(genes, rownames = as.character(genes$EG.PrecursorId))
  genes[["EG.PrecursorId"]] <- NULL

  targets <- get_vars(input_data, c("R.FileName", "Group")) |> funique()
  setDF(targets, rownames = as.character(targets$R.FileName))
  targets[["R.FileName"]] <- NULL
  new("EList", list(E = mat, genes = genes, targets = targets))
}
