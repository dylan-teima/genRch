# GWAS Catalog input provenance

genRch uses the NHGRI-EBI GWAS Catalog **All associations v1.0.2** full, ontology-annotated TSV. The local download was inspected for Step 1 on November 26, 2026. It contains 1,205,644 data rows with 38 tab-separated fields each.

| Item | Recorded value |
| --- | --- |
| Download URL | [GWAS Catalog full association ZIP](https://ftp.ebi.ac.uk/pub/databases/gwas/releases/latest/gwas-catalog-associations_ontology-annotated-full.zip), confirmed from the ZIP's local download metadata |
| Download date | November 9, 2026, from the local ZIP creation metadata |
| Release date | Unverified. The ZIP member timestamp is October 29, 2026, and the latest value in `DATE ADDED TO CATALOG` is October 23, 2026. These dates describe the file and its records, respectively. |
| Local storage | `~/genRch-data/raw/gwas-v1.0.2-04242026/` outside the package repository |
| ZIP filename | `gwas-catalog-associations_ontology-annotated-full.zip` |
| ZIP SHA-256 | `d24750b05a62aafee399616b068286054d2fae4713d53003725e565910bd9a23` |
| TSV filename | `gwas-catalog-download-associations-alt-full.tsv` |
| TSV SHA-256 | `0731774a2aae6f558580d7c959fd147f96b96aabddfe578055ea29418d5999bb` |

Both hashes were recalculated from the local files, and the TSV hash also matched the ZIP member's decompressed bytes. The date in the local directory name is a folder label. April 24, 2018, in the Catalog documentation is the introduction date for the v1.0.2 format. The download URL points to a moving `latest` location. To reproduce the run, use the retained copy or a file from the release archive that matches the recorded TSV hash. [Download and version documentation](https://www.ebi.ac.uk/gwas/docs/file-downloads/)

Run `source("data-raw/inspect-input.R")` from the genRch project root and select the extracted TSV to inspect the headers and preview rows in R. The [version 1 data contract](../planning/data-contract-v1.md) maps the observed columns to the planned evidence schema and gives the demo selection rules. The original ZIP and TSV are stored separately from package examples and synthetic test inputs.

The Catalog directs users of curated association data to the EMBL-EBI Services Terms of Use. Cite Cerezo et al., *Nucleic Acids Research* 53(D1), D998–D1005 (2025), with the access date, November 9, 2026. For specific source studies, retain their Catalog accessions and original publication references. [EMBL-EBI terms of use](https://www.ebi.ac.uk/about/terms-of-use/) · [Catalog citation guidance](https://www.ebi.ac.uk/gwas/docs/citation/) · [Catalog paper](https://doi.org/10.1093/nar/gkae1070)
