# Milestone 2 validation

The demonstration used the [local GWAS Catalog snapshot](../data-raw/snapshot-provenance.md), the [three exact trait IDs](../inst/extdata/traits.tsv), and the inclusive threshold `5e-8`. Reproduce the run using the [README](../README.md#install-and-run).

## Input reconciliation

| Stage | Rows or variants |
| --- | ---: |
| Source association rows | 1,205,644 |
| Excluded at import | 1,200,330 |
| Accepted at import | 5,314 |
| Accepted records above the threshold | 923 |
| Qualifying evidence rows | 4,391 |
| Unique trait–variant memberships | 3,344 |
| Distinct qualifying variants across the three traits | 3,272 |
| Variants shared by at least two traits | 67 |
| Variants shared by all three traits | 5 |

| First import exclusion reason | Rows |
| --- | ---: |
| `trait_not_selected` | 1,099,526 |
| `ambiguous_trait` | 100,074 |
| `unsupported_variant` | 716 |
| `missing_trait` | 9 |
| `conflicting_variant` | 4 |
| `zero_or_underflow_p_value` | 1 |

These counts cover the full input. Multi-term mappings outside the three demo traits can contribute to `ambiguous_trait`, which is evaluated before trait selection.

## Trait totals and pairwise overlap

Diagonal cells are each trait's unique variant total. Off-diagonal cells are shared-variant counts.

| Trait | Type 1 diabetes mellitus | Rheumatoid arthritis | Systemic lupus erythematosus |
| --- | ---: | ---: | ---: |
| Type 1 diabetes mellitus | 290 | 14 | 20 |
| Rheumatoid arthritis | 14 | 518 | 43 |
| Systemic lupus erythematosus | 20 | 43 | 2,536 |

The heatmap displays membership for the 67 variants shared by at least two traits. A variant shared by three traits contributes to all three pairwise counts and contributes once to the total of 67.

## Source checks

An independent scan of the original TSV reproduced the reconciliation, import exclusion counts, trait totals, pairwise counts, and shared-variant table. It matched all exported shared-evidence records to their original row number, trait, normalized variant, original p-value, study accession, PubMed ID, and publication link.

| Source data row | Trait | Source variant | P-value | Study | PubMed ID | Check |
| ---: | --- | --- | --- | --- | --- | --- |
| 2,021 | Systemic lupus erythematosus | `4:102721293` | `5E-10` | GCST003622 | 27399966 | Appears in the audit as `unsupported_variant`. |
| 2,013 | Systemic lupus erythematosus | `rs7097397` | `5E-7` | GCST003622 | 27399966 | Accepted by the import rules and excluded by the threshold. |
| 2,015 | Systemic lupus erythematosus | `rs2476601` | `8E-13` | GCST003622 | 27399966 | The lupus records from both studies count as one membership. |
| 18,118 | Systemic lupus erythematosus | `rs2476601` | `1E-24` | GCST005752 | 28714469 | The second lupus study remains in the exported evidence. |
| 45,279 | Type 1 diabetes mellitus | `rs2476601` | `1E-100` | GCST005536 | 25751624 | Qualifying evidence for the same variant in type 1 diabetes. |
| 46,998 | Rheumatoid arthritis | `rs2476601` | `8E-77` | GCST005568 | 23143596 | Qualifying evidence for the same variant in rheumatoid arthritis. |

## Package and environment checks

- The synthetic suite passed 60 expectations covering the input contract, inclusive threshold, provenance, repeat evidence, empty outputs, and plot membership.
- `R CMD build` and source installation succeeded on R 4.6.1. `R CMD check --no-manual` finished with `Status: OK`.
- The 45 versions in `renv.lock` were verified in a separate project library populated using already installed packages. `renv::restore()` and `renv::status()` reported a consistent environment. A restore that downloads all packages into an empty library remains unverified.
