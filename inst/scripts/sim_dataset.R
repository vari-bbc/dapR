# CREATE example dataset for documentation and some testing
# limpas simProteinDataSet produces the data.
# Two blanks are simulated using the row minimums, with an offset of 10 and 5.
# 5 random points in each blank are set to NA
# Data is given two Batches B1 and B2
# PD dataset column names are given ", " separators between sample, group and batch fields

library("collapse")
library("data.table")
set.seed(42)

# SIM
n_per_group <- 6
elist <- limpa::simProteinDataSet(
  n.peptides = 1000,
  n.group = 4,
  samples.per.group = n_per_group,
  prop.de = 0.6,
  fc = 12,
  prop.missing = 0.3
)

# BLANKS
b1 <- matrixStats::rowMins(elist$E, na.rm = TRUE) - 10
b2 <- matrixStats::rowMins(elist$E, na.rm = TRUE) - 5
na_idx1 <- sample(seq(nrow(elist$E)), size = 5)
na_idx2 <- sample(seq(nrow(elist$E)), size = 5)
b1[na_idx1] <- NA
b2[na_idx2] <- NA

elist$E <- 2^elist$E
elist$E <- round(elist$E, 3)

blanks <- matrix(c(b1, b2), nrow = nrow(elist$E))
blank_names <- paste0("S", 25:26)
colnames(blanks) <- blank_names
elist$E <- cbind(elist$E, blanks)

# replace Group numbers with letters and add batches, blanks
elist$targets$Group <- LETTERS[elist$targets$Group]
batch_names <- paste0("Batch", 1:2)
elist$targets["Batch"] <- rep(batch_names, each = n_per_group / 2)

blank_targets <- data.frame(
  Group = c("PB", "PB"),
  Batch = batch_names,
  row.names = blank_names
)
elist$targets <- rbind(elist$targets, blank_targets)


# Convert elist elements to tidy dataset
mat <- as.data.table(elist$E, keep.rownames = "PrecursorId")
d <- pivot(
  mat,
  how = "longer",
  id = "PrecursorId",
  names = list(variable = "SampleId")
)

targets <- as.data.table(elist$targets, keep.rownames = "SampleId")
d <- join(d, targets, on = "SampleId")

proteins <- as.data.table(elist$genes, keep.rownames = "PrecursorId")
proteins[["DEStatus"]] <- NULL
proteins[["Genes"]] <- gsub("Protein", "Gene", proteins[["Protein"]])
d <- join(d, proteins, on = "PrecursorId")

d[,
  "R.FileName" := do.call(paste, c(.SD, sep = "_")),
  .SDcols = c("SampleId", "Group", "Batch")
]
d[["EG.Qvalue"]] <- 0

keep <- c(
  "R.FileName",
  "Group",
  "PrecursorId",
  "Protein",
  "Genes",
  "EG.Qvalue",
  "value"
)
spectronaut <- get_vars(d, keep)

setnames(
  spectronaut,
  c("value", "PrecursorId", "Protein", "Genes", "Group"),
  c(
    "EG.TotalQuantity (Settings)",
    "EG.PrecursorId",
    "PG.ProteinAccessions",
    "PG.Genes",
    "R.Condition"
  )
)
fwrite(spectronaut, file = "../extdata/spectronaut.tsv", sep = "\t")

# create the Proteome discover dataset
keep <- c("R.FileName", "PrecursorId", "Protein", "EG.Qvalue", "value")
pd <- pivot(
  get_vars(d, keep),
  how = "wider",
  ids = c("PrecursorId", "Protein", "EG.Qvalue"),
  names = "R.FileName"
)
setnames(
  pd,
  c("PrecursorId", "Protein", "EG.Qvalue"),
  c("Annotated Sequence", "Protein Accessions", "q-Value")
)

sample_colnames <- grepl("S[[:digit:]]", colnames(pd))
colnames(pd)[sample_colnames] <- paste0(
  "Abundance: ",
  colnames(pd)[sample_colnames]
) |>
  gsub("_", ", ", x = _, fixed = TRUE)

writexl::write_xlsx(pd, path = "../extdata/pd.xlsx")

test_spec <- limpa::readSpectronaut(
  "../extdata/spectronaut.tsv",
  feature.column = "EG.PrecursorId"
)
test_pd <- readxl::read_xlsx("../extdata/pd.xlsx")
