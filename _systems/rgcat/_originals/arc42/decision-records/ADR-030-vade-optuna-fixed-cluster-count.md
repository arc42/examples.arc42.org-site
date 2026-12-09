# ADR-030: VaDE Optuna with Fixed Cluster Count per Study

- Date: 2026-03-29
- Status: accepted

## Context

The coupled VaDE path already supports `train` and `load` workflows behind the top-level `joint_method: "vade"` switch. The next step is to add Optuna-based tuning without introducing a second tuning framework or breaking the stable downstream pipeline contract shared by representation, clustering, evaluation, coverage, and gap analysis.

VaDE differs from the staged VAE path because the model couples representation learning with a Gaussian-mixture clustering structure. This raises two design questions:

- whether one study should tune more than one objective at once
- whether one study should also vary the configured number of clusters

## Decision

- Decision: Add `representation.vade.mode: "tune"` as a single-objective Optuna workflow that reuses the existing SQLite-backed persistence and dashboard pattern.
- The optimized objective in v1 is `val_reconstruction_error_mean`.
- Additional per-trial metrics are recorded for inspection, but they are not treated as joint optimization targets.
- Each VaDE study is tied to one fixed `clustering.vade.n_clusters` value. If the configured cluster count changes, the model must be retuned in a separate study.
- SQLite remains the persistent backend because it is file-based, easy to manage locally, and directly compatible with `optuna-dashboard`.

## Consequences

- VaDE tune runs produce one best trial, retrain one final VaDE checkpoint on the full dataset, and then continue the normal pipeline with that checkpoint.
- The VaDE tuning workflow can search model and training parameters such as latent dimensionality, hidden-layer widths, activation, dropout, pretraining and clustering learning rates, and the VaDE-specific loss weights.
- Downstream clustering quality, coverage, and gap-detection metrics remain outside the VaDE tuning objective in this iteration.
- A tuned parameter set should not be assumed to transfer cleanly across different configured cluster counts, because the fitted mixture structure changes with `n_clusters`.
