#' Read local GWAS Catalog associations
#'
#' Reads a UTF-8, tab-separated association table in chunks. Malformed
#' file structure stops the import. For excluded records, `audit` gives
#' the first applicable reason and the input fields used to make the decision.
#' Significance filtering is performed separately by [filter_associations()].
#'
#' @param path Path to an extracted, headered GWAS Catalog TSV.
#' @param trait_map Data frame with unique character `trait_id`, character
#'   `trait_label`, and an `include` column of logical values or the strings
#'   `TRUE` and `FALSE`. A `selection_note` column can document scope.
#' @return A list with `evidence` and `audit` data frames. `source_row`
#'   counts data rows starting at 1, independently of exclusions.
#' @export
read_associations <- function(path, trait_map) {
  if (!is.character(path) || length(path) != 1L || is.na(path) ||
      !file.exists(path) || dir.exists(path)) {
    stop("path must identify an existing association TSV file.", call. = FALSE)
  }
  traits <- selected_traits(trait_map)
  columns <- c(
    variant_raw = "SNPS", current_variant_raw = "SNP_ID_CURRENT",
    merged_raw = "MERGED", p_value_raw = "P-VALUE",
    trait_raw = "MAPPED_TRAIT_URI", study_raw = "STUDY ACCESSION",
    pubmed_id = "PUBMEDID", source_url = "LINK",
    reported_gene_raw = "REPORTED GENE(S)", mapped_gene_raw = "MAPPED_GENE"
  )
  con <- file(path, open = "rb")
  on.exit(close(con), add = TRUE)

  header_line <- readLines(con, n = 1L, warn = FALSE, encoding = "UTF-8")
  if (!length(header_line) || !validUTF8(header_line)) {
    stop("Expected a UTF-8 association TSV header.", call. = FALSE)
  }
  header <- split_tsv(sub("^\ufeff", "", header_line))[[1L]]
  if (anyDuplicated(header) || any(!nzchar(header))) {
    stop("Association TSV header contains duplicate or empty names.", call. = FALSE)
  }
  required <- c("SNPS", "P-VALUE", "MAPPED_TRAIT_URI", "STUDY ACCESSION")
  missing <- setdiff(required, header)
  if (length(missing)) {
    stop("Required headers missing: ", paste(missing, collapse = ", "), call. = FALSE)
  }
  indices <- match(columns, header)
  names(indices) <- names(columns)

  evidence <- audit <- list()
  source_file <- basename(path)
  offset <- 0L
  repeat {
    lines <- readLines(con, n = 10000L, warn = FALSE, encoding = "UTF-8")
    if (!length(lines)) break
    source_row <- offset + seq_along(lines)
    if (any(!validUTF8(lines))) {
      stop("Invalid UTF-8 at data row ", source_row[which(!validUTF8(lines))[1L]],
           ".", call. = FALSE)
    }
    fields <- split_tsv(lines)
    bad <- which(lengths(fields) != length(header))
    if (length(bad)) {
      stop("Wrong number of fields at data row ", source_row[bad[1L]],
           ".", call. = FALSE)
    }
    raw <- as.data.frame(lapply(indices, function(i) {
      if (is.na(i)) return(rep(NA_character_, length(lines)))
      vapply(fields, `[[`, character(1), i, USE.NAMES = FALSE)
    }))
    chunk <- classify_associations(raw, traits, source_file, source_row)
    evidence[[length(evidence) + 1L]] <- chunk$evidence
    audit[[length(audit) + 1L]] <- chunk$audit
    offset <- offset + length(lines)
  }
  if (!length(evidence)) {
    raw <- as.data.frame(lapply(indices, function(i) character()))
    return(classify_associations(raw, traits, source_file, integer()))
  }
  list(evidence = do.call(rbind, evidence), audit = do.call(rbind, audit))
}

# A sentinel makes strsplit() preserve empty fields at the end of a line.
split_tsv <- function(lines) {
  fields <- strsplit(paste0(lines, "\t."), "\t", fixed = TRUE)
  lapply(fields, function(row) row[-length(row)])
}

selected_traits <- function(trait_map) {
  fields <- c("trait_id", "trait_label", "include")
  if (!is.data.frame(trait_map) || !all(fields %in% names(trait_map)) ||
      anyDuplicated(names(trait_map))) {
    stop("trait_map needs trait_id, trait_label, and include columns.", call. = FALSE)
  }
  check_trait_ids(trait_map$trait_id)
  if (!is.character(trait_map$trait_label) || any(absent_value(trait_map$trait_label))) {
    stop("trait_map needs nonempty character trait_label values.", call. = FALSE)
  }
  include <- trait_map$include
  if (is.character(include) && all(include %in% c("TRUE", "FALSE"))) {
    include <- include == "TRUE"
  }
  if (!is.logical(include) || anyNA(include)) {
    stop("trait_map include values must be TRUE or FALSE.", call. = FALSE)
  }
  trait_map[include, fields, drop = FALSE]
}

absent_value <- function(x) {
  is.na(x) | trimws(x) %in% c("", "NA", "NR")
}

classify_associations <- function(raw, traits, source_file, source_row) {
  n <- length(source_row)
  # Each condition fills only unclassified rows to preserve audit precedence.
  reason <- rep(NA_character_, n)
  mark <- function(condition, label) {
    reason[which(is.na(reason) & condition)] <<- label
  }

  trait_uri <- trimws(raw$trait_raw)
  trait_id <- sub("^.*/", "", trait_uri)
  trait_index <- match(trait_id, traits$trait_id)
  mark(absent_value(trait_uri), "missing_trait")
  mark(grepl(",", trait_uri, fixed = TRUE), "ambiguous_trait")
  uri_pattern <- "^https?://[^/[:space:]?#]+/([^/[:space:]?#]+/)*[^/[:space:]?#]+$"
  mark(!grepl(uri_pattern, trait_uri), "invalid_trait")
  mark(is.na(trait_index), "trait_not_selected")

  reported <- tolower(trimws(raw$variant_raw))
  current <- sub("^([0-9]+)$", "rs\\1", tolower(trimws(raw$current_variant_raw)))
  has_current <- !absent_value(raw$current_variant_raw)
  mark(absent_value(raw$variant_raw), "missing_variant")
  mark(!grepl("^rs[1-9][0-9]*$", reported), "unsupported_variant")
  mark(has_current & !grepl("^rs[1-9][0-9]*$", current), "invalid_current_variant")
  merged <- trimws(raw$merged_raw) %in% "1"
  mark(has_current & current != reported & !merged, "conflicting_variant")
  variant_id <- reported
  variant_id[has_current] <- current[has_current]

  p_text <- trimws(raw$p_value_raw)
  decimal <- "^\\+?([0-9]+(\\.[0-9]*)?|\\.[0-9]+)([eE][+-]?[0-9]+)?$"
  p_value <- suppressWarnings(as.numeric(p_text))
  mark(absent_value(p_text), "missing_p_value")
  mark(!grepl(decimal, p_text) | !is.finite(p_value) | p_value > 1, "invalid_p_value")
  mark(p_value == 0, "zero_or_underflow_p_value")
  mark(absent_value(raw$study_raw), "missing_study")

  identity <- data.frame(
    record_id = if (n) paste0(source_file, ":", source_row) else character(),
    source_file = rep(source_file, n), source_row = source_row
  )
  raw_fields <- c("trait_raw", "variant_raw", "current_variant_raw", "merged_raw",
                  "p_value_raw")
  pubmed_id <- raw$pubmed_id
  source_url <- raw$source_url
  pubmed_id[absent_value(pubmed_id)] <- NA_character_
  source_url[absent_value(source_url)] <- NA_character_
  evidence <- data.frame(
    identity, trait_id = trait_id, trait_label = traits$trait_label[trait_index],
    variant_id = variant_id, p_value = p_value, raw[raw_fields],
    study_id = trimws(raw$study_raw), pubmed_id = pubmed_id, source_url = source_url,
    raw[c("reported_gene_raw", "mapped_gene_raw")]
  )
  audit <- data.frame(identity, reason = reason, raw[c(raw_fields, "study_raw")])
  keep <- is.na(reason)
  list(evidence = evidence[keep, , drop = FALSE], audit = audit[!keep, , drop = FALSE])
}
