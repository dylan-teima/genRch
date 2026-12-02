test_that("the fixture workflow preserves evidence while counting variants once", {
  ids <- fixture_traits()$trait_id
  filtered <- filter_associations(fixture_import()$evidence, ids)
  membership <- variant_membership(filtered)
  expect_identical(membership, data.frame(
    trait_id = ids[c(1, 1, 2, 3, 3)],
    variant_id = c("rs101", "rs202", "rs101", "rs202", "rs404")
  ))
  expect_identical(variant_membership(filtered[6:1, ]), membership)
  shared <- shared_variants(filtered)
  expect_identical(shared$summary, data.frame(
    variant_id = c("rs101", "rs202"), n_traits = c(2L, 2L)
  ))
  expect_identical(shared$evidence, filtered[1:5, ])
  expect_identical(shared_variants(filtered, 3)$summary,
                   data.frame(variant_id = character(), n_traits = integer()))
  expect_error(shared_variants(filtered, 1), "at least two")

  counts <- overlap_counts(membership, ids)
  expect_identical(counts$trait_totals$n_variants, c(2L, 1L, 2L))
  expect_identical(counts$pairwise$n_shared, c(1L, 1L, 0L))
  expect_identical(overlap_counts(rbind(membership, membership), ids), counts)
  extra <- overlap_counts(membership, c("TEST_zero", ids))
  expect_identical(extra$trait_totals$n_variants, c(0L, 2L, 1L, 2L))
  expect_identical(extra$pairwise$n_shared, c(0L, 0L, 0L, 1L, 1L, 0L))
  expect_equal(nrow(overlap_counts(membership, ids[1])$pairwise), 0L)
})
