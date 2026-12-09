# ADR-019: Generic Evaluation Metrics

- Status: Accepted
- Date: 2026-03-16
- Decision: Keep evaluation centered on generic finalized-clustering metrics, and expose representation-specific and clustering-specific summaries as compact method-dependent blocks instead of mixing them into one centroid-based metric set.

The evaluation module now reports only generic quality and cluster-structure metrics in its core output and no longer computes centroid-based compactness or separation summaries. Representation-specific details (for example PCA explained variance or VAE reconstruction summaries) and clustering-specific details (for example KMeans best inertia or HDBSCAN persistence and DBCV) remain available as small method-dependent summaries, while the kNN coverage scalar was renamed from `coverage_score` to `inverse_mean_knn_distance` to make its meaning explicit.
