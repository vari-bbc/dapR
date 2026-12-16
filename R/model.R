#' Get the Detection Probability Curve, with a progress indicator
#'
#' Just a wrapper for `limpa::dpc()` that shows a spinner as feedback. Uses a
#' background process to run the function. To use additional arguments, run
#' `limpa::dpc()` directly.
#'
#' @param elist EList object
#'
#' @return limpa DPC
#'
#' @export
get_dpc <- function(elist) {
  bg <- callr::r_bg(limpa::dpc, list(y = elist), package = "limpa")
  cli::cli_progress_step("Fitting DPC", msg_done = "Fitted DPC", spinner = TRUE)
  # poll the background process without spinning a CPU core: wait() blocks
  # for up to `timeout` ms and returns early once the process finishes
  while (bg$is_alive()) {
    bg$wait(timeout = 200)
    cli::cli_progress_update()
  }
  res <- bg$get_result()
  bg$cleanup()
  res
}

#' Get differentially abundant proteins
#'
#' See also `?limma::contrasts.fit` and `?limma::eBayes`
#'
#' @param elist protein-level EList produced by dpcQuant().
#' @param contrasts Character vector of contrasts of interest (`A - B`) used to
#' build the design matrix
#' @param is_protein_level Whether this analysis is at the protein-level and
#' not at the peptide level
#' @param is_batched Whether the data contains batches
#' @param is_paired Whether the data is paired
#' @param re_pair Regular expression to identify pairs from the `Sample` name
#' @inheritParams limma::eBayes trend robust
#' @inheritParams limpa::dpcDE plot
#'
#' @importFrom data.table rbindlist
#' @importFrom stats setNames
#'
#' @return Combined `limma::topTable` for each contrast
#' @export
get_diff_abundance <- function(
  elist,
  contrasts,
  is_protein_level,
  is_batched,
  is_paired,
  re_pair = NULL,
  plot = TRUE,
  trend = TRUE,
  robust = TRUE
) {
  if (is_batched && is.null(elist$targets$Batch)) {
    cli::cli_abort("`is_batched` set to TRUE but `elist$targets` does not contain a `Batch` column")
  }

  if (is_paired && is_batched) {
    cli::cli_abort("dapR does not currently support modelling both batches and pairs")
  }

  if (is_paired && is.null(re_pair)) {
    cli::cli_abort(c(
      "`re_pair` = NULL and `is_paired = TRUE`",
      "Please provide an regular expression with `re_pair` to parse paired samples"
    ))
  }

  group <- as.character(elist$targets$Group)
  design <- stats::model.matrix(~ 0 + group)
  colnames(design) <- gsub("group", "", colnames(design), fixed = TRUE)

  de_args <- list(
    y = elist,
    design = design,
    block = NULL,
    sample.weights = TRUE,
    plot = plot
  )

  if (is_paired) {
    pairs <- stringi::stri_extract_first_regex(colnames(elist$E), re_pair)
    if (anyNA(pairs)) {
      cli::cli_abort(c(
        "{.field re_pair} did not match every sample name:",
        "x" = "{.val {colnames(elist$E)[is.na(pairs)]}}"
      ))
    }
    de_args[["block"]] <- pairs
    cli::cli_alert_info("Using pairs as blocking variable")
  } else if (is_batched) {
    de_args[["block"]] <- elist$targets$Batch
    cli::cli_alert_info("Using batches as blocking variable")
  } else {
    de_args[["sample.weights"]] <- FALSE
    cli::cli_alert_info("Not using any blocking variables")
  }

  cli::cli_alert_info("Contrasts:")
  cli::cli_ul(contrasts)

  # CHECK FOR '-'
  contrasts <- verify_contrasts(contrasts, funique(elist$targets$Group))
  cli::cat_line()

  fit <- do.call(limpa::dpcDE, de_args)
  contrasts_to_fit <- limma::makeContrasts(contrasts = contrasts, levels = design)
  fit_contrasts <- limma::contrasts.fit(fit, contrasts_to_fit)

  ebayes_fit <- limma::eBayes(fit_contrasts, trend = trend, robust = robust)
  tt_list <- lapply(contrasts, \(i) {
    as.data.table(
      limma::topTable(ebayes_fit, coef = i, n = Inf, confint = TRUE),
      keep.rownames = ifelse(is_protein_level, "PG.ProteinAccessions", "EG.PrecursorId")
    )
  }) |>
    setNames(contrasts)
  rbindlist(tt_list, idcol = "Contrast")
}

#' Verify contrast formatting and group existence in data
#'
#' Dashes can only be between groups to indicate the contrast. A_1 - B_1 not
#' A-1 - B-1. The contrast dashes should be surrounded by a space character.
#'
#' @param contrasts A vector of contrast strings
#' @param data_groups The set of Groups or conditions in the data, e.g. elist$targets$Groups
#'
#' @return contrasts, same as input if it doesn't have any '-', else with '-'
#' in group names replaced with '_'
#' @keywords internal
verify_contrasts <- function(contrasts, data_groups) {
  check_contrasts(contrasts, print = FALSE)
  contrast_groups <- gsub("\\(|\\)", "", contrasts) |>
    strsplit(" - ") |>
    unlist() |>
    funique()

  present_groups <- contrast_groups %in% data_groups
  if (all(present_groups)) {
    cli::cli_alert_success("All contrast groups are present in the data")
  } else {
    cli::cli_abort(c(
      "Not all contrast groups are found in the data: ",
      "{.val {contrast_groups[!present_groups]}}"
    ))
  }
  contrasts
}

#' Annotate the differentially abundant proteins with their gene names, fold change, and 2nd-gen p-values
#'
#' Only singular proteins are annotated. If there are mutliple accessions, the
#' `gene` column value is `NA` to avoid inaccurate annotations.
#'
#' @param top_table Output of `limma::topTable`
#' @param annotate_genes Whether to query the `db` to add gene annotations
#' @param db The annotation database to use such as org.Hs.eg.db. This package
#' must be installed or the function will prompt for its installation when run
#' interactively.
#' @param treat_fc_threshold The fold-change threshold used to define
#' second-generation p-values
#' @inheritParams AnnotationDbi::mapIds keytype column multiVals
#'
#' @return The `top_table` with a gene column corresponding to the protein
#' accessions
#'
#' @importFrom collapse fmutate join
#' @importFrom data.table data.table fcase
#'
#' @export
annotate_results <- function(
  top_table,
  annotate_genes = TRUE,
  db = NULL,
  treat_fc_threshold = 1.25,
  column = "SYMBOL",
  keytype = "UNIPROT",
  multiVals = "first"
) {
  if (annotate_genes) {
    if (is.null(db)) {
      cli::cli_abort("Annotating genes requires a database package but {.field db} is NULL")
    }
    rlang::check_installed(db, reason = "to annotate proteins with their corresponding genes")
  }

  logFC <- adj.P.Val <- CI.L <- CI.R <- PG.ProteinAccessions <- NULL

  top_table <- fmutate(
    top_table,
    "absFC" = 2^logFC,
    "sg.P.Val" = sgpv::sgpvalue(
      est.lo = CI.L,
      est.hi = CI.R,
      null.lo = log2(1 / treat_fc_threshold),
      null.hi = log2(treat_fc_threshold)
    )$p.delta,
    "uniprot" = sub("-.*", "", PG.ProteinAccessions)
  )
  if (!annotate_genes) {
    return(top_table)
  }

  mapping <- AnnotationDbi::mapIds(
    utils::getFromNamespace(db, db),
    keys = top_table$uniprot,
    column = column,
    keytype = keytype,
    multiVals = multiVals
  ) |>
    data.table(gene = _, keep.rownames = "uniprot")
  res <- join(top_table, mapping, on = "uniprot", verbose = 0)
  res$uniprot <- NULL
  res
}
