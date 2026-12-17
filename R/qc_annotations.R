#' Count and plot uniquely annotated proteins and peptides
#'
#' `count_annotations()` counts peptides and proteins by Sample and by their
#' uniqueness, defined by the presence of a `;` character in the protein
#' accessions. `plot_annotations()` visualizes these counts by their kind,
#' whether protein or peptide, coloring by Group or uniqueness. To show the
#' counts table in a report, use `get_annotation_table()` which pivots the tidy
#' counts by uniqueness wider making individual columns for unique and
#' non-unique peptides and proteins.
#'
#' @param input_data Input dataset
#'
#' @return `count_annotations()`: `list` of `data.tables`:
#' - `n_by_unique`: peptide and protein counts by Sample, Group and
#' uniqueness, specified by the `is_unique` column
#' - `n_by_group`: peptide and protein counts by Sample and Group, a summary by
#' Sample of `n_by_unique`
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
    n_by_group = fsummarise(by_group, n_peptides = fsum(n_peptides), n_proteins = fsum(n_proteins))
  )

  # Batch and SampleID are optional so add them if present
  extra_cols <- c("Batch", "SampleID")
  extra_present <- extra_cols %in% colnames(input_data)
  extras <- funique(fselect(input_data, c("Sample", extra_cols[extra_present])))
  Map(\(d) join(d, extras, on = "Sample", verbose = 0), counts_list)
}


#' @rdname count_annotations
#'
#' @inheritParams plot_annotations counts
#'
#' @return `get_annotation_table()`: a `data.table` with unique and non-unique
#' counts of both peptides and proteins
#'
#' @importFrom collapse pivot join
#' @importFrom data.table setnames
#'
#' @export
get_annotation_table <- function(counts) {
  by_unique <- pivot(
    counts$n_by_unique,
    how = "wider",
    ids = c("Sample", "Group"),
    names = "is_unique",
    values = c("n_peptides", "n_proteins")
  )

  # PIVOT created true/false cols from is_unique so need to make informative colnames from TRUE/FALSE of uniqueness
  rename_map <- c(
    "n_peptides_FALSE" = "Non-unique peptides",
    "n_peptides_TRUE" = "Unique peptides",
    "n_proteins_FALSE" = "Non-unique proteins",
    "n_proteins_TRUE" = "Unique proteins"
  )
  cols <- colnames(by_unique) %in% names(rename_map)
  colnames(by_unique)[cols] <- rename_map[colnames(by_unique)[cols]]
  by_unique
}

#' @rdname count_annotations
#'
#' @param counts Annotation counts list object from `count_annotations()`
#' containing `$n_by_unique` and `$n_by_group`.
#' @param kind Whether to plot `"peptides"` or `"proteins"`
#' @param color_by Whether to color annotations at the `"Group"` level or
#' based on whether the annotation `"is_unique"` at the Sample level
#' @param label_counts Whether to add the counts as labels above the bars
#' @param facet_batch Whether to add faceting if batches are present
#'
#' @return `plot_annotations()`: `ggplot` bar plot of protein and peptide
#' counts colored by uniqueness
#'
#' @importFrom ggplot2 ggplot aes coord_flip element_blank facet_wrap geom_bar geom_label geom_text labs margin position_dodge scale_color_manual scale_fill_manual scale_x_discrete scale_y_continuous theme theme_classic vars
#'
#' @importFrom rlang .data
#'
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
  pd <- switch(
    color_by,
    "Group" = counts$n_by_group,
    "is_unique" = counts$n_by_unique
  )
  legend_title <- switch(color_by, Group = "Group", is_unique = "")

  kind_col <- paste0("n_", kind, "s")
  if (facet_batch && is.null(pd$Batch)) {
    cli::cli_abort("{.field facet_batch} set to TRUE, but the data does not contain a {.val Batch} column")
  }

  # set up color labels for unique vs non unique
  if (color_by == "is_unique") {
    pd$is_unique <- ifelse(
      pd$is_unique,
      paste("Unique", kind, "annotation"),
      paste("Non-unique", kind, "annotation")
    )
  }

  # get colors, with specific blank color only when blanks are present
  # shouldn't be when plotting by uniqueness
  colors <- get_annotation_colors(
    pd,
    column = color_by,
    pal = pal,
    blank_color = blank_color,
    re_blank = re_blank
  )

  # use SampleID if available and order like Group, using only unique levels
  x_axis <- ifelse(is.null(pd$SampleID) || color_by == "is_unique", "Sample", "SampleID")
  sample_map <- unique(fselect(pd, c(x_axis, "Group")))
  pd[[x_axis]] <- factor(
    pd[[x_axis]],
    levels = sample_map[[x_axis]][rev(order(sample_map$Group))]
  )

  p <- ggplot(pd, aes(x = .data[[x_axis]], y = .data[[kind_col]], fill = .data[[color_by]])) +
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
        vars(Batch),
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
