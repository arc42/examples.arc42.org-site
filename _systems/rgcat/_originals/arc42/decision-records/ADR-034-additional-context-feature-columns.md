# ADR-034: Additional Context Feature Columns

- Status: Accepted
- Date: 2026-05-14
- Decision: Add `data.additional_feature_columns` so numeric context columns can be appended after feature selection and optional flat-vector expansion.

Some datasets combine a dense geometry vector with separate numeric context values. Appending these columns after expansion keeps downstream scaling, embedding, clustering, coverage, gap detection, reconstruction, and extension evaluation unchanged because all stages still receive one numeric feature matrix.

Reconstructed zmap plots select grid values by prefix and display configured context features as annotations. Constant context columns remain rejected by validation because they do not add information to the analysis.
