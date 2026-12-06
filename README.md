# genRch

> Which exact rsIDs have published association evidence meeting the same
> p-value cutoff in two or more selected traits, and which studies contributed
> that evidence?

genRch is a small R package for teaching and exploratory research. It turns
GWAS Catalog records into comparable trait-by-variant counts, a heatmap, and
a shared-variant table that can be traced back to study accessions and
publication references. GWAS Catalog clients such as gwasrapidd retrieve
association records. genRch packages the downstream comparison so users can
apply the same rules to a retained snapshot or the current release.

## Set up in Positron

Open this folder in Positron, select R 4.6.1 for the locked development
environment, and run these commands in the R console:

```r
renv::restore()
install.packages(".", repos = NULL, type = "source")
```

R dependencies are tracked in DESCRIPTION and renv.lock. The same project
commands work in the VS Code integrated terminal via R.

## Compare traits

The bundled trait map selects type 1 diabetes mellitus, rheumatoid arthritis,
and systemic lupus erythematosus. Supply your own data frame with `trait_id`,
`trait_label`, and `include` to compare other traits.

```r
library(genRch)

trait_map <- read.delim(system.file("extdata", "traits.tsv", package = "genRch"))
ids <- trait_map$trait_id[trait_map$include]

import <- read_associations("path/to/associations.tsv", trait_map)
# For up-to-date data, use: import <- read_catalog_associations(trait_map)

evidence <- filter_associations(import$evidence, ids, p_max = 5e-8)
membership <- variant_membership(evidence)
shared <- shared_variants(evidence)
shared$summary
shared$evidence
overlap_counts(membership, ids)
plot_overlap(membership[membership$variant_id %in% shared$summary$variant_id, ], ids)
```

The live import downloads the full [GWAS Catalog release](https://www.ebi.ac.uk/gwas/docs/file-downloads/)
and records the retrieval time, URL, member name, and TSV checksum in
`import$source`. Use a retained TSV when you need to rerun the analysis against
identical input. See the [snapshot provenance](docs/snapshot-provenance.md) for
the recorded reference input and citation details.

## Interpret the results

Both inputs use exact ontology ID matching and an inclusive p-value cutoff.
The import audit records excluded rows and reasons. Overlap counts each
trait–rsID pair once, even when multiple studies reported it. The shared
summary lists contributing study accessions, and the accompanying evidence
keeps every qualifying record, including its PubMed ID and source URL when
available. See the [data contract](docs/data-contract.md) for eligibility rules.

Shared rsIDs are exploratory leads. Linkage disequilibrium, overlapping
cohorts, and differences in ascertainment can influence apparent overlap.
The same rsID can also have different effect alleles or directions across
studies. A blank heatmap cell means the selected input contained no qualifying
record for that trait and variant under the applied rules.

## Development

Run `testthat::test_local()` from the project root. Use
`roxygen2::roxygenise()` after editing function documentation.

## Reproduce the demo (autoimmune comparison)

See the [demo commands and recorded results](docs/demo-results.md) for the
pinned and current-release workflows.

