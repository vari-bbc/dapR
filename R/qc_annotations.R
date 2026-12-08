#' Count uniquely annotated proteins and peptides
#'
#' @param input_data Input dataset
#'
#' @return `list` of `data.tables`:
#' - `n_peptides_by_unique`: peptide and protein counts by Sample, Group and
#' uniqueness, specified by the `is_unique` column
#' - `n_peptides_by_group`: peptide counts by Sample and Group
#' - `n_proteins_by_group`: protein counts by Sample and Group
#'
#' @importFrom collapse fgroup_by fnunique funique fsubset fsum fsummarise join
#'
#' @export
count_annotations <- function(input_data) {
  PG.ProteinAccessions <- EG.PrecursorId <- EG.TotalQuantity <- n_peptides <- n_proteins <- NULL

  unique_or_not <- fsubset(input_data, !is.na(PG.ProteinAccessions) & !is.na(EG.TotalQuantity)) |>
    fmutate(is_unique = !grepl(";", PG.ProteinAccessions, fixed = TRUE))

  # get unique counts at each level with full dataset
  n_by_unique <- fgroup_by(unique_or_not, c("Sample", "Group", "is_unique")) |>
    fsummarise(
      n_peptides = fnunique(EG.PrecursorId),
      n_proteins = fnunique(PG.ProteinAccessions)
    )

  # then aggregate the smaller summary within Sample and Group
  by_group <- fgroup_by(n_by_unique, c("Sample", "Group"))
  counts_list <- list(
    n_by_unique = n_by_unique,
    n_peptides_by_group = fsummarise(by_group, n_peptides = fsum(n_peptides)),
    n_proteins_by_group = fsummarise(by_group, n_proteins = fsum(n_proteins))
  )

  # Batch and SampleID are optional so add them if present
  extra_cols <- c("Batch", "SampleID")
  extra_present <- extra_cols %in% colnames(input_data)
  extras <- funique(fselect(input_data, c("Sample", extra_cols[extra_present])))
  Map(\(d) join(d, extras, on = "Sample", verbose = 0), counts_list)
}


#' Get counts table of all proteins and unique and non-unique peptides
#'
#' @param counts Annotation count tables from `count_annotations()`
#'
#' @return a `data.table` with proteins and unique and non-unique peptides
#'
#' @importFrom collapse pivot join
#' @importFrom data.table setnames
#'
#' @export
get_annotation_table <- function(counts) {
  peptides_by_unique <- pivot(
    counts$n_by_unique,
    how = "wider",
    ids = c("Sample", "Group"),
    names = "is_unique",
    values = "n_peptides"
  )

  # PIVOT created true/false cols from is_unique so need to make informative colnames from TRUE/FALSE of uniqueness
  colnames(peptides_by_unique) <- vapply(
    colnames(peptides_by_unique),
    \(x) switch(x, "FALSE" = "Non-unique peptides", "TRUE" = "Unique peptides", x),
    FUN.VALUE = character(1)
  )
  annot_table <- join(peptides_by_unique, counts$n_proteins_by_group, on = c("Sample", "Group"), verbose = FALSE)
  setnames(annot_table, "n_proteins", "Unique proteins")
  annot_table
}

#' Plot uniquely annotated features
#'
#' @param counts One counts `data.table` element from `count_annotations()` output
#' @param kind Whether to plot `"peptides"` or `"proteins"`
#' @param color_by Whether to color annotations at the `"Group"` level or
#' based on whether the annotation `"is_unique"` at the Sample level
#' @param label_counts Whether to add the counts as labels above the bars
#' @param facet_batch Whether to add faceting if batches are present
#'
#' @return `ggplot` bar plot of protein and peptide counts colored by uniqueness
#'
#' @importFrom ggplot2 ggplot aes coord_flip element_blank facet_wrap geom_bar geom_label geom_text labs margin position_dodge scale_color_manual scale_fill_manual scale_x_discrete scale_y_continuous theme theme_classic
#' @importFrom rlang .data
#' @inheritParams get_annotation_colors re_blank pal blank_color
#'
#' @export
plot_annotations <- function(
  counts,
  kind = c("peptide", "protein"),
  color_by = c("Group", "is_unique"),
  label_counts = FALSE,
  facet_batch = FALSE,
  re_blank = "PB|Process_Blank|Process Blank",
  pal = pals::tol(),
  blank_color = "#666666"
) {
  kind <- match.arg(kind)
  color_by <- match.arg(color_by)
  kind_col <- paste0("n_", kind, "s")
  legend_title <- switch(color_by, Group = "Group", is_unique = "")
  if (facet_batch && is.null(counts$Batch)) {
    stop('`facet_batches` set to TRUE, but the data does not contain a `Batch` column')
  }

  # set up color labels for unique vs non unique
  if (color_by == "is_unique") {
    counts$is_unique <- ifelse(
      counts$is_unique,
      paste("Unique", kind, "annotation"),
      paste("Non-unique", kind, "annotation")
    )
  }

  # get colors, with specific blank color only when blanks are present
  # shouldn't be when plotting by uniqueness
  colors <- get_annotation_colors(
    counts,
    column = color_by,
    pal = pal,
    blank_color = blank_color,
    re_blank = re_blank
  )

  # use SampleID if available and order like Group, using only unique levels
  x_axis <- ifelse(is.null(counts$SampleID) || color_by == "is_unique", "Sample", "SampleID")
  sample_map <- unique(fselect(counts, c(x_axis, "Group")))
  counts[[x_axis]] <- factor(
    counts[[x_axis]],
    levels = sample_map[[x_axis]][rev(order(sample_map$Group))]
  )

  p <- ggplot(counts, aes(x = .data[[x_axis]], y = .data[[kind_col]], fill = .data[[color_by]])) +
    geom_bar(stat = "identity", position = "dodge") +
    labs(
      y = NULL,
      title = paste0("Number of ", stringi::stri_trans_totitle(kind), "s detected per Sample"),
      fill = legend_title
    ) +
    scale_fill_manual(values = colors) +
    scale_y_continuous(expand = c(0, 0)) +
    coord_flip()

  if (facet_batch) {
    p <- p +
      facet_wrap(
        ~ .data$Batch,
        scales = "free_y",
        ncol = 1,
        strip.position = "left"
      )
  }

  if (label_counts) {
    p <- p +
      geom_text(
        aes(label = .data[[kind_col]], hjust = -0.15, color = .data[[color_by]]),
        fontface = 2,
        position = position_dodge(0.5)
      ) +
      scale_color_manual(values = colors)
  }

  p +
    theme_classic() +
    theme(
      plot.margin = margin(t = 10, r = 75, b = 10, l = 10),
      strip.background = element_blank(),
      legend.position = "bottom"
    )
}
