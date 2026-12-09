# ADR-007: Basic KMeans Baseline

- Status: Accepted
- Date: 2026-02-28
- Decision: Use KMeans as the first clustering baseline, executed on PCA-reduced data with fixed `random_state` and `n_init`.

KMeans is selected for the first clustering iteration because it is simple, fast, and easy to interpret while pipeline foundations are still being validated. Clustering runs on PCA-reduced data to stabilize distance-based behavior and reduce dimensional complexity. The implementation remains intentionally minimal for now, with orchestration in `main.py` and core KMeans sweep logic in `clustering/kmeans_cluster.py`; deeper modularization is postponed to later iterations.
