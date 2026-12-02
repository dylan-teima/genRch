# genRch

## Working question

> Which unique variant identifiers have published association evidence
> meeting a specified p-value threshold in at least two selected traits
> within a fixed GWAS Catalog snapshot?

## Scope

genRch compares exact variant identifiers across user-selected traits using
local, ontology-annotated GWAS Catalog association tables. The demonstration
configuration selects type 1 diabetes mellitus, rheumatoid arthritis, and
systemic lupus erythematosus.

The default threshold is inclusive at `5e-8`. Overlap counts use distinct
trait–variant pairs. Shared-variant results retain each qualifying source
record and its references. The results describe published association evidence
in the selected snapshot and can help identify patterns for further study.

## Install and run

From the repository root, restore the development environment and install the
local package.

```sh
R -q -e 'renv::restore()'
R -q -e 'install.packages(".", repos = NULL, type = "source")'
Rscript scripts/demo.R /path/to/gwas-catalog-download-associations-alt-full.tsv
```

The demo uses a locally extracted TSV. See the [snapshot provenance](data-raw/snapshot-provenance.md)
for the download format and checksums. The script writes trait totals, pairwise
counts, shared variants and source evidence, the compressed import audit, a
heatmap of shared variants, and run metadata to `outputs/`. An optional second
argument changes the output directory and an optional third changes the
threshold. Choose a new output directory for each run to preserve earlier results.

## Use other traits

Supply a data frame with `trait_id`, `trait_label`, and `include` to
`read_associations()`. The bundled [trait configuration](inst/extdata/traits.tsv)
shows the format. The [data contract](planning/data-contract-v1.md) describes
the supported input, exact ID matching, and the distinction between import
exclusions and threshold filtering.

```r
import <- genRch::read_associations(path, trait_map)
evidence <- genRch::filter_associations(import$evidence, selected_ids)
membership <- genRch::variant_membership(evidence)
genRch::overlap_counts(membership, selected_ids)
genRch::shared_variants(evidence)
```

## Develop and test

Run `R -q -e 'testthat::test_local()'` from the repository root. Use
`roxygen2::roxygenise()` after editing function documentation. The
[synthetic reference results](planning/data-contract-v1.md#synthetic-reference-results)
give the hand-calculated counts used by the tests.
See the [milestone validation](planning/milestone-2-validation.md) for the
real-data results and checks.
