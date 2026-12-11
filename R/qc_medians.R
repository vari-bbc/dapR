#' Get abundances by condition and peptide or protein
#'
#' @param input_data tidy proteome dataset, `data.table`
#' @param group_by Whether to compute medians by `"Group"` or `"Batch"`
#' @param level Whether to compute medians by `"peptide"` or `"protein"`
#'
#' @importFrom collapse group_by_vars fmedian fsummarise
#'
#' @return `data.table` of median abundances by condition
#'
#' @export
get_median_by_condition <- function(input_data, group_by = c("Group", "Batch"), level = c("peptide", "protein")) {
  EG.TotalQuantity <- NULL
  group_by <- match.arg(group_by)
  level <- match.arg(level)
  level <- switch(level, peptide = "EG.PrecursorId", protein = "PG.ProteinAccessions")

  if (group_by == "Batch" && is.null(input_data$Batch)) {
    stop("The data does not contain batches")
  }

  group_by_vars(input_data, c(group_by, level)) |>
    fsummarise(median_abundance = fmedian(EG.TotalQuantity))
}

#' Plot abundances by condition and peptide or protein
#'
#' @param input_data Median abundances by peptide or protein
#' @inheritParams get_median_by_condition group_by level
#' @inheritParams get_annotation_colors re_blank pal blank_color
#'
#' @importFrom ggplot2 ggplot aes labs scale_color_manual
#' @importFrom rlang .data
#'
#' @return ggplot of abundances by condition and group
#' @export
plot_median_by_condition <- function(
  input_data,
  group_by = c("Group", "Batch"),
  level = c("peptide", "protein"),
  re_blank = "PB|Process_Blank|Process Blank",
  pal = pals::tol(),
  blank_color = "#666666"
) {
  group_by <- match.arg(group_by)
  level <- match.arg(level)
  pd <- get_median_by_condition(input_data, group_by, level)
  by_label <- ifelse(group_by == "Group", "condition", "batch")

  ggplot(pd, aes(x = .data[[group_by]], y = .data$median_abundance, color = .data[[group_by]])) +
    ggforce::geom_sina(alpha = 0.5, na.rm = TRUE) +
    scale_color_manual(
      values = get_annotation_colors(
        input_data,
        column = group_by,
        pal = pal,
        blank_color = blank_color,
        re_blank = re_blank
      )
    ) +
    labs(title = paste("Median", level, "abundance by", by_label), x = group_by, y = "Median Log Intensity")
}
