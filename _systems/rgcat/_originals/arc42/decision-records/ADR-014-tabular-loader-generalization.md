# ADR-014: Tabular Loader Generalization

- Status: Accepted
- Date: 2026-03-13
- Decision: Generalize ingestion to tabular datasets where rows are samples and columns are feature variables, with config-driven feature selection and support for compatible multi-file loading.

The loader now supports `.csv`, `.parquet`, and `.feather` inputs, accepts one file or a list of files, and concatenates them only when the selected feature schema matches exactly. Feature selection is configured via simple modes (`all_numeric`, `contains`, `startswith`, `endswith`, `exact`) so the toolkit is no longer tied to the dataset-specific `"patch"` naming convention.
