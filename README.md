# genRch

An R package for identifying shared genetic variant associations
across user-selected traits using data from the NHGRI-EBI
GWAS Catalog.

## Working question

> Which unique variant identifiers have published association evidence
> meeting a specified p-value threshold in at least two selected traits
> within a fixed GWAS Catalog snapshot?

## Project scope

The initial demonstration will focus on three autoimmune diseases:

- Type 1 diabetes mellitus
- Rheumatoid arthritis
- Systemic lupus erythematosus

The package will compare exact variant identifiers across traits
using locally downloaded, ontology-annotated GWAS Catalog
association tables.

## Planned functionality

- Import and validate GWAS Catalog association data.
- Filter associations by trait and statistical significance.
- Identify variants shared across multiple traits.
- Calculate pairwise variant overlap.
- Visualize shared genetic associations.

## Development environment

This project uses R and renv for dependency management and
environment reproducibility.

