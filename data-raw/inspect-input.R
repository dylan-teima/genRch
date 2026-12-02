# Inspect an extracted, locally-saved association table without modifying it.
# Run from the genRch project root.
source_file <- file.choose() # select the table extracted from ZIP download

read_preview <- function(path, n) {
  read.delim(
    file = path,
    header = TRUE,
    sep = "\t",
    nrows = n,
    colClasses = "character",
    check.names = FALSE,
    quote = "",
    comment.char = "",
    na.strings = character(),
    fill = FALSE
  )
}


# Read column names without loading the full dataset.
header_only <- read_preview(source_file, 0L)
headers <- names(header_only)
print(headers)
cat("Number of columns:", length(headers), "\n")

# These are proposed required source fields for the first importer.
# Optional publication and annotation fields are inspected separately.
required <- c("SNPS", "P-VALUE", "MAPPED_TRAIT_URI", "STUDY ACCESSION")
missing_required <- setdiff(required, headers)

if (length(missing_required) > 0L) {
  stop(
    "Required headers missing: ",
    paste(missing_required, collapse = ", "),
    ". Check the selected download and exact header spelling."
  )
}

preview <- read_preview(source_file, 10L)
fields_to_inspect <- c(
  required, "SNP_ID_CURRENT", "MAPPED_TRAIT", "DISEASE/TRAIT",
  "PUBMEDID", "LINK", "REPORTED GENE(S)", "MAPPED_GENE",
  "MAPPED GENE(S)"
)
print(preview[, intersect(fields_to_inspect, headers), drop = FALSE])

# Record exactly what was observed, preserving source header spelling.
dir.create("planning", showWarnings = FALSE)
writeLines(headers, "planning/source-headers.txt")
writeLines(
  capture.output(sessionInfo()),
  "planning/input-inspection-session.txt"
)



