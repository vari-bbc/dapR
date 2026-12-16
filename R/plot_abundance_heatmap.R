#' Plot peptide abundance
#'
#' If the input dataset contains zero variance rows and `scale = 'rows'` in
#' `pheatmap`, `hclust()` will error as distance matrix will contain NAs. This
#' function will catch the error, drop the zero variance peptides and plot the
#' heatmap.
#'
#' @param elist EList object
#' @param group_pal,batch_pal Colors for the group and batch annotations
#' @param blank_color Color for the blank sample
#' @param re_blank Regular expression to identify blank sample
#' @inheritDotParams pheatmap::pheatmap -mat -annotation_col -annotation_colors
#'
#' @return `pheatmap` of abundances
#'
#' @export
plot_abundance_heatmap <- function(
  elist,
  group_pal = pals::tol(),
  batch_pal = pals::glasbey(),
  blank_color = "#666666",
  re_blank = "PB|Process_Blank|Process Blank",
  ...
) {
  annotation_colors <- list(
    Group = get_annotation_colors(elist$targets, "Group", group_pal, blank_color, re_blank)
  )
  # Batch is optional: only build its annotation colors when present
  if ("Batch" %in% colnames(elist$targets)) {
    annotation_colors$Batch <- get_annotation_colors(elist$targets, "Batch", batch_pal, blank_color, re_blank)
  }

  if ("SampleID" %in% colnames(elist$targets)) {
    colnames(elist$E) <- elist$targets[colnames(elist$E), "SampleID"]
    rownames(elist$targets) <- elist$targets$SampleID
    elist$targets$SampleID <- NULL
  }

  tryCatch(
    .plot_heatmap(
      elist$E,
      annotation_col = elist$targets,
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
        annotation_col = elist$targets,
        annotation_colors = annotation_colors,
        ...
      )
    }
  )
}

#' Heatmap plotter helper
#'
#' @param mat Data matrix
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
