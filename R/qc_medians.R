#' Get abundances by condition and peptide or protein
#'
#' @param input_data tidy proteome dataset, `data.table`
#' @param group_by Whether to group abundances by `"peptide"` or `"protein"` in
#' addition to the group/condition
#'
#' @importFrom collapse group_by_vars fmedian fsummarise
#'
#' @return `data.table` of median abundances by condition
#'
#' @export
get_median_by_condition <- function(input_data, group_by = c("peptide", "protein")) {
  EG.TotalQuantity <- NULL
  group_by <- match.arg(group_by)
  group_by <- switch(group_by, peptide = "EG.PrecursorId", protein = "PG.ProteinAccessions")

  group_by_vars(input_data, c("Group", group_by)) |>
    fsummarise(median_abundance = fmedian(EG.TotalQuantity))
}

#' Plot abundances by condition and peptide or protein
#'
#' @param input_data Median abundances by peptide or protein
#' @param group_by Median abundances by peptide or protein
#' @param order_groups Vector of Group names to factor and order the `Group` column by
#' @inheritParams get_annotation_colors re_blank pal blank_color
#'
#' @importFrom ggplot2 ggplot aes labs scale_color_manual
#' @importFrom rlang .data
#'
#' @return ggplot of abundances by condition and group
#' @export
plot_median_by_condition <- function(
  input_data,
  group_by = c("peptide", "protein"),
  order_groups = NULL,
  re_blank = "PB|Process_Blank|Process Blank",
  pal = pals::tol(),
  blank_color = "#666666"
) {
  group_by <- match.arg(group_by)
  pd <- get_median_by_condition(input_data, group_by)

  if (!is.null(order_groups)) {
    pd$Group <- factor(pd$Group, order_groups)
  }

  ggplot(pd, aes(x = .data$Group, y = .data$median_abundance, color = .data$Group)) +
    ggforce::geom_sina(alpha = 0.5, na.rm = TRUE) +
    scale_color_manual(
      values = get_annotation_colors(
        input_data,
        pal = pal,
        blank_color = blank_color,
        re_blank = re_blank
      )
    ) +
    labs(title = paste("Median", group_by, "abundance by condition"), y = "Median Log Intensity")
}
