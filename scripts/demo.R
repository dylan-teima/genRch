# Run from the repository root after installing genRch.
args <- commandArgs(trailingOnly = TRUE)
if (length(args) < 1L || length(args) > 3L) {
  stop("Usage: Rscript scripts/demo.R <associations.tsv> [output_dir] [p_max]",
       call. = FALSE)
}
input <- args[[1L]]
output <- path.expand(if (length(args) >= 2L) args[[2L]] else "outputs")
p_max <- if (length(args) == 3L) suppressWarnings(as.numeric(args[[3L]])) else 5e-8

if (file.exists(output)) {
  stop("Choose a new output directory. This path already exists: ", output, call. = FALSE)
}

library(genRch)
trait_map <- utils::read.delim(
  system.file("extdata", "traits.tsv", package = "genRch", mustWork = TRUE),
  colClasses = "character", quote = "", comment.char = "", na.strings = NULL
)
active <- trait_map[trait_map$include == "TRUE", ]
traits <- active$trait_id

import <- read_associations(input, trait_map)
filtered <- filter_associations(import$evidence, traits, p_max)
membership <- variant_membership(filtered)
shared <- shared_variants(filtered)
counts <- overlap_counts(membership, traits)
shared_membership <- membership[membership$variant_id %in% shared$summary$variant_id, ]
plot <- plot_overlap(shared_membership, traits, active$trait_label)
if (nrow(membership) && !nrow(shared_membership)) {
  plot <- plot + ggplot2::labs(subtitle = "No variants shared by two or more selected traits")
} else if (nrow(shared_membership)) {
  plot <- plot + ggplot2::labs(
    title = "Variants shared by at least two selected traits",
    subtitle = sprintf("%d variants at p ≤ %s", nrow(shared$summary), format(p_max))
  )
}
excluded <- as.data.frame(table(import$audit$reason), stringsAsFactors = FALSE)
names(excluded) <- c("reason", "n_rows")
run <- data.frame(
  source_file = basename(input), source_md5 = unname(tools::md5sum(input)),
  p_max = p_max, input_rows = nrow(import$evidence) + nrow(import$audit),
  excluded_at_import = nrow(import$audit), accepted_at_import = nrow(import$evidence),
  above_threshold = nrow(import$evidence) - nrow(filtered), qualifying_rows = nrow(filtered),
  memberships = nrow(membership), distinct_variants = length(unique(membership$variant_id)),
  shared_variants = nrow(shared$summary)
)

save_demo <- function(output) {
  parent <- dirname(output)
  dir.create(parent, recursive = TRUE, showWarnings = FALSE)
  stage <- tempfile(".genrch-demo-", tmpdir = parent)
  if (!dir.create(stage, showWarnings = FALSE)) {
    stop("Cannot create a staging directory in ", parent, call. = FALSE)
  }
  on.exit(unlink(stage, recursive = TRUE), add = TRUE)

  write_tsv <- function(x, name) {
    path <- file.path(stage, name)
    con <- if (endsWith(name, ".gz")) gzfile(path, "wt", encoding = "UTF-8") else
      file(path, "wt", encoding = "UTF-8")
    on.exit(close(con), add = TRUE)
    utils::write.table(x, con, sep = "\t", na = "",
                       row.names = FALSE, qmethod = "double")
  }
  write_tsv(trait_map, "traits.tsv")
  write_tsv(run, "run_summary.tsv")
  write_tsv(excluded, "exclusions_by_reason.tsv")
  write_tsv(import$audit, "excluded_records.tsv.gz")
  write_tsv(counts$trait_totals, "trait_totals.tsv")
  write_tsv(counts$pairwise, "overlap_counts.tsv")
  write_tsv(shared$summary, "shared_variants.tsv")
  write_tsv(shared$evidence, "shared_variant_evidence.tsv")
  ggplot2::ggsave(file.path(stage, "trait_variant_heatmap.png"), plot,
                  width = 12, height = max(3.5, 1.8 + 0.5 * length(traits)), dpi = 240)
  writeLines(capture.output(sessionInfo()), file.path(stage, "session_info.txt"))

  if (file.exists(output) || !file.rename(stage, output)) {
    stop("Could not publish the results to a new directory at ", output, call. = FALSE)
  }
}
save_demo(output)
print(run, row.names = FALSE)
