test_that("the heatmap encodes membership and keeps requested zero-count traits", {
  ids <- c(fixture_traits()$trait_id, "TEST_zero")
  membership <- variant_membership(filter_associations(fixture_import()$evidence, ids))
  plot <- plot_overlap(membership, ids)
  expect_identical(plot$data$variant_id, rep(c("rs101", "rs202", "rs404"), 4))
  expect_identical(as.integer(plot$data$qualifies), c(2L, 2L, 1L, 2L, 1L, 1L,
                                                    1L, 2L, 2L, 1L, 1L, 1L))
  expect_identical(ggplot2::ggplot_build(plot)$layout$panel_params[[1]]$y$get_limits(),
                   rev(ids))
  empty <- plot_overlap(membership[FALSE, ], ids)
  expect_identical(empty$labels$subtitle, "No qualifying associations in this snapshot")
  expect_identical(ggplot2::ggplot_build(empty)$layout$panel_params[[1]]$y$get_limits(),
                   rev(ids))
  expect_no_error(ggplot2::ggplot_build(plot_overlap(membership, character())))
})
