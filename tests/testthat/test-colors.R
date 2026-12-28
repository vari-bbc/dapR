# no blanks
df_no_blank <- data.frame(
  "Group" = c("A", "B", "C", "D")
)
df_no_blank_other_column <- data.frame(
  "other" = c("A", "B", "C", "D")
)
non_blank_colors <- pals::tol()[seq_along(df_no_blank$Group)] |> setNames(df_no_blank$Group)
test_that("without blanks", {
  expect_equal(get_annotation_colors(df_no_blank), non_blank_colors)
  expect_equal(get_annotation_colors(df_no_blank_other_column, column = "other"), non_blank_colors)
})

default_blanks <- lapply(c("PB", "Process_Blank", "Process Blank"), \(x) data.frame("Group" = x))
defaults_and_tests_colors <- lapply(
  default_blanks,
  \(x) {
    df <- rbind(df_no_blank, x)
    list(
      df = df,
      colors = setNames(c(non_blank_colors, "#666666"), df$Group)
    )
  }
)

test_that("with blanks", {
  lapply(defaults_and_tests_colors, function(test_case) {
    expect_equal(get_annotation_colors(test_case$df), test_case$colors)
  })
})

df_13 <- data.frame("Group" = letters[1:13])
test_that("with too many groups", {
  expect_no_warning(get_annotation_colors(df_13[1:12, , drop = FALSE]))
  expect_no_warning(get_annotation_colors(df_13, pal = letters[1:13]))
  expect_warning(
    get_annotation_colors(df_13),
    "There are more groups in the data than unique colors provided"
  )
})
