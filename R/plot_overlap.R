#' Plot a binary trait by variant heatmap
#'
#' @param membership Data frame of trait and variant pairs.
#' @param traits Distinct trait IDs in the desired top-to-bottom order.
#' @param trait_labels Display labels in the same order as `traits`.
#' @return A ggplot object with a row for every requested trait. Variant
#'   tick labels are omitted when there are more than 40 variants.
#' @importFrom rlang .data
#' @export
plot_overlap <- function(membership, traits, trait_labels = traits) {
  sets <- membership_by_trait(membership, traits)
  if (!is.character(trait_labels) || length(trait_labels) != length(traits) ||
      anyNA(trait_labels) || any(!nzchar(trimws(trait_labels)))) {
    stop("Provide one nonempty display label per trait.", call. = FALSE)
  }
  variants <- sort(unique(as.character(unlist(sets, use.names = FALSE))), method = "radix")
  grid <- expand.grid(
    variant_id = variants, trait_id = unname(traits),
    KEEP.OUT.ATTRS = FALSE, stringsAsFactors = FALSE
  )
  grid$qualifies <- as.logical(unlist(lapply(sets, function(ids) variants %in% ids),
                                      use.names = FALSE))
  grid$qualifies <- factor(grid$qualifies, levels = c(FALSE, TRUE),
                           labels = c("No qualifying association", "Qualifying association"))
  y_scale <- ggplot2::scale_y_discrete(
    limits = if (length(traits)) rev(traits),
    labels = if (length(traits)) rev(trait_labels), drop = FALSE
  )
  plot <- ggplot2::ggplot(grid) + y_scale +
    ggplot2::labs(x = "Variant ID", y = NULL, fill = NULL) +
    ggplot2::theme_minimal() +
    ggplot2::theme(
      legend.position = "bottom",
      axis.text.x = ggplot2::element_text(angle = 60, hjust = 1),
      panel.grid = ggplot2::element_blank()
    )
  if (!length(variants)) {
    empty_axis <- data.frame(trait_id = unname(traits))
    return(plot + ggplot2::geom_blank(data = empty_axis,
                                     ggplot2::aes(x = 0, y = .data$trait_id)) +
             ggplot2::scale_x_continuous(breaks = NULL) +
             ggplot2::labs(subtitle = "No qualifying associations in this snapshot"))
  }
  plot + ggplot2::geom_tile(ggplot2::aes(x = .data$variant_id, y = .data$trait_id,
                                       fill = .data$qualifies)) +
    ggplot2::scale_x_discrete(limits = variants, breaks = if (length(variants) <= 40L) variants) +
    ggplot2::scale_fill_manual(values = c("#E5E7EB", "#176B68"), drop = FALSE)
}
