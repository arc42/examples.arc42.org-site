# ADR-025: VAE Optuna Tuning Mode

- Status: Accepted
- Date: 2026-03-20
- Decision: Add a dedicated `representation.vae.mode: "tune"` workflow that uses Optuna only for VAE hyperparameter search, saves the best parameters and final checkpoint, and keeps clustering and gap-analysis settings fixed during tuning runs.

VAE tuning is now treated as a first-class representation workflow rather than an external script or an always-on feature in normal analysis runs. This keeps `load`, `train`, and `tune` behavior explicit in config, preserves a clean default pipeline path, and limits Optuna scope to the part of the pipeline where hyperparameter search is currently most meaningful. Current limitation: tuning optimizes only VAE loss, not downstream clustering or gap quality.
