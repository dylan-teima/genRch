test_that("TSV import retains literal input and source order", {
  result <- fixture_import()
  x <- result$evidence
  expect_equal(nrow(x), 7L)
  expect_identical(x$source_row, 1:7)
  expect_identical(x$record_id, paste0("synthetic_associations.tsv:", 1:7))
  expect_identical(x$current_variant_raw[c(1, 7)], c("101", "404"))
  expect_identical(x$p_value_raw[c(1, 7)], c("1e-9", "5e-8"))
  expect_identical(x$mapped_gene_raw, rep("", 7))
  expect_true(all(is.na(x$pubmed_id)))
  expect_equal(nrow(result$audit), 0L)
  expect_identical(validate_associations(x), x)

  map <- fixture_traits()
  map$include[1] <- "FALSE"
  subset <- read_associations(test_path("fixtures", "synthetic_associations.tsv"), map)
  expect_identical(subset$audit$source_row, c(1L, 2L, 4L))
  expect_true(all(subset$audit$reason == "trait_not_selected"))
})

test_that("the importer audits one reason and retains raw values", {
  trait <- "https://example.invalid/TEST_0000001"
  selected <- c(trait, trait, trait, trait, "", paste(trait, trait, sep = ", "),
                "missing-uri-prefix", rep(trait, 8))
  raw <- data.frame(
    SNPS = c(" RS11 ", "rs11", "rs11", "rs11; rs12", "bad", rep("rs11", 5),
             "", rep("rs11", 4)),
    SNP_ID_CURRENT = c("12", "12", "junk", rep("", 12)),
    MERGED = c("1", "0", rep("", 13)),
    `P-VALUE` = c(rep("1e-9", 7), "<1e-9", "0", "1e-400",
                  "1e-9", "NR", "2", "1e-9", "1e-9"),
    MAPPED_TRAIT_URI = selected,
    `STUDY ACCESSION` = c(rep("SYNTH", 13), "", "SYNTH"),
    check.names = FALSE
  )
  path <- withr::local_tempfile()
  utils::write.table(raw, path, sep = "\t", quote = FALSE, row.names = FALSE)
  result <- read_associations(path, fixture_traits())
  expect_identical(result$evidence$variant_id, c("rs12", "rs11"))
  expect_identical(result$evidence$variant_raw, c(" RS11 ", "rs11"))
  expect_identical(result$evidence$source_row, c(1L, 15L))
  expect_true(all(is.na(result$evidence$mapped_gene_raw)))
  expect_identical(result$audit$source_row, 2:14)
  expect_identical(result$audit$reason, c(
    "conflicting_variant", "invalid_current_variant", "unsupported_variant",
    "missing_trait", "ambiguous_trait", "invalid_trait", "invalid_p_value",
    "zero_or_underflow_p_value", "zero_or_underflow_p_value", "missing_variant",
    "missing_p_value", "invalid_p_value", "missing_study"
  ))
  expect_identical(result$audit$p_value_raw[7], "<1e-9")
})

test_that("bad structure stops early and header-only inputs are typed", {
  path <- withr::local_tempfile()
  header <- "SNPS\tP-VALUE\tMAPPED_TRAIT_URI\tSTUDY ACCESSION"
  map <- fixture_traits()
  writeLines(header, path)
  header_only <- read_associations(path, map)
  expect_equal(nrow(header_only$evidence), 0L)
  expect_identical(header_only$evidence$source_row, integer())
  expect_identical(header_only$evidence$p_value, numeric())
  expect_identical(validate_associations(header_only$evidence), header_only$evidence)
  writeLines(c(header, "rs1\t1e-9\tno-study-column"), path)
  expect_error(read_associations(path, map), "number of fields at data row 1")
  writeLines(paste(header, "SNPS", sep = "\t"), path)
  expect_error(read_associations(path, map), "duplicate")
  writeLines("SNPS", path)
  expect_error(read_associations(path, map), "Required headers missing: P-VALUE")
  expect_error(read_associations(path, rbind(map, map[1, ])), "Trait IDs")
  map$include[1] <- "maybe"
  expect_error(read_associations(path, map), "include values")
})
