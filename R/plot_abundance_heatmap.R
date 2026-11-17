#' Plot peptide abundance
#'
#' If the input dataset contains zero variance rows and `scale = 'rows'` in
#' `pheatmap`, `hclust()` will error as distance matrix will contain NAs. This
#' function will catch the error, drop the zero variance peptides and plot the
#' heatmap.
#'
#' @param elist EList object
#' @inheritDotParams pheatmap::pheatmap -mat -annotation_col -annotation_colors
#'
#' @return `pheatmap` of abundances
#'
#' @export
plot_abundance_heatmap <- function(elist, ...) {
  anno_df <- elist$targets
  annotation_colors <- list(Group = get_annotation_colors(elist$targets))

  tryCatch(
    .plot_heatmap(
      elist$E,
      annotation_col = anno_df,
      annotation_colors = annotation_colors,
      ...
    ),
    error = function(e) {
      if (!startsWith(e$message, "NA/NaN/Inf in foreign function call")) {
        stop(e)
      }
      cli::cli_alert_danger(e$message)
      cli::cli_alert_info("Error indicates presence of zero variance peptides in the dataset.")
      cli::cli_alert_info(
        "Filtering out zero variance peptides and plotting again. Run {.fn filter_zero_var} to avoid this step."
      )
      zvf <- filter_zero_var(elist)
      .plot_heatmap(
        zvf$E,
        annotation_col = anno_df,
        annotation_colors = annotation_colors,
        ...
      )
    }
  )
}

#' Heatmap plotter helper
#'
#' @param mat Data matrix
#' @inheritParams plot_abundance_heatmap pal
#' @inheritDotParams pheatmap::pheatmap -mat -color
#'
#' @return `pheatmap` of abundances
#'
#' @importFrom pheatmap pheatmap
#'
#' @keywords internal
.plot_heatmap <- function(
  mat,
  ...
) {
  pheatmap::pheatmap(
    mat,
    ...
  )
}
