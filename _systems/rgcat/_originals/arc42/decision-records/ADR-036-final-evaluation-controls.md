# ADR-036: Final Evaluation Controls

- Status: Accepted
- Date: 2026-05-16
- Decision: Add final evaluation controls for method comparison: random output-budget baselines, final gap-assignment entropy, ranked gap-budget saturation, and geometry-space isolation reduction on underrepresented reconstructed-feature tails.

## Context

Embedding-space coverage improvement is useful for checking whether a pipeline fills sparse regions in its own representation space. It is not enough by itself for comparing PCA, VAE, and VaDE, because their embedding spaces can have different scales and geometries. A shared post-reconstruction control metric is needed, but uniform probing in the high-dimensional original feature box would mostly sample unrealistic space.

## Decision

- Keep embedding probe coverage as the pipeline-internal analytical before/after metric.
- Add `gap_analysis.selection_strategy: "random"` as a naive baseline that directly samples `top_n` final candidates without ranked gap logic.
- Treat random as an output-budget baseline, not as a compute-budget-matched algorithm comparison.
- Add final gap-assignment entropy as a selected-gap diversity diagnostic over nearest reference labels or indices.
- Add gap-budget saturation over prefixes of the ranked gap list. Random is skipped for this analysis because it has no meaningful ranked prefix curve.
- Add geometry-space isolation reduction after reconstruction.
- Compute geometry-space isolation reduction in the standardized original feature space.
- Define the evaluation set as the underrepresented tail of real `X_alt` points by nearest-neighbor distance inside `X_alt`.
- Use the full `X_alt` as the reference pool, and use `global.random_seed` only for subsampling within the tail.
- Require identical feature names and feature order between `X_alt` and reconstructed `X_gap`.
- Record schema hash, `X_alt` shape, tail definition, eval count, and seed so cross-run comparisons can be checked.

## Consequences

- The shared geometry-space metric measures reduction of isolation among underrepresented real geometries, not uniform 101D empty-space coverage.
- Final gap-assignment entropy supports diversity and budget interpretation, but coverage improvement remains the primary effectiveness metric.
- Cross-representation comparison remains conditional on identical input feature schema, dataset basis, tail definition, and seed.
- Two-step gap analysis is evaluated as a complete strategy; possible advantages from higher internal search effort are reported as a method limitation rather than isolated away.
- The added metrics remain analytical controls and do not validate physical or manufacturing feasibility of reconstructed candidates.
