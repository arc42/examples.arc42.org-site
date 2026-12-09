# ADR-004: Minimal Geometry Validation Baseline

- Status: Accepted
- Date: 2026-02-28
- Decision: Apply a strict but simple validation baseline before representation steps.

Validation currently enforces non-empty input, numeric-only columns, no missing values, and no constant columns. This is intentionally minimal and provides immediate pass/fail feedback for early pipeline iterations.
