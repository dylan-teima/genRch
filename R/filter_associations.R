#' Filter evidence by traits and p-value
#'
#' @param x Normalized evidence data frame.
#' @param traits Character vector of distinct trait IDs.
#' @param p_max One finite numeric value in (0, 1]. The threshold is inclusive.
#' @return Evidence rows for the selected traits with p-values at or below
#'   `p_max`, in input order.
#' @export
filter_associations <- function(x, traits, p_max = 5e-8) {
  validate_associations(x)
  check_trait_ids(traits)
  if (!is.numeric(p_max) || length(p_max) != 1L || !is.finite(p_max) ||
      p_max <= 0 || p_max > 1) {
    stop("p_max must be one finite numeric value in (0, 1].", call. = FALSE)
  }
  x[x$trait_id %in% traits & x$p_value <= p_max, , drop = FALSE]
}
