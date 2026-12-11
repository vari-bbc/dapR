m <- matrix(
  c(1, 2, 3, 4, 1, 1, 1, 1, NA, NA, NA, 1, NA, NA, NA, NA),
  nrow = 4,
  byrow = TRUE
)
rownames(m) <- paste0("p", 1:nrow(m))
elist <- list(E = m)

test_that("get_zero_var_rows", {
  expect_equal(
    get_zero_var_rows(elist),
    c(p1 = FALSE, p2 = TRUE, p3 = TRUE, p4 = TRUE)
  )
})

test_that("filter_zero_var with na idx", {
  expect_error(
    filter_zero_var(elist, c(FALSE, TRUE, NA, TRUE)),
    "row indices contain NAs"
  )
})
