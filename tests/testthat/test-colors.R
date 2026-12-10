# no blanks
df_no_blank <- data.frame(
  "Group" = c("A", "B", "C", "D")
)
df_no_blank_diff_column <- data.frame(
  "other" = c("A", "B", "C", "D")
)
non_blank_colors <- pals::tol()[seq_along(df_no_blank$Group)] |> setNames(df_no_blank$Group)
test_that("without blanks", {
  expect_equal(get_annotation_colors(df_no_blank), non_blank_colors)
  expect_equal(get_annotation_colors(df_no_blank_diff_column, column = "other"), non_blank_colors)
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
