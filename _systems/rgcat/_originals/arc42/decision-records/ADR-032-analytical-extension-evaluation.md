# ADR-032: Analytical Extension Evaluation

- Status: Accepted
- Date: 2026-05-04
- Decision: Add a configurable posthoc extension-evaluation step after gap detection and geometry suggestion, comparing the original embedding against the original embedding plus selected gap candidates without retraining representation models.

## Context

Method comparison needs a reproducible before/after statement about geometric coverage improvement. Repeating representation training or Optuna tuning for every analytically extended candidate set would be expensive and would mix method comparison with another training process.

## Decision

- Evaluate `Z_alt` against `Z_alt + Z_gap` after the normal gap-analysis workflow.
- Use uniform probe points inside the original embedding bounding box for the primary coverage-improvement comparison.
- Report aggregate relative reductions as `1 - after_stat / before_stat` and report pointwise absolute distance decreases separately.
- Report the fraction of probe points improved by the selected candidates.
- Report candidate novelty as nearest-neighbor distance from each gap candidate to the original embedding.
- Report candidate diversity as nearest-neighbor distance between selected gap candidates.
- Reuse `global.random_seed` and `coverage.embedding_components_mode` instead of adding extension-specific seed or dimensionality settings.
- Rerun only the configured clustering method on the original and analytically augmented embedding for `kmeans`, `hdbscan`, and `combo`.
- Always skip VaDE cluster before/after comparison because a valid coupled VaDE comparison would require retraining the model.

## Consequences

- The output directly supports comparison of pipeline variants through a final `Evaluation Summary` block and a top-level `extension_evaluation` object in `metrics.json`.
- The step remains deterministic, local, and much cheaper than retraining representation models.
- The result is an analytical assessment of proposed candidates, not a physical database extension and not a geometric or manufacturing-validity check.
