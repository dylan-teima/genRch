#' Validate a normalized association table
#'
#' Checks the required column types, record identity, normalized variant IDs,
#' and p-value range. Extra columns and correctly typed empty tables are allowed.
#'
#' @param x Evidence data frame returned by [read_associations()].
#' @return The evidence data frame, invisibly. Invalid inputs raise an error.
#' @export
validate_associations <- function(x) {
  text <- c(
    "record_id", "source_file", "trait_id", "trait_label", "variant_id",
    "trait_raw", "variant_raw", "current_variant_raw", "merged_raw",
    "p_value_raw", "study_id", "pubmed_id", "source_url",
    "reported_gene_raw", "mapped_gene_raw"
  )
  required <- c(text, "source_row", "p_value")
  if (!is.data.frame(x) || anyDuplicated(names(x))) {
    stop("Evidence must be a data frame with unique column names.", call. = FALSE)
  }
  missing <- setdiff(required, names(x))
  if (length(missing)) {
    stop("Evidence columns missing: ", paste(missing, collapse = ", "), call. = FALSE)
  }
  if (!all(vapply(x[text], is.character, logical(1))) ||
      !is.integer(x$source_row) || !is.numeric(x$p_value)) {
    stop("Evidence columns have incorrect types.", call. = FALSE)
  }
  identifiers <- c("record_id", "source_file", "trait_id", "trait_label", "study_id",
                   "trait_raw", "variant_raw", "p_value_raw")
  if (any(vapply(x[identifiers], function(col) any(absent_value(col)), logical(1))) ||
      anyDuplicated(x$record_id) || anyNA(x$source_row) || any(x$source_row < 1L)) {
    stop("Evidence needs unique record IDs, positive source rows, and nonempty identifiers.",
         call. = FALSE)
  }
  if (!all(grepl("^rs[1-9][0-9]*$", x$variant_id))) {
    stop("Evidence variant_id values must be normalized rsIDs.", call. = FALSE)
  }
  if (any(!is.finite(x$p_value) | x$p_value <= 0 | x$p_value > 1)) {
    stop("Evidence p_value values must be finite and in (0, 1].", call. = FALSE)
  }
  invisible(x)
}

check_trait_ids <- function(traits) {
  if (!is.character(traits) || any(absent_value(traits)) ||
      any(traits != trimws(traits)) || anyDuplicated(traits)) {
    stop("Trait IDs must be unique, nonempty character values without outer whitespace.",
         call. = FALSE)
  }
}
