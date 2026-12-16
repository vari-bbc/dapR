#' Plot differential abundance volcanoes
#'
#' This set of functions are used to produce volcano plot data and make the
#' visualizations. Volcano plots show unadjusted P-value by log fold change,
#' colored by whether a data point is significant or not. The top user-level
#' function is `plot_volcano()` which supports plotting multiple contrasts. It
#' calls `get_volcano_data()` for each contrast to get and format the data and
#' `volcano_plotter()` to make the plot. Plots can use significance cutoffs
#' based on FDR or second-generation P-values, computed with `annotate_sig()`.
#'
#' @details
#' `plot_volcano()` uses the annotated gene columns produced by
#' `annotate_results()` as point labels. If this column is missing it falls
#' back and looks for genes ("PG.Genes") or protein labels
#' ("PG.ProteinAccessions") provided in the raw data.
#'
#' @param top_table The `topTable` results from `pAdjustData()`
#' @param contrasts Vector of contrasts to plot
#' @param sig_det The method to use to determine significance: p-value <
#' `alpha_level` with FDR (`"fdr"`) or second-generation p-value == 0
#' (`"sgpv"`)
#' @param alpha_level Significance cutoff level
#' @param ... Geom aesthetics passed to `volcano_plotter()`.
#'
#' @returns `plot_volcano()`: A list of ggplots named according to the contrast
#'
#' @importFrom ggplot2 labs theme element_text rel
#' @importFrom stats setNames
#'
#' @order 1
#' @export
plot_volcano <- function(
  top_table,
  contrasts,
  sig_det = c("fdr", "sgpv"),
  alpha_level = 0.05,
  ...
) {
  plots <- lapply(contrasts, function(contrast) {
    pd <- get_volcano_data(top_table, contrast, sig_det, alpha_level)
    volcano_plotter(pd, alpha_level, sig_det, ...) +
      theme(plot.caption = element_text(size = rel(0.5)))
  })
  setNames(plots, contrasts)
}


#' @rdname plot_volcano
#'
#' @returns `get_volcano_data()`: data.table ready for plotting with `volcano_plotter()`
#'
#' @importFrom collapse fsubset fmutate
#'
#' @export
get_volcano_data <- function(
  top_table,
  contrast,
  sig_det = c("fdr", "sgpv"),
  alpha_level = 0.05
) {
  Contrast <- NULL
  sig_det <- match.arg(sig_det)

  pd <- fsubset(top_table, Contrast == contrast)
  p_val_col <- switch(sig_det, "fdr" = "adj.P.Val", "sgpv" = "sg.P.Val")
  if (is.null(pd[[p_val_col]])) {
    cli::cli_abort("{.val p_val_col} not found in the {.field top_table}")
  }
  pd$Direction <- annotate_sig(pd$logFC, pd[[p_val_col]], alpha_level, sig_det = sig_det)
  pd
}

#' @rdname plot_volcano
#'
#' @param logFC vector of log2 fold changes
#' @param p_val vector of FDR or second-generation p-values
#' @param fdr_threshold Significance threshold for FDR significance
#' @inheritParams plot_volcano sig_det
#'
#' @importFrom data.table fcase
#'
#' @return `annotate_sig()`: Vector of "Up-" and "Down-regulated", or "NS"
#' @export
annotate_sig <- function(logFC, p_val, fdr_threshold, sig_det = c("fdr", "sgpv")) {
  sig_det <- match.arg(sig_det)
  is_sig <- switch(sig_det, "fdr" = p_val < fdr_threshold, "sgpv" = p_val == 0)
  fcase(
    logFC > 0 & is_sig , "Up regulated"   ,
    logFC < 0 & is_sig , "Down regulated" ,
    default = "NS"
  )
}

#' @rdname plot_volcano
#' @order 2
#'
#' @param pd Plot data produced by `volcano_data()`
#' @param point_colors Named vector of colors for `"Up regulated"`, `"Down
#' regulated"`, and `"NS"` points
#' @param point_size Size of the `ggplot2::geom_point()`
#' @param label_size Size of the `ggrepel::geom_text_repel()`
#' @param point_alpha The transparency of the [`ggplot2::geom_point()`]
#' @returns `volcano_plotter()`: Single contrast volcano ggplot
#'
#' @importFrom ggplot2 ggplot aes geom_point labs scale_color_manual theme
#' @importFrom ggrepel geom_text_repel
#' @importFrom rlang .data
#'
#' @export
#' @keywords internal
volcano_plotter <- function(
  pd,
  alpha_level,
  sig_det = c("fdr", "sgpv"),
  point_colors = c(
    "Up regulated" = "#276419",
    "Down regulated" = "#8E0152",
    "NS" = "grey"
  ),
  point_size = 2,
  label_size = 1.5,
  point_alpha = 0.7
) {
  sig_det <- match.arg(sig_det)
  sig_det_col <- switch(sig_det, "fdr" = "adj.P.Val", "sgpv" = "sg.P.Val")

  Direction <- NULL

  # if the gene annotation isn't available, try to use the protein or genes from the data
  label_col <- identify_label_col(pd)

  ggplot(
    pd,
    aes(
      x = .data$logFC,
      y = -log10(.data$P.Value),
      color = .data$Direction,
      label = .data[[label_col]]
    )
  ) +
    geom_point(size = point_size) +
    geom_text_repel(
      data = pd[!is.na(pd[[label_col]]) & Direction != "NS"],
      aes(label = .data[[label_col]]),
      show.legend = FALSE,
      max.overlaps = 10,
      size = label_size
    ) +
    scale_color_manual(values = point_colors) +
    labs(
      x = expression(log[2] ~ FC),
      y = expression(-log[10] ~ "unadjusted P-value"),
      subtitle = pd$Contrast[1],
      title = paste("Volcano colored by", toupper(sig_det)),
      caption = paste("Significance was determined using", toupper(sig_det)),
      color = "Direction"
    ) +
    theme(legend.position = "top")
}

# Get the column to use for labels depending on whats available: annotated
# genes, genes from input data, protein protein accessions from input data
identify_label_col <- function(pd) {
  avail_cols <- colnames(pd)
  if ("gene" %in% avail_cols) {
    return("gene")
  }
  fallback_cols <- c("PG.Genes", "PG.ProteinAccessions")
  label_col <- fallback_cols[fallback_cols %in% avail_cols][1]
  if (is.na(label_col)) {
    cli::cli_abort(
      c(
        "{.val gene} column not found in the data.",
        "x" = "Data does not contain {.or {.val {fallback_cols}}} columns to fall back on"
      ),
      call = NULL
    )
  }
  cli::cli_alert_warning("{.val gene} column not found: using {.val {label_col}} for point labels instead")
  label_col
}
