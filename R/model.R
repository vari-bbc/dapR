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
  while (bg$is_alive()) {
    cli::cli_progress_update()
  }
  res <- bg$get_result()
  bg$cleanup()
  res
}
