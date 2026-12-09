# ADR-002: Geometry Ingestion Baseline

- Status: Accepted
- Date: 2026-02-28
- Decision: Keep ingestion minimal and geometry-focused: load from config, filter `"patch"` columns, and support reproducible random sampling.

This defines the current ingestion scope without introducing extra abstraction layers. The behavior is controlled via YAML (`input_path`, `sample_size`, `sample_seed`) to keep runs reproducible and easy to adjust.
