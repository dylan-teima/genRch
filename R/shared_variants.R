#' Summarize shared variants and their evidence
#'
#' @param x Normalized evidence data frame, typically after significance filtering.
#' @param min_traits Minimum number of distinct traits, an integer of at least two.
#' @return A list of `summary` (`variant_id` and `n_traits`) and
#'   `evidence` (every input evidence row for the reported variants).
#' @export
shared_variants <- function(x, min_traits = 2L) {
  if (!is.numeric(min_traits) || length(min_traits) != 1L ||
      !is.finite(min_traits) || min_traits < 2 || min_traits != floor(min_traits)) {
    stop("min_traits must be one integer of at least two.", call. = FALSE)
  }
  membership <- variant_membership(x)
  counts <- table(membership$variant_id)
  counts <- counts[counts >= min_traits]
  ids <- sort(as.character(names(counts)), method = "radix")
  list(
    summary = data.frame(variant_id = ids, n_traits = as.integer(counts[ids])),
    evidence = x[x$variant_id %in% ids, , drop = FALSE]
  )
}
