#' Get and plot PCA of the dataset
#'
#' For visualization purposes only. Replaces all the NA's with 0, which on the
#' log_{2} scale is a intensity of 1, and may cause some data distortions with
#' the artificially low value of 0.
#'
#' @param elist EList object
#'
#' @return List containing PCA object and the variance explained
#'
#' @importFrom collapse replace_na
#' @importFrom data.table as.data.table
#' @importFrom stats prcomp
#'
#' @name pca
#' @export
get_pca <- function(elist) {
  nona <- replace_na(elist$E, 0)
  pca <- prcomp(t(nona))
  pca_pd <- merge(as.data.frame(pca$x), elist$targets, by = "row.names")
  colnames(pca_pd)[1] <- "Sample"
  list(
    pca = as.data.table(pca_pd),
    varex = summary(pca)$importance["Proportion of Variance", ] * 100
  )
}

#' @rdname pca
#'
#' @param pca The PCA and variance explained data from `get_pca()`
#' @param x,y The principal components (prefixed with "PC") to plot on the X and Y axes
#' @param color_by The column (`"Group"` or `"Batch"`) by which to color the points (using `aes(fill = ...)`)
#' @param label_by The column (`"Group"` or `"Batch"`) by which to label the points
#' @param point_size The size of the [`ggplot2::geom_point()`]
#' @param point_alpha The transparency of the [`ggplot2::geom_point()`]
#' @param ellipse Whether to draw an ellipse with [`ggplot2::stat_ellipse()`]
#' @param ellipse_alpha The transparency of the [`ggplot2::stat_ellipse()`]
#' @param regex_label A regular expression used on the Sample column with
#' `stringi::stri_extract_first_regex()` to produce labels for the points on
#' the PCA plot as an alternative to whats specified by `label_by`.
#'
#' @returns A named list where `pca` is the PCA data and `varex` which contains
#' the percent variance explained for each PC.
#'
#' @importFrom collapse fmutate
#' @importFrom ggplot2 ggplot aes geom_line geom_point labs scale_color_manual scale_fill_manual stat_ellipse
#' @importFrom rlang .data
#'
#' @export
plot_pca <- function(
  pca,
  x = "PC1",
  y = "PC2",
  color_by = c("Group", "Batch"),
  label_by = c("Group", "Batch"),
  point_size = 3,
  point_alpha = 0.8,
  ellipse = TRUE,
  ellipse_alpha = 0.5,
  regex_label = NULL
) {
  Sample <- NULL
  stopifnot(
    "PCA must contain PCA data and variance explained - use get_pca()" = {
      names(pca) == c("pca", "varex")
    }
  )
  color_by <- match.arg(color_by)
  label_by <- match.arg(label_by)

  if ((color_by == "Batch" || label_by == "Batch") && is.null(pca$pca$Batch)) {
    stop("The data does not contain batches")
  }

  pd <- pca$pca
  pd$label <- pd[[label_by]]
  if (!is.null(regex_label)) {
    pd$label <- stringi::stri_extract_first_regex(pd$Sample, regex_label)
  }

  xaxis <- x
  yaxis <- y
  group_colors <- get_annotation_colors(
    pd,
    color_by,
    pal = if (color_by == "Group") pals::tol() else pals::glasbey()
  )

  p <- ggplot(
    pd,
    aes(
      x = .data[[xaxis]],
      y = .data[[yaxis]],
      color = .data[[color_by]]
    )
  ) +
    geom_point(
      size = point_size,
      alpha = point_alpha
    ) +
    ggrepel::geom_label_repel(
      aes(label = .data$label),
      max.overlaps = Inf,
      show.legend = FALSE,
      fill = scales::alpha(c("white"), 0.5),
      fontface = 2
    ) +
    geom_line(aes(y = 0), color = "black") +
    geom_line(aes(x = 0), color = "black") +
    scale_color_manual(values = group_colors) +
    labs(
      x = sprintf("%s (%.2f%%)", x, pca$varex[x]),
      y = sprintf("%s (%.2f%%)", y, pca$varex[y]),
      title = sprintf("PCA: %s vs %s", x, y),
      color = color_by
    )

  if (ellipse) {
    p <- p +
      stat_ellipse(
        aes(fill = .data[[color_by]]),
        geom = "polygon",
        na.rm = TRUE,
        show.legend = FALSE,
        alpha = ellipse_alpha
      ) +
      scale_fill_manual(values = group_colors)
  }
  p
}
