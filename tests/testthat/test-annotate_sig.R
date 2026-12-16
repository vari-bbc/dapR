logfc <- c(2, -2, 1, -1, 0.5)
fdr <- c(0.01, 0.01, 0.2, 0.2, 0.01)
sgpv <- c(0, 0, 0.5, 0.5, 0)

test_that("annotate_sig works with the default sig_det", {
  expect_equal(
    annotate_sig(logfc, fdr, 0.05),
    c("Up regulated", "Down regulated", "NS", "NS", "Up regulated")
  )
})

test_that("annotate_sig uses sgpv == 0 as significance", {
  expect_equal(
    annotate_sig(logfc, sgpv, 0.05, sig_det = "sgpv"),
    c("Up regulated", "Down regulated", "NS", "NS", "Up regulated")
  )
})

test_that("annotate_sig rejects unknown sig_det", {
  expect_error(annotate_sig(logfc, fdr, 0.05, sig_det = "bonferroni"))
})
