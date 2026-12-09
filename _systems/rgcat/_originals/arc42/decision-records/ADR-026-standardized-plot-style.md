# ADR-026: Standardized Plot Style

- Status: Accepted
- Date: 2026-03-21
- Decision: Centralize plot typography, subtitle handling, figure finalization, and export DPI in the visualization layer, and keep plotting triggered only from the pipeline runner.

Plots are now treated as reproducible pipeline artifacts rather than ad-hoc visual side effects. This keeps wording, sizing, layout, and saved-image quality consistent across PCA, VAE, clustering, coverage, and gap-analysis outputs, and makes method-comparison figures easier to compare and trust.
