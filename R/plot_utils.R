#' Get plot colors for experimental groups with a separate color for blanks
#'
#' @param df Input dataset
#' @param column Column to color by
#' @param pal Vector of colors to use
#' @param blank_color Color to use for blanks
#' @param re_blank Regular expression to identify blanks
#'
#' @return A vector of colors named by the experimental group
#'
#' @importFrom stats setNames
#'
#' @export
#' @keywords internal
get_annotation_colors <- function(
  df,
  column = "Group",
  pal = pals::tol(),
  blank_color = "#666666",
  re_blank = "PB|Process_Blank|Process Blank"
) {
  groups <- funique(df[[column]])
  is_blank <- grepl(re_blank, groups)
  has_blanks <- any(is_blank)
  if (!has_blanks) {
    return(setNames(pal[seq_along(groups)], groups))
  }

  non_blanks <- groups[!is_blank]
  blank <- groups[is_blank]
  setNames(
    c(pal[seq_along(non_blanks)], blank_color),
    c(non_blanks, blank)
  )
}
