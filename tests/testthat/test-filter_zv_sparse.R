# 6 peptides x 10 samples, groups A (4 samples) and B (6 samples).
# The sparsity threshold is the smallest group size: 4 non-missing intensities
# Row intent:
#   p1 complete, varying            -> kept by both filters
#   p2 exactly 4 non-missing        -> boundary: not sparse, not zero-variance
#   p3 only 3 non-missing           -> sparse only
#   p4 all NA                       -> sparse and zero-variance
#   p5 constant, 5 non-missing      -> zero-variance only
#   p6 constant, only 3 non-missing -> sparse and zero-variance

# fmt: skip
sp_m <- matrix(
  c(
    1, 2, 3, 4, 5, 6, 7, 8, 9, 10,
    1, 2, 3, 4, NA, NA, NA, NA, NA, NA,
    1, 2, 3, NA, NA, NA, NA, NA, NA, NA,
    rep(NA_real_, 10),
    5, 5, 5, 5, 5, NA, NA, NA, NA, NA,
    7, 7, 7, NA, NA, NA, NA, NA, NA, NA
  ),
  nrow = 6,
  byrow = TRUE
)
rownames(sp_m) <- paste0("p", 1:nrow(sp_m))
colnames(sp_m) <- paste0("S", 1:ncol(sp_m))
sp_targets <- data.frame(
  Group = c(rep("A", 4), rep("B", 6)),
  row.names = colnames(sp_m)
)
sp_elist <- methods::new("EList", list(E = sp_m, targets = sp_targets))

expected_sparse <- c(p1 = FALSE, p2 = FALSE, p3 = TRUE, p4 = TRUE, p5 = FALSE, p6 = TRUE)
expected_zero_var <- c(p1 = FALSE, p2 = FALSE, p3 = FALSE, p4 = TRUE, p5 = TRUE, p6 = TRUE)

test_that("get_sparse_rows", {
  expect_equal(get_sparse_rows(sp_elist), expected_sparse)
})

test_that("get_zero_var_rows", {
  expect_equal(get_zero_var_rows(sp_elist), expected_zero_var)
})

test_that("filter_sparse removes sparse rows and keeps cols", {
  filtered <- filter_sparse(sp_elist)
  expect_equal(rownames(filtered$E), c("p1", "p2", "p5"))
  expect_equal(dim(filtered$E), c(3L, 10L))
  expect_equal(filtered$E, sp_m[c("p1", "p2", "p5"), , drop = FALSE])
  expect_equal(rownames(filtered$targets), colnames(sp_m))
})

test_that("filter_sparse respects supplied indices", {
  filtered <- filter_sparse(sp_elist, sparse_rows = c(TRUE, FALSE, FALSE, FALSE, FALSE, FALSE))
  expect_equal(rownames(filtered$E), c("p2", "p3", "p4", "p5", "p6"))
})

test_that("filter_zero_var removes zero variance rows by default", {
  filtered <- filter_zero_var(sp_elist)
  expect_equal(rownames(filtered$E), c("p1", "p2", "p3"))
})

test_that("filter_zv_sparse removes the union of sparse and zero variance rows", {
  filtered <- filter_zv_sparse(sp_elist)
  expect_equal(rownames(filtered$E), c("p1", "p2"))
  expect_equal(dim(filtered$E), c(2L, 10L))
})

test_that("filter_zv_sparse respects explicitly supplied indices", {
  filtered <- filter_zv_sparse(
    sp_elist,
    zero_var_rows = c(FALSE, TRUE, FALSE, FALSE, FALSE, FALSE),
    sparse_rows = c(TRUE, FALSE, FALSE, FALSE, FALSE, FALSE)
  )
  expect_equal(rownames(filtered$E), c("p3", "p4", "p5", "p6"))
})

test_that("filter_zv_sparse computes the missing index set when only one is supplied", {
  # Only zero-variance indices supplied: sparse rows must still be computed.
  filtered <- filter_zv_sparse(
    sp_elist,
    zero_var_rows = expected_zero_var
  )
  expect_equal(rownames(filtered$E), c("p1", "p2"))
})

test_that("filter_zv_sparse computes the missing index set when only one is supplied", {
  # Only zero-variance indices supplied: sparse rows must still be computed.
  filtered <- filter_zv_sparse(
    sp_elist,
    sparse_rows = expected_sparse
  )
  expect_equal(rownames(filtered$E), c("p1", "p2"))
})

test_that("get_sparse_rows threshold on a different set of dimensions", {
  # Groups of 3 and 5: a row with 3 non-missing intensities is kept, 2 is sparse.
  m <- matrix(
    c(1, 2, 3, NA, NA, NA, NA, NA, 1, 2, NA, NA, NA, NA, NA, NA),
    nrow = 2,
    byrow = TRUE
  )
  rownames(m) <- c("q1", "q2")
  colnames(m) <- paste0("S", 1:8)
  elist <- methods::new(
    "EList",
    list(
      E = m,
      targets = data.frame(
        Group = c(rep("A", 3), rep("B", 5)),
        row.names = colnames(m)
      )
    )
  )
  expect_equal(get_sparse_rows(elist), c(q1 = FALSE, q2 = TRUE))
})

test_that("filter_* with na idx", {
  expect_error(
    filter_zero_var(sp_elist, c(TRUE, TRUE, TRUE, TRUE, TRUE, NA)),
    "row indices contain NAs"
  )
  expect_error(
    filter_sparse(sp_elist, sparse_rows = c(TRUE, TRUE, TRUE, TRUE, TRUE, NA)),
    "row indices contain NAs"
  )
})

test_that("row indices must be logical", {
  expect_error(
    filter_sparse(sp_elist, sparse_rows = rep(1L, 6)),
    "must be a logical vector"
  )
  expect_error(
    filter_zero_var(sp_elist, zero_var_rows = rep("TRUE", 6)),
    "must be a logical vector"
  )
})

test_that("row indices with wrong length error", {
  expect_error(
    filter_sparse(sp_elist, sparse_rows = c(TRUE, FALSE)),
    "have length 2 but the EList has 6 rows"
  )
  expect_error(
    filter_sparse(sp_elist, sparse_rows = rep(FALSE, 7)),
    "have length 7 but the EList has 6 rows"
  )
  expect_error(
    filter_zero_var(sp_elist, zero_var_rows = rep(FALSE, 5)),
    "have length 5 but the EList has 6 rows"
  )
  expect_error(
    filter_zv_sparse(sp_elist, sparse_rows = rep(FALSE, 5)),
    "have length 5 but the EList has 6 rows"
  )
  expect_error(
    filter_zv_sparse(sp_elist, zero_var_rows = rep(FALSE, 7)),
    "have length 7 but the EList has 6 rows"
  )
})

test_that("filter_zv_sparse with na idx in either index set", {
  expect_error(
    filter_zv_sparse(sp_elist, sparse_rows = c(TRUE, TRUE, TRUE, TRUE, TRUE, NA)),
    "row indices contain NAs"
  )
  expect_error(
    filter_zv_sparse(sp_elist, zero_var_rows = c(TRUE, TRUE, TRUE, TRUE, TRUE, NA)),
    "row indices contain NAs"
  )
})
