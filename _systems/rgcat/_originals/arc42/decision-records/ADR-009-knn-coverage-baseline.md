# ADR-009: kNN Coverage Baseline And Separation Of Evaluation Concerns

- Status: Accepted
- Date: 2026-03-01
- Decision: Introduce a minimal kNN-distance-based geometric coverage baseline in `evaluation/coverage.py` and keep it separate from clustering-quality metrics in `evaluation/metrics.py`.

Coverage now measures local sample density in embedding space via k-th nearest-neighbor distances and a simple inverse-distance coverage score, independent of clustering labels. `metrics.py` remains focused on clustering and structure quality, while `coverage.py` holds dataset-level geometric coverage logic and visualization. This keeps responsibilities explicit and supports later gap-analysis extensions without mixing concerns.
