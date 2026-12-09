# ADR-033: Flat Vector Feature Expansion

- Status: Accepted
- Date: 2026-05-11
- Decision: Add a generic `feature_expansion.mode: "flat_vector"` option that expands one selected packed vector column into numeric feature columns during ingestion.

Some datasets store one local geometry representation as a single flat vector column. Expanding this representation inside ingestion keeps downstream validation, scaling, representation learning, clustering, coverage analysis, and gap detection unchanged because they still receive a regular numeric feature matrix.

Feature selection and feature expansion are intentionally separated. `data.feature_selection` decides which source column is selected. `data.feature_expansion` then defines whether that selected column is left unchanged or expanded as a flat vector. The expansion settings validate vector size, define the delimiter for string-backed vectors, and define the generated output column prefix.
