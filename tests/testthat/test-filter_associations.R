test_that("filtering is inclusive and keeps original evidence records", {
  x <- fixture_import()$evidence
  ids <- fixture_traits()$trait_id
  y <- filter_associations(x, ids)
  expect_identical(y, x[c(1:5, 7), , drop = FALSE])
  expect_identical(filter_associations(x, ids[[1]])$source_row, c(1L, 2L, 4L))
  expect_equal(nrow(filter_associations(x, ids, 1e-10)), 0L)
  for (bad in list(NULL, NA_real_, Inf, NaN, 0, -5e-8, 1.1, "5e-8", c(0.1, 0.2))) {
    expect_error(filter_associations(x, ids, bad), "p_max")
  }
  expect_error(filter_associations(x, c(ids[1], ids[1])), "Trait IDs")
  expect_error(validate_associations(x[-1]), "columns missing")
  x$p_value <- x$p_value_raw
  expect_error(validate_associations(x), "incorrect types")
})
