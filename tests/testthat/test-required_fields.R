# Test schema

# One unconditional required field plus one optional field, so each test
# can vary a single aspect without the rest of CONFIG_SCHEMA getting in the way.
project_schema <- list(
  list(field = "project.name", required = TRUE, type = "character", err = "Project name is necessary"),
  list(field = "project.seed", required = FALSE, type = "integer")
)

# where an optional field is made required
required_seed_schema <- list(
  list(field = "project.name", required = TRUE, type = "character", err = "Project name is necessary"),
  list(field = "project.seed", required = TRUE, type = "integer", err = "seed is now required")
)

subfield_schema <- list(
  list(field = "a.b.c", required = TRUE, type = "character", err = "Testing subfields")
)

# Smallest config satisfying CONFIG_SCHEMA: every unconditional required field
# is present, and every conditional requirement's `dep` is unmet (Spectronaut,
# not batched, not paired, not annotating genes).
valid_config <- list(
  project = list(name = "demo", processor = "Spectronaut"),
  paths = list(data = list(raw_file = "data/report.tsv")),
  experiment = list(batched = FALSE, paired = FALSE),
  sample_parsing = list(re_blank = "PB"),
  analysis = list(
    protein_level = FALSE,
    contrasts = "A - B",
    blank_fold_change_threshold = 2,
    treat_fold_change_threshold = 1.5,
    annotate_genes = FALSE,
    organism_keytype = "SYMBOL"
  )
)

test_that("empty config/schema does not pass", {
  msg <- "Neither \"config\" nor \"schema\" should be empty"
  expect_error(dapR:::check_required_fields(config = project_schema, schema = list()), msg)
  expect_error(dapR:::check_required_fields(config = list(), schema = valid_config), msg)
  expect_error(dapR:::check_required_fields(config = list(), schema = list()), msg)
})

test_that("nested required field is flagged when any level is missing", {
  # Missing or wrongly ordered intermediate levels
  subfield_configs <- list(
    list(a = "broken"),
    list(a = list()),
    list(a = list(b = list())),
    list(a = list(b = list(c = ""))),
    list(a = list(c = "broken")),
    list(a = list(c = list(b = "")))
  )
  for (config in subfield_configs) {
    expect_error(
      dapR:::check_required_fields(
        config = config,
        schema = subfield_schema
      ),
      "found missing"
    )
  }
})

test_that("valid config passes invisibly", {
  expect_false(
    withVisible(dapR:::check_required_fields(
      config = valid_config,
      schema = CONFIG_SCHEMA
    ))$visible
  )
})
test_that("valid config passes", {
  expect_null(dapR:::check_required_fields(
    config = valid_config,
    schema = CONFIG_SCHEMA
  ))
})
test_that("valid config passes invisibly on custom schema", {
  expect_null(dapR:::check_required_fields(
    config = list(project = list(name = "x")),
    schema = project_schema[1]
  ))
})

test_that("valid config passes with subfield schema", {
  # with subfields present
  expect_null(dapR:::check_required_fields(
    config = list(a = list(b = list(c = "a"))),
    schema = subfield_schema
  ))
})

test_that("invalid config errors with updated requirements", {
  expect_error(
    dapR:::check_required_fields(
      config = list(project = list(name = "x")),
      schema = required_seed_schema
    ),
    "is now required"
  )
})
test_that("updated requirements are correctly validated", {
  expect_null(
    dapR:::check_required_fields(
      config = list(project = list(name = "x", seed = 42L)),
      schema = required_seed_schema
    )
  )
})

test_that("missing unconditional required field is flagged", {
  # Absent key
  expect_error(
    dapR:::check_required_fields(
      config = list(project = list()),
      schema = project_schema
    ),
    'Required fields found missing:\n.*project\\.name.*Project name is necessary'
  )

  # Explicit NULL
  expect_error(
    dapR:::check_required_fields(
      config = list(project = list(name = NULL)),
      schema = project_schema
    ),
    'project\\.name'
  )

  # Empty string and zero-length vector count as missing
  expect_error(
    dapR:::check_required_fields(
      config = list(project = list(name = "")),
      schema = project_schema
    ),
    'project\\.name'
  )
  expect_error(
    dapR:::check_required_fields(
      config = list(project = list(name = "")),
      schema = project_schema
    ),
    'project\\.name'
  )
})

test_that("falsy but valid values are not missing", {
  schema <- list(
    list(field = "experiment.batched", required = TRUE, type = "logical", err = "batched?"),
    list(field = "analysis.threshold", required = TRUE, type = "numeric", err = "threshold?")
  )
  expect_null(dapR:::check_required_fields(
    config = list(experiment = list(batched = FALSE), analysis = list(threshold = 0)),
    schema = schema
  ))
})

test_that("wrong type is flagged, even for optional fields", {
  expect_error(
    dapR:::check_required_fields(config = list(project = list(name = 42)), schema = project_schema),
    'project\\.name.*expected character, got numeric'
  )
  # Optional field present but of the wrong type
  expect_error(
    dapR:::check_required_fields(config = list(project = list(name = "x", seed = "2024")), schema = project_schema),
    'project\\.seed.*expected integer, got character'
  )
  # A double is not an integer, but an integer is a numeric
  expect_error(
    dapR:::check_required_fields(
      config = list(a = list(int = 1.5)),
      schema = list(list(field = "a.int", required = TRUE, type = "integer", err = "n?"))
    ),
    'a\\.int.*expected integer, got numeric'
  )
  expect_null(dapR:::check_required_fields(
    config = list(a = list(int = 1L)),
    schema = list(list(field = "a.int", required = TRUE, type = "numeric", err = "n?"))
  ))
})

test_that("optional fields may be absent or empty", {
  expect_null(dapR:::check_required_fields(
    config = list(project = list(name = "x")),
    schema = project_schema
  ))
  expect_null(dapR:::check_required_fields(
    config = list(project = list(name = "x", seed = NULL)),
    schema = project_schema
  ))
  expect_null(dapR:::check_required_fields(
    config = list(project = list(name = "x", seed = integer(0))),
    schema = project_schema
  ))
})

test_that("conditional fields are only required when the dep is met", {
  # re_condition is required only for Proteome Discoverer
  pd <- valid_config
  pd$project$processor <- "Proteome Discoverer"
  expect_error(
    dapR:::check_required_fields(config = pd, schema = CONFIG_SCHEMA),
    "requires condition parsing regex"
  )
  pd$sample_parsing$re_condition <- "^([A-Z]+)_"
  expect_null(dapR:::check_required_fields(config = pd, schema = CONFIG_SCHEMA))

  # re_batch / re_pair are required only for batched / paired experiments
  batched <- valid_config
  batched$experiment$batched <- TRUE
  expect_error(
    dapR:::check_required_fields(config = batched, schema = CONFIG_SCHEMA),
    "Batched experiments must have a batch parsing regex"
  )
  batched$sample_parsing$re_batch <- "_B[0-9]+$"
  expect_null(dapR:::check_required_fields(config = batched, schema = CONFIG_SCHEMA))

  paired <- valid_config
  paired$experiment$paired <- TRUE
  expect_error(
    dapR:::check_required_fields(config = paired, schema = CONFIG_SCHEMA),
    "Paired experiments must have a pair parsing regex"
  )

  # organism_annotation_package is required only when annotating genes
  annotating <- valid_config
  annotating$analysis$annotate_genes <- TRUE
  expect_error(
    dapR:::check_required_fields(config = annotating, schema = CONFIG_SCHEMA),
    "Must specify an annotation package when annotate_genes is TRUE"
  )
  annotating$analysis$organism_annotation_package <- "org.Hs.eg.db"
  expect_null(dapR:::check_required_fields(config = annotating, schema = CONFIG_SCHEMA))
})

dep_schema <- list(
  list(
    field = "sample_parsing.re_batch",
    required = TRUE,
    dep = list(key = "experiment.batched", value = TRUE),
    type = "character",
    err = "batch regex needed"
  )
)
test_that("dep comparison is exact", {
  # Dep key missing, or holding a merely truthy non-identical value: not required
  expect_null(dapR:::check_required_fields(
    config = list(experiment = list(batched = FALSE)),
    schema = dep_schema
  ))
  expect_error(
    dapR:::check_required_fields(
      config = list(experiment = list(batched = TRUE)),
      schema = dep_schema
    ),
    "sample_parsing\\.re_batch.*batch regex needed"
  )
})

test_that("conditional field with wrong type is flagged even when dep is met", {
  expect_error(
    dapR:::check_required_fields(
      config = list(experiment = list(batched = TRUE), sample_parsing = list(re_batch = 42)),
      schema = dep_schema
    ),
    'sample_parsing\\.re_batch.*expected character, got numeric'
  )
})

test_that("all missing fields are reported together, not fail-fast", {
  config <- valid_config
  config$project$name <- NULL
  config$analysis$contrasts <- ""
  config$experiment$batched <- NULL

  err <- tryCatch(
    dapR:::check_required_fields(config = config, schema = CONFIG_SCHEMA),
    error = conditionMessage
  )
  expect_match(err, "Required fields found missing:", fixed = TRUE)
  expect_match(err, "project\\.name", perl = TRUE)
  expect_match(err, "analysis\\.contrasts", perl = TRUE)
  expect_match(err, "experiment\\.batched", perl = TRUE)
  # A present field is not reported
  expect_false(grepl("project\\.processor", err, perl = TRUE))
})
