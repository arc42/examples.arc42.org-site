# ADR-029: Single-Objective Optuna with SQLite Dashboard Persistence

- Date: 2026-03-28
- Status: accepted

## Context

The existing VAE tuning mode already uses Optuna, but the original version tuned only a small set of hyperparameters and used one in-memory study. The next iteration needs broader architecture and training tuning, while still fitting the existing pipeline shape and remaining easy to inspect locally.

## Decision

- Decision: Keep VAE Optuna as a single-objective workflow while expanding the search space to architecture and training parameters, persist studies in one SQLite file, and support inspection through `optuna-dashboard`.
- The optimized objective remains one scalar chosen from the configured VAE validation losses.
- Additional trial metrics are still recorded as trial metadata, but they are not treated as joint optimization targets.
- SQLite is used as the default persistent Optuna backend because it is file-based, simple to manage locally, and directly compatible with the dashboard.

## Consequences

- Tune runs still produce one best trial and one final retrained checkpoint, which keeps downstream pipeline execution deterministic and simple.
- The tuning workflow now supports broader model-specific search, including hidden-layer configuration, activation, optimizer, dropout, and weight decay.
- Users can inspect completed studies through `optuna-dashboard` without needing a separate database server.
- Current limitation: cluster-aware trial objectives and broader heterogeneity/homogeneity-style measures are intentionally deferred, because they would require downstream clustering inside every trial and would turn representation tuning into full pipeline tuning.
