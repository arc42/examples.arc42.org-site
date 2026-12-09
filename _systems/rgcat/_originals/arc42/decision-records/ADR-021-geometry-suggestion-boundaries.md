# ADR-021: Geometry Suggestion Boundaries

- Status: Accepted
- Date: 2026-03-19
- Decision: Keep geometry suggestion reconstruction generic and feature-count-dynamic, with reconstructed-geometry plotting selected explicitly by config.

Geometry suggestions validate reconstructed feature count against the original raw input dimensionality instead of a hardcoded `75`, and reconstructed outputs are stored under the generic key `reconstructed_features`. The reconstruction and std-range validation path remains embedding-method-agnostic and config-driven, while plotting is selected through `gap_analysis.reconstructed_plot` so patch-surface, zmap-heatmap, and zmap-surface visualizations can coexist without changing reconstruction logic.
