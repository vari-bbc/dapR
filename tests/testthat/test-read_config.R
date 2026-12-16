config_file <- system.file("extdata", "config.yml", package = "dapR")

make_config <- function() {
  cfg <- yaml::read_yaml(config_file)
  cfg$paths$data$raw_file <- system.file("extdata", "spectronaut.tsv", package = "dapR")
  cfg
}

test_that("validate_config reports excluded_samples from the config", {
  skip_if_not_installed("org.Hs.eg.db")
  cfg <- make_config()
  cfg$sample_parsing$excluded_samples <- c("S1_A_Batch1", "S2_A_Batch1")
  expect_message(validate_config(cfg), "Excluding the following samples")
})

test_that("validate_config says when nothing is excluded", {
  skip_if_not_installed("org.Hs.eg.db")
  cfg <- make_config()
  cfg$sample_parsing$excluded_samples <- NULL
  expect_message(validate_config(cfg), "Not excluding any samples")
})
