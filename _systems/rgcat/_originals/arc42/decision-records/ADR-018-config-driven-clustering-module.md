# ADR-018: Config-Driven Clustering Module

- Status: Accepted
- Date: 2026-03-15
- Decision: Use one `clustering.clustering` module as the single boundary for clustering, selected via `clustering.method`, with support for `kmeans`, `hdbscan`, and `combo`.

All clustering methods operate on the embedding output rather than PCA-specific inputs and return one stable downstream result structure with full sample-level labels plus method-specific metadata. `kmeans` keeps its k-selection sweep and plots, `hdbscan` keeps density-based clustering with explicit noise handling, and `combo` runs HDBSCAN first and then re-clusters only the HDBSCAN noise subset with KMeans before merging all labels into one final clustering; in combo mode, both stages use the HDBSCAN embedding space to keep the method internally consistent.
