# ADR-010: Latent kNN Gap Detector Baseline

- Status: Accepted
- Date: 2026-03-02
- Decision: Use a minimal latent-space gap detector based on random candidate sampling and nearest-neighbor distance scoring.

Candidates are sampled uniformly in the latent bounding box and scored by Euclidean distance to the nearest reference point. Top candidates are selected with a greedy max-min rule to reduce redundancy across sparse regions. The baseline is config-driven (`n_candidates`, `top_n`, `random_seed`) and includes a simple 2D visualization with gap points highlighted in red.
