# ADR-015: Config-Driven Structural Validation

- Status: Accepted
- Date: 2026-03-13
- Decision: Keep ingestion validation as a small, side-effect-free structural check that enforces required dataset conditions before representation and clustering, with selected thresholds driven by config.

The validator checks for non-empty data, minimum sample count, optional exact feature count, numeric-only columns, absence of missing values, and absence of constant columns. It raises clear errors on failure and otherwise returns passed checks to `main.py`, where user-visible reporting is printed and captured by the run manager.
