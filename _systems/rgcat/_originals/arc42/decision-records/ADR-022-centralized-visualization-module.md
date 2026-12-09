# ADR-022: Centralized Visualization Module

- Status: Accepted
- Date: 2026-03-19
- Decision: Centralize pipeline plotting in `utils.visualization` and keep computation modules focused on producing data and metrics.

Plotting functions for representation, clustering, coverage, gap candidates, and reconstructed geometries now live in one visualization module instead of being spread across the domain modules. This keeps the public plotting surface in one place, simplifies `main.py` imports, and makes later plot cleanup more manageable while preserving the current plot outputs exactly.
