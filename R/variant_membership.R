#' Find distinct trait and variant pairs
#'
#' @param x Normalized evidence data frame, typically after significance filtering.
#' @return A data frame with distinct `trait_id` and `variant_id` pairs,
#'   sorted by trait and variant identifier.
#' @export
variant_membership <- function(x) {
  validate_associations(x)
  pairs <- unique(x[c("trait_id", "variant_id")])
  pairs <- pairs[order(pairs$trait_id, pairs$variant_id, method = "radix"), , drop = FALSE]
  rownames(pairs) <- NULL
  pairs
}

membership_by_trait <- function(membership, traits) {
  check_trait_ids(traits)
  if (!is.data.frame(membership) ||
      !all(c("trait_id", "variant_id") %in% names(membership)) ||
      !is.character(membership$trait_id) || any(absent_value(membership$trait_id)) ||
      !is.character(membership$variant_id) ||
      !all(grepl("^rs[1-9][0-9]*$", membership$variant_id))) {
    stop("membership needs character trait IDs and normalized variant IDs.", call. = FALSE)
  }
  lapply(split(membership$variant_id, factor(membership$trait_id, levels = traits)), unique)
}
