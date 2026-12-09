# ADR-031: Optuna TPE Sampling Without Pruning

- Date: 2026-04-13
- Status: accepted

## Context

The VAE and VaDE tuning paths use Optuna with mixed search spaces: categorical, integer, and continuous parameters. Trials are expensive, so random search would waste too many runs. At the same time, the current code scores a trial only after full training, so there is no clear early signal for stopping weak trials safely.

## Decision

- Use Optuna's `TPESampler` for both VAE and VaDE tuning.
- Do not enable Optuna pruning now.
- Revisit pruning only if larger or full-data tune runs become too slow to handle.

## Consequences

- TPE gives smarter search than random sampling and fits the current mixed search spaces well.
- Every trial currently runs to completion because no pruner is configured and the training loops do not report intermediate values through `trial.report(...)` and `trial.should_prune()`.
- Pruning would only make sense later if runtime pressure becomes real and early validation curves prove reliable enough to stop weak trials safely.
