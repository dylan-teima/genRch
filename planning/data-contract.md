# Data Contract

## Working question:

> Which unique variant identifiers have published association evidence
> meeting a specified p-value threshold in at least two selected traits
> within a fixed GWAS Catalog snapshot?

## Data Source

### Details

**File Name:** `gwas-catalog-download-associations-alt-full.tsv`

**Source:** GWAS Catalog [Download
Page](https://www.ebi.ac.uk/gwas/docs/file-downloads/)

**Catalog Version and Description:** All associations v1.0.2 *(24 April
2018)* - with added ontology annotations, GWAS Catalog study accession
numbers and genotyping technology [Full List Download
Link](https://ftp.ebi.ac.uk/pub/databases/gwas/releases/latest/gwas-catalog-associations_ontology-annotated-full.zip)

**Format:** zipped, tab-separated file (.tsv)

**Column Header Descriptions:** [Header
Definitions](https://www.ebi.ac.uk/gwas/docs/fileheaders#_file_headers_for_catalog_v1_0_1)

### Input Format

REFER TO COLUMN HEADER DESCRIPTIONS ABOVE TO DETERMINE RELEVANT FIELDS
***Note: If a different catalog version seems more suited for this
context, amend data source info above.***

Git repository will hold documentation and preparation code to filter
and process the raw dataset. The full raw download is hidden in
.gitignore but can be saved by navigating to the GWAS Catalog download
page linked above.

## Checksum (SHA-256)

The following commands generate long hexadecimal digests followed by the
file path. The generated digests for each file are found in the
provenance record.

### GWAS Catalog v1.0.2 -

The following commands generate digests for file the full list GWAS
Catalog (v1.0.2) TSV file and the downloaded ZIP folder it was extracted
from.

```         
# Produce ZIP folder digest
shasum -a 256 "$HOME/genRch-data/raw/gwas-v1.0.2-04242026/gwas-catalog-associations_ontology-annotated-full.zip" 

# Produce full list (TSV) digest
shasum -a 256 "$HOME/genRch-data/raw/gwas-v1.0.2-04242026/gwas-catalog-download-associations-alt-full.tsv"
```

#### **Digests**

ZIP folder:

> `d24750b05a62aafee399616b068286054d2fae4713d53003725e565910bd9a23`

Extracted TSV file:

> `0731774a2aae6f558580d7c959fd147f96b96aabddfe578055ea29418d5999bb`

A checksum identifies the exact bytes you used. The same file bytes
yield the same digest. Preserve the two hashes separately because the
ZIP and extracted table contain different bytes.

# Analysis

------------------------------------------------------------------------

## Potential metrics

| Unit | Meaning | How duplicates behave |
|----|----|----|
| Evidence row | One accepted source association record | Preserve separate records and their provenance |
| Trait–variant membership | One distinct combination of trait and variant | Count each pair once |
| Shared variant | One variant with qualifying membership in at least two selected traits | Count the variant once in the shared-variant total |

------------------------------------------------------------------------

**[REVIEW NOTES BELOW]**

## Version 1 analysis decisions

- **Input:** one fixed ontology-annotated GWAS Catalog association
  snapshot.
- **Trait selection:** supplied by the user through a configuration
  table.
- **Demonstration:** type 1 diabetes, rheumatoid arthritis, and systemic
  lupus erythematosus. Exact ontology identifiers will be verified in
  step 1.3.
- **Initial p-value threshold:** 5e-8, inclusive and configurable.
- **Evidence unit:** an accepted source association record assigned to
  one selected trait and one unambiguous variant.
- **Counting unit:** one distinct trait_id–variant_id pair after
  filtering.
- **Shared variant:** a variant present in at least two selected traits.
- **Matching:** exact normalized variant IDs, not gene or regional
  overlap.
- **Provenance:** retain source records separately from deduplicated
  memberships.
- **Interpretation:** descriptive overlap of published evidence, not
  causal inference, individual risk prediction, or discovery validation.

## Decisions to finalize in later steps

- Verified ontology identifiers and subtype inclusion rules: step 1.3.
- Source-to-internal column mapping and identifier normalization: step
  1.4.
- Missing, invalid, ambiguous, and complex-record handling: step 1.5.
