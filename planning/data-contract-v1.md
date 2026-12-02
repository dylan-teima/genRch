# genRch version 1 data contract

Which unique variant identifiers have published association evidence meeting a specified p-value threshold in at least two selected traits within a fixed GWAS Catalog snapshot? This contract carries forward the working question and counting units from the [original draft](data-contract.md) and specifies the data needed to implement them. The [input provenance](../data-raw/snapshot-provenance.md) identifies the inspected file by checksum.

An **evidence row** represents one accepted source association record. Preserve all qualifying rows and their references, including multiple studies of the same trait and variant. A **membership** is a distinct pair of `trait_id` and `variant_id` among qualifying rows. A **shared variant** has membership in at least two selected traits. Pairwise overlap is the size of the intersection of two traits' variant sets. Matches use exact normalized rsIDs. The results summarize published evidence for further investigation.

## Selecting traits

The [demo configuration](../inst/extdata/traits.tsv) uses the three conditions in the proposal. The following counts are exact single-term matches in the local snapshot before any variant or p-value filtering.

| Trait | ID in the snapshot | Source rows |
| --- | --- | ---: |
| Type 1 diabetes mellitus | `MONDO_0005147` | 1,222 |
| Rheumatoid arthritis | `MONDO_0008383` | 1,375 |
| Systemic lupus erythematosus | `MONDO_0007915` | 3,438 |

The configuration is a headered TSV with unique, nonempty `trait_id` and nonempty `trait_label` character fields, an `include` flag (`TRUE` or `FALSE`), and a text `selection_note`. Use included traits in configuration order. Trim outer whitespace, split comma-delimited `MAPPED_TRAIT_URI` values, and match the final path component of a single absolute HTTP(S) ontology URI to the configured ID. Preserve the original URI field in evidence and exclusions. Selection uses exact IDs and excludes subtype expansion and multi-term phenotypes. The source data pairs each of the three IDs above with its matching label. [Type 1 diabetes](https://www.ebi.ac.uk/gwas/efotraits/MONDO_0005147) · [Rheumatoid arthritis](https://www.ebi.ac.uk/gwas/efotraits/MONDO_0008383) · [Systemic lupus erythematosus](https://www.ebi.ac.uk/gwas/efotraits/MONDO_0007915)

## Source and normalized evidence schemas

Read a UTF-8, headered, tab-separated association file with literal field content. Preserve source header spelling and read identifiers and p-values as text before validation. Require `SNPS`, `P-VALUE`, `MAPPED_TRAIT_URI`, and `STUDY ACCESSION`. Fail with a structural error for missing required or duplicate headers or inconsistent field counts. Allow additional fields. The names in the table below are from the inspected file. [GWAS Catalog header reference](https://www.ebi.ac.uk/gwas/docs/fileheaders/)

| Evidence field | R type | Source or derivation |
| --- | --- | --- |
| `record_id` | character | Input file identifier plus `source_row`, unique within the run |
| `source_file` | character | Input filename |
| `source_row` | integer | One-based data-row number, excluding the header, assigned before filtering |
| `trait_id`, `trait_label` | character | Selected ID and display label from the trait configuration |
| `trait_raw` | character | Original `MAPPED_TRAIT_URI` |
| `variant_id` | character | Normalized single rsID |
| `variant_raw`, `current_variant_raw`, `merged_raw` | character | Original `SNPS`, optional `SNP_ID_CURRENT`, optional `MERGED` |
| `p_value` | numeric | Parsed `P-VALUE` in (0, 1] |
| `p_value_raw` | character | Original `P-VALUE` |
| `study_id` | character | `STUDY ACCESSION` |
| `pubmed_id`, `source_url` | character | Optional `PUBMEDID`, optional `LINK` |
| `reported_gene_raw`, `mapped_gene_raw` | character | Optional `REPORTED GENE(S)`, optional `MAPPED_GENE` |

Use `NA_character_` for absent optional columns and missing publication identifiers or links. When the source column exists, fields named `*_raw` retain the literal source text, including empty fields and missing-value markers. Keep gene annotations as annotations. For a search against the full snapshot, `source_row` indexes the original TSV and the provenance record identifies its bytes.

## Record handling

Apply the following rules in order. For excluded input, retain one audit row with the first applicable reason, the source identity fields, and the original trait, variant, p-value and study fields used in the decision.

| Input condition | Handling |
| --- | --- |
| Trait mapping is blank or missing | `missing_trait` |
| Trait mapping contains multiple terms or a malformed URI | `ambiguous_trait` or `invalid_trait`, respectively |
| Single valid trait ID falls outside the configuration | `trait_not_selected` |
| `SNPS` is blank or missing | `missing_variant` |
| `SNPS` is anything other than one rsID | `unsupported_variant` for haplotypes, interactions, and other unsupported representations |
| A single reported rsID has a current ID | Normalize the current ID to lowercase `rs` plus digits. The observed Catalog representation can be digits alone. If it disagrees with the reported ID, accept the current ID when `MERGED` is `1`. Otherwise audit as `conflicting_variant`. Use the reported ID when current ID is missing and audit a malformed nonempty current ID as `invalid_current_variant`. |
| P-value is blank or missing | `missing_p_value` |
| P-value has invalid syntax or falls outside (0, 1] | `invalid_p_value`. Accept plain decimal or decimal scientific notation and reject inequality strings. Record zero or numeric underflow separately as `zero_or_underflow_p_value`. |
| Study accession is blank or missing | `missing_study` |
| Valid p-value exceeds the requested threshold | Exclude at the filtering stage. Preserve the accepted record in the pre-filter evidence table. |

Treat trimmed empty strings, `NA`, and `NR` as missing in fields under validation. An rsID uses `rs` followed by a positive decimal integer with no leading zero. Allow case-insensitive input and trim outer whitespace before normalizing IDs. The configurable default threshold is `5e-8`, inclusive. Require one finite numeric threshold in (0, 1]. Keep zero-count traits in totals, pairwise counts, and the heatmap axis. Return an empty shared-variant table with its expected columns when no variant is shared. Use “no qualifying associations in this snapshot” when there are no qualifying records for any selected trait.

The snapshot contains multi-term mappings, non-single-rsID values, and cases where the current and reported rsIDs disagree despite `MERGED = 0`. It also contains a p-value for an exact demo trait that converts to zero in double precision. The audit rules make these cases visible during import.

## Synthetic reference results

The [association fixture](../tests/testthat/fixtures/synthetic_associations.tsv) and [trait configuration](../tests/testthat/fixtures/synthetic_traits.tsv) use fictional evidence. At `5e-8`, the expected retained source rows are 1–5 and 7. The sixth row exceeds the threshold. The seventh is exactly on it.

| Trait | Expected variant set |
| --- | --- |
| A | `rs101`, `rs202` |
| B | `rs101` |
| C | `rs202`, `rs404` |

Expect six evidence rows, five memberships, and three distinct qualifying variants. The two studies for A–`rs101` remain in evidence. The pairwise counts are A–B = 1, A–C = 1, and B–C = 0. Two variants (`rs101` and `rs202`) are shared across at least two traits, with zero shared across all three. These hand-calculated results are the reference for the Step 2 tests.
