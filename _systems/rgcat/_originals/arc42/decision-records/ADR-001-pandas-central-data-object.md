# ADR-001: Pandas As Central Data Object

- Status: Accepted
- Date: 2026-02-27
- Decision: Use pandas DataFrames as the central pipeline object, with temporary NumPy conversion at ML/clustering boundaries.

The target dataset size is within practical pandas limits for this project context. This keeps debugging and metric computation straightforward while preserving compatibility with sklearn-style workflows.
