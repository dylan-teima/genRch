#' Count variants per trait and per pair of traits
#'
#' @param membership Data frame of trait and variant pairs.
#' @param traits Distinct trait IDs in the desired output order.
#' @return A list of `trait_totals` (`trait_id`, `n_variants`) and
#'   `pairwise` (`trait_a`, `trait_b`, `n_shared`) data frames. Each
#'   unordered pair occurs once. Requested traits with no records have zero counts.
#' @export
overlap_counts <- function(membership, traits) {
  sets <- membership_by_trait(membership, traits)
  pairs <- if (length(traits) >= 2L) utils::combn(seq_along(traits), 2L) else
    matrix(integer(), nrow = 2L)
  pair_counts <- vapply(seq_len(ncol(pairs)), function(i) {
    length(intersect(sets[[pairs[1L, i]]], sets[[pairs[2L, i]]]))
  }, integer(1))
  list(
    trait_totals = data.frame(trait_id = unname(traits), n_variants = lengths(sets),
                              row.names = NULL),
    pairwise = data.frame(trait_a = unname(traits[pairs[1L, ]]),
                          trait_b = unname(traits[pairs[2L, ]]), n_shared = pair_counts)
  )
}
